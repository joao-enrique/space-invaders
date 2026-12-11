-- Mapeamento de teclas do jogo (centralizado para facilitar mudanças).

local Controls = {}

--- -1 (esquerda), 0 (parado) ou 1 (direita).
function Controls.horizontal()
  local direction = 0
  if love.keyboard.isDown("left", "a")  then direction = direction - 1 end
  if love.keyboard.isDown("right", "d") then direction = direction + 1 end
  return direction
end

function Controls.isFiring()
  return love.keyboard.isDown("space", "up", "w")
end

return Controls
