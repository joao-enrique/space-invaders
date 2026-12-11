local Assets       = require("src.core.assets")
local Audio        = require("src.core.audio")
local Screen       = require("src.core.screen")
local StateManager = require("src.core.state_manager")
local Highscore    = require("src.game.highscore")
local Starfield    = require("src.ui.starfield")

function love.load(args)
  math.randomseed(os.time())

  Assets.load()
  Audio.load()
  Highscore.load()
  Screen.init()
  Starfield.init()

  StateManager.register("menu",     require("src.states.menu"))
  StateManager.register("play",     require("src.states.play"))
  StateManager.register("gameover", require("src.states.gameover"))
  StateManager.switch("menu")

  for _, argument in ipairs(args or {}) do
    if argument == "--fullscreen" then Screen.toggleFullscreen() end
  end
end

function love.resize(w, h)
  Screen.resize(w, h)
end

function love.update(dt)
  -- limita o dt para evitar "saltos" quando a janela é arrastada/travada
  StateManager.update(math.min(dt, 1 / 30))
end

function love.draw()
  Screen.begin()
  Starfield.draw()
  StateManager.draw()
  Screen.finish()
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
    return
  end

  -- tela cheia: F, F11 ou Alt+Enter
  local altEnter = key == "return" and love.keyboard.isDown("lalt", "ralt")
  if key == "f" or key == "f11" or altEnter then
    Screen.toggleFullscreen()
    return
  end

  StateManager.keypressed(key)
end
