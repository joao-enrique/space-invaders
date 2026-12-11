-- Carrega e guarda os sprites.
-- Fontes: src/core/fonts.lua | Sons: src/core/audio.lua

local Sprite  = require("src.core.sprite")
local Bitmaps = require("src.data.sprites")

local Assets = {
  sprites = {},
}

function Assets.load()
  local sprites = Assets.sprites
  sprites.aliens = {}
  for alienType, frames in ipairs(Bitmaps.aliens) do
    sprites.aliens[alienType] = {}
    for frame, rows in ipairs(frames) do
      sprites.aliens[alienType][frame] = Sprite.new(rows)
    end
  end
  sprites.player = Sprite.new(Bitmaps.player)
  sprites.ufo    = Sprite.new(Bitmaps.ufo)
end

return Assets
