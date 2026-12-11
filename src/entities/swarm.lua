-- O enxame de aliens: formação, movimento em "passos" e tiros.

local C           = require("src.constants")
local Assets      = require("src.core.assets")
local Audio       = require("src.core.audio")
local Util        = require("src.core.util")
local AlienBullet = require("src.entities.alien_bullet")

local A = C.ALIENS
local TOTAL_ALIENS = A.cols * #A.rowTypes

local Swarm = {}
Swarm.__index = Swarm

-- Criação da formação ---------------------------------------
local function buildFormation(level)
  local aliens = {}
  local startY = A.originY + math.min(level - 1, A.maxLevelDrops) * A.levelDropStep

  for row, alienType in ipairs(A.rowTypes) do
    local w, h = Assets.sprites.aliens[alienType][1]:scaledSize(C.SPRITE_SCALE)
    for col = 1, A.cols do
      aliens[#aliens + 1] = {
        type = alienType, row = row, col = col, alive = true,
        x = A.originX + (col - 1) * A.cellWidth + (A.slotWidth - w) / 2,
        y = startY + (row - 1) * A.cellHeight,
        w = w, h = h,
      }
    end
  end
  return aliens
end

function Swarm.new(level)
  local aliens = buildFormation(level)
  return setmetatable({
    level = level,
    aliens = aliens,
    aliveCount = #aliens,
    direction = 1,       -- 1 = direita, -1 = esquerda
    frame = 1,           -- quadro de animação (1 ou 2)
    stepTimer = 0,
    stepIndex = 0,       -- nota atual do batimento (1 a 4)
    shootTimer = 1,
  }, Swarm)
end

-- Consultas --------------------------------------------------
--- Iterador sobre os aliens vivos:  for alien in swarm:eachAlive() do ... end
function Swarm:eachAlive()
  local i = 0
  return function()
    repeat i = i + 1 until i > #self.aliens or self.aliens[i].alive
    return self.aliens[i]
  end
end

function Swarm:isCleared()
  return self.aliveCount == 0
end

--- Algum alien chegou à linha `lineY` (altura da nave)?
function Swarm:hasInvaded(lineY)
  for alien in self:eachAlive() do
    if alien.y + alien.h >= lineY then return true end
  end
  return false
end

function Swarm:horizontalBounds()
  local minX, maxX = math.huge, -math.huge
  for alien in self:eachAlive() do
    minX = math.min(minX, alien.x)
    maxX = math.max(maxX, alien.x + alien.w)
  end
  return minX, maxX
end

--- Remove um alien e devolve os pontos que ele vale.
function Swarm:kill(alien)
  alien.alive = false
  self.aliveCount = self.aliveCount - 1
  return A.types[alien.type].points
end

-- Movimento --------------------------------------------------
--- Quanto menos aliens, menor o intervalo entre passos (mais rápido).
function Swarm:stepDelay()
  local fraction = self.aliveCount / TOTAL_ALIENS
  return (A.stepDelayMin + A.stepDelayRange * fraction)
       / (1 + A.speedupPerLevel * (self.level - 1))
end

function Swarm:step()
  local minX, maxX = self:horizontalBounds()
  local dx = self.direction * A.stepDistance
  local hitsEdge = (self.direction == 1  and maxX + dx > C.WIDTH - C.MARGIN)
                or (self.direction == -1 and minX + dx < C.MARGIN)

  if hitsEdge then
    self.direction = -self.direction
    for alien in self:eachAlive() do alien.y = alien.y + A.dropDistance end
  else
    for alien in self:eachAlive() do alien.x = alien.x + dx end
  end

  self.frame = 3 - self.frame                 -- alterna 1 <-> 2
  self.stepIndex = self.stepIndex % 4 + 1
  Audio.playStep(self.stepIndex)
end

--- Avança o relógio do enxame. Devolve true se ele deu um passo.
function Swarm:update(dt)
  self.stepTimer = self.stepTimer + dt
  if self.stepTimer < self:stepDelay() then return false end

  self.stepTimer = 0
  self:step()
  return true
end

-- Tiros ------------------------------------------------------
function Swarm:maxBullets()
  return math.min(A.maxBulletsBase + math.floor(self.level / 2), A.maxBulletsCap)
end

--- O alien mais baixo de cada coluna (só eles podem atirar).
function Swarm:bottomAliens()
  local byColumn = {}
  for alien in self:eachAlive() do
    local current = byColumn[alien.col]
    if not current or alien.y > current.y then byColumn[alien.col] = alien end
  end

  local list = {}
  for _, alien in pairs(byColumn) do list[#list + 1] = alien end
  return list
end

--- Escolhe quem atira: às vezes o alien mais próximo do jogador.
function Swarm:pickShooter(target)
  local candidates = self:bottomAliens()
  if #candidates == 0 then return nil end

  if math.random() < A.aimChance then
    local targetX = target.x + target.w / 2
    local best, bestDistance = nil, math.huge
    for _, alien in ipairs(candidates) do
      local distance = math.abs(alien.x + alien.w / 2 - targetX)
      if distance < bestDistance then best, bestDistance = alien, distance end
    end
    return best
  end

  return candidates[math.random(#candidates)]
end

--- Conta o tempo até o próximo disparo. Devolve um AlienBullet ou nil.
--- @param activeBullets number  quantos tiros inimigos já estão na tela
--- @param target table         jogador (para a mira)
function Swarm:updateShooting(dt, activeBullets, target)
  self.shootTimer = self.shootTimer - dt
  if self.shootTimer > 0 or activeBullets >= self:maxBullets() then return nil end

  local shooter = self:pickShooter(target)
  self.shootTimer = Util.randomRange(A.shootDelayMin, A.shootDelayRange)
                  / (1 + A.shootSpeedupPerLevel * self.level)
  if not shooter then return nil end

  local speed = A.bulletBaseSpeed + self.level * A.bulletSpeedPerLevel
  return AlienBullet.new(shooter.x + shooter.w / 2, shooter.y + shooter.h, speed)
end

-- Desenho ----------------------------------------------------
function Swarm:draw()
  for alien in self:eachAlive() do
    love.graphics.setColor(A.types[alien.type].color)
    Assets.sprites.aliens[alien.type][self.frame]:draw(alien.x, alien.y, C.SPRITE_SCALE)
  end
end

return Swarm
