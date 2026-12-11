-- Dados de uma partida: pontos, vidas e nível.

local C         = require("src.constants")
local Highscore = require("src.game.highscore")

local Session = {}
Session.__index = Session

function Session.new()
  return setmetatable({
    score         = 0,
    lives         = C.PLAYER.initialLives,
    level         = 1,
    nextExtraLife = C.PLAYER.extraLifeEvery,
  }, Session)
end

--- Soma pontos. Devolve true se isso rendeu uma vida extra.
function Session:addScore(points)
  self.score = self.score + points
  Highscore.submit(self.score)

  if self.score >= self.nextExtraLife then
    self.lives = math.min(self.lives + 1, C.PLAYER.maxLives)
    self.nextExtraLife = self.nextExtraLife + C.PLAYER.extraLifeEvery
    return true
  end
  return false
end

function Session:loseLife()      self.lives = self.lives - 1 end
function Session:loseAllLives()  self.lives = 0              end
function Session:nextLevel()     self.level = self.level + 1 end
function Session:isOver()        return self.lives <= 0      end

--- A pontuação desta partida é o recorde atual?
function Session:isRecord()
  return self.score > 0 and self.score >= Highscore.value
end

return Session
