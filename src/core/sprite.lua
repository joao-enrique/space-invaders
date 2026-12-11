-- Converte um bitmap de texto em uma imagem LÖVE e sabe se desenhar.

local Sprite = {}
Sprite.__index = Sprite

--- @param rows table  lista de strings ("X" = pixel aceso)
function Sprite.new(rows)
  local width, height = #rows[1], #rows
  local data = love.image.newImageData(width, height)

  for y = 1, height do
    for x = 1, width do
      if rows[y]:sub(x, x) == "X" then
        data:setPixel(x - 1, y - 1, 1, 1, 1, 1) -- branco; a cor é aplicada ao desenhar
      end
    end
  end

  local image = love.graphics.newImage(data)
  image:setFilter("nearest", "nearest") -- pixels nítidos ao ampliar

  return setmetatable({ image = image, width = width, height = height }, Sprite)
end

--- Tamanho (largura, altura) do sprite depois de ampliado.
function Sprite:scaledSize(scale)
  return self.width * scale, self.height * scale
end

--- Desenha usando a cor atual do LÖVE.
function Sprite:draw(x, y, scale)
  love.graphics.draw(self.image, x, y, 0, scale, scale)
end

return Sprite
