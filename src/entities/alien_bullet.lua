-- Tiro dos aliens (desce em "zigue-zague").

local C = require("src.constants")

local AlienBullet = {}
AlienBullet.__index = AlienBullet

--- @param centerX number  centro horizontal do tiro
--- @param topY number     y do topo do tiro (base do alien)
--- @param speed number    velocidade em px/s
function AlienBullet.new(centerX, topY, speed)
  local w, h = C.ALIENS.bulletWidth, C.ALIENS.bulletHeight
  return setmetatable({
    x = centerX - w / 2,
    y = topY,
    w = w,
    h = h,
    speed = speed,
    age = 0,
  }, AlienBullet)
end

function AlienBullet:update(dt)
  self.y = self.y + self.speed * dt
  self.age = self.age + dt
end

function AlienBullet:isOffscreen()
  return self.y > C.GROUND_Y
end

function AlienBullet:draw()
  local frame = math.floor(self.age * 14)
  local piece = self.h / 4          -- 4 blocos empilhados
  local shift = self.w / 3          -- quanto cada bloco "balança"

  love.graphics.setColor(C.COLORS.alienBullet)
  for i = 0, 3 do
    love.graphics.rectangle("fill", self.x + ((i + frame) % 2) * shift, self.y + i * piece,
                            self.w - shift, piece)
  end
end

return AlienBullet
