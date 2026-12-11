local C     = require("src.constants")
local Fonts = require("src.core.fonts")

local Screen = {
  scale = 1,
  offsetX = 0,
  offsetY = 0,
  pixelWidth = C.WIDTH,    -- tamanho da área de jogo, em pixels reais
  pixelHeight = C.HEIGHT,
}

--- Recalcula escala e margens para uma janela de w x h pixels.
function Screen.resize(w, h)
  local scale = math.min(w / C.WIDTH, h / C.HEIGHT)

  Screen.scale = scale
  Screen.pixelWidth  = math.floor(C.WIDTH * scale + 0.5)
  Screen.pixelHeight = math.floor(C.HEIGHT * scale + 0.5)
  Screen.offsetX = math.floor((w - Screen.pixelWidth) / 2)
  Screen.offsetY = math.floor((h - Screen.pixelHeight) / 2)

  Fonts.rebuild(scale)
end

--- Chamado no início do jogo: ajusta a janela à tela e calcula a escala.
function Screen.init()
  love.graphics.setBackgroundColor(0, 0, 0) -- cor das barras laterais

  -- se 1280x720 não cabe no monitor (ex.: notebook pequeno), reduz mantendo 16:9
  local desktopW, desktopH = love.window.getDesktopDimensions()
  local w, h = love.graphics.getDimensions()
  local fit = math.min(desktopW * 0.92 / w, desktopH * 0.85 / h)
  if fit < 1 then
    love.window.updateMode(math.floor(w * fit), math.floor(h * fit), {})
  end

  Screen.resize(love.graphics.getDimensions())
end

--- Alterna tela cheia (modo "desktop": usa a resolução nativa da TV).
function Screen.toggleFullscreen()
  local goingFullscreen = not love.window.getFullscreen()
  love.window.setFullscreen(goingFullscreen, "desktop")
  love.mouse.setVisible(not goingFullscreen)
  Screen.resize(love.graphics.getDimensions())
end

--- Começa o desenho da cena em coordenadas virtuais.
function Screen.begin()
  love.graphics.push()
  love.graphics.translate(Screen.offsetX, Screen.offsetY)
  love.graphics.scale(Screen.scale)
  love.graphics.setScissor(Screen.offsetX, Screen.offsetY, Screen.pixelWidth, Screen.pixelHeight)

  love.graphics.setColor(C.COLORS.background)
  love.graphics.rectangle("fill", 0, 0, C.WIDTH, C.HEIGHT)
end

function Screen.finish()
  love.graphics.setScissor()
  love.graphics.pop()
end

return Screen
