local C = require("src.constants")

local Starfield = { stars = {} }

function Starfield.init(count)
  Starfield.stars = {}
  for i = 1, count or 140 do
    Starfield.stars[i] = {
      x = math.random(C.WIDTH),
      y = math.random(C.HEIGHT),
      brightness = math.random() * 0.6 + 0.2,
      phase = math.random() * 6,
    }
  end
end

function Starfield.draw()
  local time = love.timer.getTime()
  for _, star in ipairs(Starfield.stars) do
    local twinkle = 0.6 + 0.4 * math.sin(time * 2 + star.phase)
    love.graphics.setColor(1, 1, 1, 0.3 + 0.4 * star.brightness * twinkle)
    love.graphics.rectangle("fill", star.x, star.y, 3, 3)
  end
end

return Starfield
