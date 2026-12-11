-- A nave do jogador: movimento, tiro, morte e renascimento.

local C            = require("src.constants")
local Assets       = require("src.core.assets")
local Audio        = require("src.core.audio")
local Controls     = require("src.core.controls")
local Util         = require("src.core.util")
local PlayerBullet = require("src.entities.player_bullet")

local Player = {}
Player.__index = Player

function Player.new()
  local sprite = Assets.sprites.player
  local w, h = sprite:scaledSize(C.SPRITE_SCALE)

  local self = setmetatable({
    sprite = sprite,
    w = w,
    h = h,
    x = 0,
    y = C.PLAYER.y,
    bullet = nil,            -- só pode haver um tiro na tela
    deathTimer = 0,
    invulnerableTimer = 0,
  }, Player)

  self:centerOnScreen()
  return self
end

function Player:centerOnScreen()
  self.x = C.WIDTH / 2 - self.w / 2
end

-- Estado -----------------------------------------------------
function Player:isDead()
  return self.deathTimer > 0
end

--- Pode ser atingido agora?
function Player:isVulnerable()
  return not self:isDead() and self.invulnerableTimer <= 0
end

function Player:center()
  return self.x + self.w / 2, self.y + self.h / 2
end

-- Ciclo de vida ----------------------------------------------
function Player:kill()
  self.deathTimer = C.PLAYER.deathDuration
  self.bullet = nil
end

--- Conta o tempo de "explosão". Devolve true quando ele termina.
function Player:updateDeath(dt)
  self.deathTimer = self.deathTimer - dt
  return self.deathTimer <= 0
end

function Player:respawn()
  self:centerOnScreen()
  self.invulnerableTimer = C.PLAYER.invulnerableDuration
end

-- Atualização e desenho --------------------------------------
function Player:update(dt)
  self.invulnerableTimer = math.max(0, self.invulnerableTimer - dt)

  local dx = Controls.horizontal() * C.PLAYER.speed * dt
  self.x = Util.clamp(self.x + dx, C.MARGIN, C.WIDTH - C.MARGIN - self.w)

  if Controls.isFiring() and not self.bullet then
    self.bullet = PlayerBullet.new(self.x + self.w / 2, self.y)
    Audio.play("shoot")
  end

  if self.bullet then
    self.bullet:update(dt)
    if self.bullet:isOffscreen() then self.bullet = nil end
  end
end

function Player:draw()
  if not self:isDead() then
    -- pisca enquanto está invulnerável
    local hidden = self.invulnerableTimer > 0 and math.floor(self.invulnerableTimer * 10) % 2 ~= 0
    if not hidden then
      love.graphics.setColor(C.COLORS.green)
      self.sprite:draw(self.x, self.y, C.SPRITE_SCALE)
    end
  end

  if self.bullet then self.bullet:draw() end
end

return Player
