-- UFO bônus: cruza a tela de tempos em tempos valendo pontos extras.
-- Um único objeto é reaproveitado; `active` indica se está voando.

local C      = require("src.constants")
local Assets = require("src.core.assets")
local Audio  = require("src.core.audio")
local Util   = require("src.core.util")

local Ufo = {}
Ufo.__index = Ufo

function Ufo.new()
  local sprite = Assets.sprites.ufo
  local w, h = sprite:scaledSize(C.SPRITE_SCALE)

  return setmetatable({
    sprite = sprite,
    w = w,
    h = h,
    x = 0,
    y = C.UFO.y,
    direction = 1,
    active = false,
    spawnTimer = Util.randomRange(C.UFO.firstDelayMin, C.UFO.firstDelayRange),
    blipTimer = 0,
  }, Ufo)
end

function Ufo:spawn()
  self.active = true
  self.direction = math.random() < 0.5 and 1 or -1
  self.x = self.direction == 1 and -self.w or C.WIDTH
  self.blipTimer = 0
end

function Ufo:despawn()
  self.active = false
  self.spawnTimer = Util.randomRange(C.UFO.delayMin, C.UFO.delayRange)
end

--- Chamado quando o UFO é atingido. Devolve os pontos ganhos.
function Ufo:destroy()
  local points = C.UFO.points[math.random(#C.UFO.points)]
  self:despawn()
  return points
end

function Ufo:center()
  return self.x + self.w / 2, self.y + self.h / 2
end

--- @param aliensLeft number  quantos aliens ainda estão vivos
function Ufo:update(dt, aliensLeft)
  if self.active then
    self.x = self.x + self.direction * C.UFO.speed * dt

    self.blipTimer = self.blipTimer - dt
    if self.blipTimer <= 0 then
      Audio.play("ufo")
      self.blipTimer = C.UFO.blipInterval
    end

    if self.x < -self.w - 10 or self.x > C.WIDTH + 10 then
      self:despawn()
    end
  else
    self.spawnTimer = self.spawnTimer - dt
    if self.spawnTimer <= 0 and aliensLeft > C.UFO.minAliensToSpawn then
      self:spawn()
    end
  end
end

function Ufo:draw()
  if not self.active then return end
  love.graphics.setColor(C.COLORS.ufo)
  self.sprite:draw(self.x, self.y, C.SPRITE_SCALE)
end

return Ufo
