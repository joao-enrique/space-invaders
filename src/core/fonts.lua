-- Fontes recriadas a cada mudança de escala, para o texto ficar
-- nítido em qualquer resolução (de janela pequena a TV 4K).
-- Use através de src/ui/text.lua.

local C = require("src.constants")

local Fonts = { list = {} }

--- Recria todas as fontes para a escala atual da tela.
function Fonts.rebuild(scale)
  for name, size in pairs(C.FONT_SIZES) do
    Fonts.list[name] = love.graphics.newFont(math.max(8, math.floor(size * scale + 0.5)))
  end
end

function Fonts.get(name)
  return assert(Fonts.list[name], "fonte desconhecida: " .. tostring(name))
end

return Fonts
