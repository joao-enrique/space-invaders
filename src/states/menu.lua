-- Tela inicial.

local C            = require("src.constants")
local Assets       = require("src.core.assets")
local StateManager = require("src.core.state_manager")
local Highscore    = require("src.game.highscore")
local Text         = require("src.ui.text")

local Menu = {}

local ICON_SCALE    = 3
local ICON_CENTER_X = C.WIDTH / 2 - 110
local LABEL_X       = C.WIDTH / 2 - 60
local ROW_HEIGHT    = 52

--- Uma linha da tabela de pontos: ícone + texto.
local function drawScoreRow(sprite, color, label, y)
  local iconWidth, iconHeight = sprite:scaledSize(ICON_SCALE)
  love.graphics.setColor(color)
  sprite:draw(ICON_CENTER_X - iconWidth / 2, y + (40 - iconHeight) / 2, ICON_SCALE)

  Text.print(label, LABEL_X, y - 2, "medium", C.COLORS.text)
end

function Menu:draw()
  Text.centered("SPACE INVADERS", 70, "large", C.COLORS.green)
  Text.centered("TABELA DE PONTOS", 190, "medium", C.COLORS.text)

  local y = 255
  drawScoreRow(Assets.sprites.ufo, C.COLORS.ufo, "= ???", y)
  for alienType, info in ipairs(C.ALIENS.types) do
    y = y + ROW_HEIGHT
    drawScoreRow(Assets.sprites.aliens[alienType][1], info.color, "= " .. info.points .. " PONTOS", y)
  end

  Text.centered("SETAS / A D  mover     ESPAÇO  atirar     P  pausar     F  tela cheia",
                490, "small", C.COLORS.muted)

  if math.floor(love.timer.getTime() * 2) % 2 == 0 then
    Text.centered("Pressione ENTER ou ESPAÇO para começar", 545, "medium", C.COLORS.accent)
  end

  Text.centered(string.format("RECORDE  %05d", Highscore.value), 625, "small", C.COLORS.text)
end

function Menu:keypressed(key)
  if key == "return" or key == "space" then
    StateManager.switch("play")
  end
end

return Menu
