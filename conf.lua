local C = require("src.constants")

function love.conf(t)
  t.identity = "space-invaders" -- pasta de save (onde fica o recorde)

  t.window.title     = "Space Invaders - LÖVE2D"
  t.window.width     = C.WIDTH     -- 1280x720 (16:9)
  t.window.height    = C.HEIGHT
  t.window.resizable = true        -- o jogo escala para qualquer tamanho
  t.window.minwidth  = 640
  t.window.minheight = 360
  t.window.vsync     = 1

  -- módulos que o jogo não usa
  t.modules.joystick = false
  t.modules.physics  = false
  t.modules.video    = false
  t.modules.touch    = false
end
