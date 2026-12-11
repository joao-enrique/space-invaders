local C            = require("src.constants")
local StateManager = require("src.core.state_manager")
local Highscore    = require("src.game.highscore")
local Text         = require("src.ui.text")

local GameOver = {}

local INPUT_DELAY = 1   -- evita pular a tela por causa do botão de tiro apertado

--- @param scene table    estado de jogo (usado como fundo)
--- @param session table  dados da partida que acabou
function GameOver:enter(scene, session)
  self.scene = scene
  self.session = session
  self.inputDelay = INPUT_DELAY
  Highscore.save()
end

function GameOver:update(dt)
  self.inputDelay = math.max(0, self.inputDelay - dt)
end

function GameOver:draw()
  local middle = C.HEIGHT / 2

  self.scene:draw()
  Text.dimScreen()

  Text.centered("FIM DE JOGO", middle - 130, "large", C.COLORS.danger)
  Text.centered("Pontuação: " .. self.session.score, middle, "medium", C.COLORS.text)
  if self.session:isRecord() then
    Text.centered("NOVO RECORDE!", middle + 55, "medium", C.COLORS.accent)
  end
  Text.centered("ENTER ou ESPAÇO para voltar ao menu", middle + 130, "small", C.COLORS.muted)
end

function GameOver:keypressed(key)
  if self.inputDelay > 0 then return end
  if key == "return" or key == "space" then
    StateManager.switch("menu")
  end
end

return GameOver
