local C         = require("src.constants")
local Assets    = require("src.core.assets")
local Highscore = require("src.game.highscore")
local Text      = require("src.ui.text")

local Hud = {}

local LIFE_ICON_SCALE   = 3
local LIFE_ICON_SPACING = 48

function Hud.draw(session)
  local white = C.COLORS.text

  -- linha superior
  Text.print(string.format("PONTOS  %05d", session.score), C.SAFE_X, C.SAFE_Y, "small", white)
  Text.printf(string.format("RECORDE  %05d", Highscore.value), 0, C.SAFE_Y, C.WIDTH, "center", "small", white)
  Text.printf("NÍVEL  " .. session.level, 0, C.SAFE_Y, C.WIDTH - C.SAFE_X, "right", "small", white)

  -- chão e vidas
  love.graphics.setColor(C.COLORS.green)
  love.graphics.rectangle("fill", 0, C.GROUND_Y, C.WIDTH, 3)

  Text.print(tostring(math.max(session.lives, 0)), C.SAFE_X, C.GROUND_Y + 8, "small", C.COLORS.green)
  love.graphics.setColor(C.COLORS.green)
  for i = 1, math.max(session.lives - 1, 0) do
    Assets.sprites.player:draw(C.SAFE_X + 36 + (i - 1) * LIFE_ICON_SPACING, C.GROUND_Y + 12, LIFE_ICON_SCALE)
  end
end

return Hud
