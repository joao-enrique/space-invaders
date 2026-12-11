local C      = require("src.constants")
local Fonts  = require("src.core.fonts")
local Screen = require("src.core.screen")

local Text = {}

--- Texto alinhado à esquerda em (x, y).
function Text.print(text, x, y, fontName, color)
  local inverse = 1 / Screen.scale
  love.graphics.setFont(Fonts.get(fontName))
  love.graphics.setColor(color)
  love.graphics.print(text, x, y, 0, inverse, inverse)
end

--- Texto com largura `limit` e alinhamento "left", "center" ou "right".
function Text.printf(text, x, y, limit, align, fontName, color)
  local inverse = 1 / Screen.scale
  love.graphics.setFont(Fonts.get(fontName))
  love.graphics.setColor(color)
  love.graphics.printf(text, x, y, limit * Screen.scale, align, 0, inverse, inverse)
end

--- Texto centralizado horizontalmente na tela.
function Text.centered(text, y, fontName, color)
  Text.printf(text, 0, y, C.WIDTH, "center", fontName, color)
end

--- Cobre a tela com uma camada escura translúcida.
function Text.dimScreen()
  love.graphics.setColor(C.COLORS.overlay)
  love.graphics.rectangle("fill", 0, 0, C.WIDTH, C.HEIGHT)
end

return Text
