-- Tiro do jogador (sobe em linha reta).

local C = require("src.constants")

local PlayerBullet = {}
PlayerBullet.__index = PlayerBullet

--- @param centerX number  centro horizontal do tiro
--- @param bottomY number  y da base do tiro (topo da nave)
function PlayerBullet.new(centerX, bottomY)
  local w, h = C.PLAYER.bulletWidth, C.PLAYER.bulletHeight
  return setmetatable({
    x = centerX - w / 2,
    y = bottomY - h,
    w = w,
    h = h,
    speed = C.PLAYER.bulletSpeed,
  }, PlayerBullet)
end

function PlayerBullet:update(dt)
  self.y = self.y - self.speed * dt
end

function PlayerBullet:isOffscreen()
  return self.y + self.h < C.TOP_LIMIT
end

function PlayerBullet:draw()
  love.graphics.setColor(C.COLORS.text)
  love.graphics.rectangle("fill", self.x, self.y, self.w, self.h)
end

return PlayerBullet
