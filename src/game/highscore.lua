-- Recorde persistente (salvo na pasta de save do LÖVE).

local Highscore = { value = 0 }

local FILE = "hiscore.txt"

function Highscore.load()
  if love.filesystem.getInfo(FILE) then
    Highscore.value = tonumber(love.filesystem.read(FILE)) or 0
  end
end

--- Atualiza o recorde em memória se `score` for maior.
function Highscore.submit(score)
  if score > Highscore.value then Highscore.value = score end
end

function Highscore.save()
  pcall(love.filesystem.write, FILE, tostring(Highscore.value))
end

return Highscore
