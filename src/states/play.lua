-- Estado principal: orquestra as entidades e as regras da partida.

local C            = require("src.constants")
local Audio        = require("src.core.audio")
local StateManager = require("src.core.state_manager")
local Session      = require("src.game.session")
local Player       = require("src.entities.player")
local Swarm        = require("src.entities.swarm")
local Shields      = require("src.entities.shields")
local Ufo          = require("src.entities.ufo")
local Particles    = require("src.entities.particles")
local Collisions   = require("src.systems.collisions")
local Hud          = require("src.ui.hud")
local Text         = require("src.ui.text")

local Play = {}

-- ------------------------------------------------------------
--  Início
-- ------------------------------------------------------------
function Play:enter()
  self.session   = Session.new()
  self.player    = Player.new()
  self.particles = Particles.new()
  self.paused    = false
  self:startWave()
end

--- Monta uma nova onda (aliens, escudos, UFO).
function Play:startWave()
  self.swarm        = Swarm.new(self.session.level)
  self.shields      = Shields.new()
  self.ufo          = Ufo.new()
  self.alienBullets = {}
  self.clearTimer   = 0
  self.player.bullet = nil
end

-- ------------------------------------------------------------
--  Eventos do jogo (chamados pelo sistema de colisões)
-- ------------------------------------------------------------
function Play:award(points)
  if self.session:addScore(points) then
    Audio.play("extra")
  end
end

function Play:onAlienKilled(alien)
  local points = self.swarm:kill(alien)
  self:award(points)

  self.particles:explode(alien.x + alien.w / 2, alien.y + alien.h / 2,
                         C.ALIENS.types[alien.type].color, 14)
  Audio.play("explode")

  if self.swarm:isCleared() then
    self.clearTimer = C.WAVE_CLEAR_DELAY
    self.alienBullets = {}
  end
end

function Play:onUfoKilled()
  local x, y = self.ufo:center()
  self:award(self.ufo:destroy())
  self.particles:explode(x, y, C.COLORS.ufo, 24)
  Audio.play("ufohit")
end

function Play:onPlayerHit()
  local x, y = self.player:center()
  self.session:loseLife()
  self.player:kill()
  self.particles:explode(x, y, C.COLORS.green, 30)
  Audio.play("playerdead")
end

--- Os aliens chegaram à altura da nave: fim de jogo imediato.
function Play:onInvasion()
  local x, y = self.player:center()
  self.session:loseAllLives()
  self.player:kill()
  self.particles:explode(x, y, C.COLORS.green, 30)
  Audio.play("playerdead")
  self:endGame()
end

function Play:endGame()
  StateManager.switch("gameover", self, self.session)
end

-- ------------------------------------------------------------
--  Atualização
-- ------------------------------------------------------------
function Play:update(dt)
  if self.paused then return end

  self.particles:update(dt)

  if self.player:isDead() then
    self:updateDeath(dt)
    return
  end

  self.player:update(dt)
  Collisions.playerBullet(self)

  if self.swarm:isCleared() then
    self:updateWaveCleared(dt)
    return
  end

  self:updateEnemies(dt)
end

--- Jogador explodindo: o resto do jogo fica congelado.
function Play:updateDeath(dt)
  if not self.player:updateDeath(dt) then return end

  if self.session:isOver() then
    self:endGame()
  else
    self.player:respawn()
    self.alienBullets = {}
  end
end

function Play:updateWaveCleared(dt)
  self.clearTimer = self.clearTimer - dt
  if self.clearTimer <= 0 then
    self.session:nextLevel()
    self:startWave()
  end
end

function Play:updateEnemies(dt)
  -- enxame
  if self.swarm:update(dt) then
    for alien in self.swarm:eachAlive() do
      self.shields:erase(alien) -- aliens "comem" os escudos por onde passam
    end
    if self.swarm:hasInvaded(self.player.y) then
      self:onInvasion()
      return
    end
  end

  -- tiros inimigos
  local bullet = self.swarm:updateShooting(dt, #self.alienBullets, self.player)
  if bullet then table.insert(self.alienBullets, bullet) end

  for _, enemyBullet in ipairs(self.alienBullets) do enemyBullet:update(dt) end
  Collisions.alienBullets(self)

  -- UFO
  self.ufo:update(dt, self.swarm.aliveCount)
end

-- ------------------------------------------------------------
--  Desenho
-- ------------------------------------------------------------
function Play:draw()
  self.shields:draw()
  self.swarm:draw()
  self.ufo:draw()
  self.player:draw()
  for _, enemyBullet in ipairs(self.alienBullets) do enemyBullet:draw() end
  self.particles:draw()
  Hud.draw(self.session)

  if self.paused then
    Text.dimScreen()
    Text.centered("PAUSADO", C.HEIGHT / 2 - 50, "large", C.COLORS.text)
  elseif self.swarm:isCleared() then
    Text.centered("ONDA " .. self.session.level .. " COMPLETA!", C.HEIGHT / 2 - 25,
                  "medium", C.COLORS.accent)
  end
end

-- ------------------------------------------------------------
--  Entrada
-- ------------------------------------------------------------
function Play:keypressed(key)
  if key == "p" then self.paused = not self.paused end
end

return Play
