-- Efeitos sonoros gerados por código (ondas quadradas e ruído).
-- Não depende de nenhum arquivo de áudio.

local Audio = {}

local SAMPLE_RATE = 22050
local TWO_PI = 2 * math.pi
local STEP_NOTES = { 110, 98, 87, 82 } -- o "batimento" dos aliens

local sources = {}

-- Geradores de onda ----------------------------------------
local function square(freq, t)
  return math.sin(TWO_PI * freq * t) >= 0 and 1 or -1
end

local function noise()
  return math.random() * 2 - 1
end

-- Cada receita recebe (t = tempo em s, p = progresso de 0 a 1)
local recipes = {
  shoot = { duration = 0.15, wave = function(t, p)
    return square(900 - 650 * p, t) * 0.2 * (1 - p)
  end },

  explode = { duration = 0.3, wave = function(_, p)
    return noise() * 0.35 * (1 - p)
  end },

  playerdead = { duration = 1.0, wave = function(t, p)
    return noise() * 0.45 * (1 - p) * (0.6 + 0.4 * square(18, t))
  end },

  ufo = { duration = 0.2, wave = function(t)
    return square(600 + 200 * math.sin(40 * t), t) * 0.15
  end },

  ufohit = { duration = 0.5, wave = function(t, p)
    return square(300 + 900 * p, t) * 0.25 * (1 - p)
  end },

  extra = { duration = 0.4, wave = function(t, p)
    return square(p < 0.5 and 660 or 990, t) * 0.2 * (1 - p)
  end },
}

-- Síntese ---------------------------------------------------
local function synthesize(duration, wave)
  local count = math.floor(duration * SAMPLE_RATE)
  local data = love.sound.newSoundData(count, SAMPLE_RATE, 16, 1)
  for i = 0, count - 1 do
    local sample = wave(i / SAMPLE_RATE, i / count)
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data)
end

-- API pública -----------------------------------------------
function Audio.load()
  for name, recipe in pairs(recipes) do
    sources[name] = synthesize(recipe.duration, recipe.wave)
  end
  for index, freq in ipairs(STEP_NOTES) do
    sources["step" .. index] = synthesize(0.08, function(t, p)
      return square(freq, t) * 0.3 * (1 - p)
    end)
  end
end

--- Toca um som (clona a fonte para permitir sons sobrepostos).
function Audio.play(name)
  local source = sources[name]
  if source then source:clone():play() end
end

--- Toca uma das 4 notas do batimento dos aliens (1 a 4).
function Audio.playStep(index)
  Audio.play("step" .. index)
end

return Audio
