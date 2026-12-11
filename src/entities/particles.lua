local C = require("src.constants")

-- Partículas das explosões.

local Particles = {}
Particles.__index = Particles

function Particles.new()
  return setmetatable({ list = {} }, Particles)
end

--- Cria uma explosão de `count` partículas em (x, y).
function Particles:explode(x, y, color, count)
  for _ = 1, count or 14 do
    local angle = math.random() * math.pi * 2
    local speed = 55 + math.random() * 170
    self.list[#self.list + 1] = {
      x = x, y = y,
      vx = math.cos(angle) * speed,
      vy = math.sin(angle) * speed,
      life = 0.35 + math.random() * 0.45,
      color = color,
    }
  end
end

function Particles:update(dt)
  for i = #self.list, 1, -1 do
    local p = self.list[i]
    p.x = p.x + p.vx * dt
    p.y = p.y + p.vy * dt
    p.life = p.life - dt
    if p.life <= 0 then table.remove(self.list, i) end
  end
end

function Particles:draw()
  for _, p in ipairs(self.list) do
    local c = p.color
    love.graphics.setColor(c[1], c[2], c[3], math.min(1, p.life * 2.5))
    love.graphics.rectangle("fill", p.x, p.y, C.PARTICLE_SIZE, C.PARTICLE_SIZE)
  end
end

return Particles
