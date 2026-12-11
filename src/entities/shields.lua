-- Os escudos (bunkers). Cada um é uma grade de blocos que se
-- desgasta com tiros e com o contato dos aliens.

local C    = require("src.constants")
local Util = require("src.core.util")

local S = C.SHIELDS

-- ------------------------------------------------------------
--  Bunker: um único escudo
-- ------------------------------------------------------------
local Bunker = {}
Bunker.__index = Bunker

--- O bloco (row, col) faz parte do formato do escudo?
local function isSolid(row, col)
  -- cantos superiores arredondados
  local cut = S.cornerSize - row
  if row < S.cornerSize and (col < cut or col > S.cols - 1 - cut) then return false end
  -- vão na parte de baixo
  if row >= S.gapFirstRow and col >= S.gapFirstCol and col <= S.gapLastCol then return false end
  return true
end

function Bunker.new(x)
  local self = setmetatable({
    x = x, y = S.y,
    w = S.cols * S.cell,
    h = S.rows * S.cell,
    blocks = {},   -- blocks[linha][coluna] = true/false (índices a partir de 0)
  }, Bunker)

  for row = 0, S.rows - 1 do
    self.blocks[row] = {}
    for col = 0, S.cols - 1 do
      self.blocks[row][col] = isSolid(row, col)
    end
  end
  return self
end

--- Faixa de blocos coberta por um retângulo: col0, col1, row0, row1.
function Bunker:blockRange(rect)
  local cell = S.cell
  local col0 = math.max(0, math.floor((rect.x - self.x) / cell))
  local col1 = math.min(S.cols - 1, math.floor((rect.x + rect.w - self.x) / cell))
  local row0 = math.max(0, math.floor((rect.y - self.y) / cell))
  local row1 = math.min(S.rows - 1, math.floor((rect.y + rect.h - self.y) / cell))
  return col0, col1, row0, row1
end

--- Destrói o bloco atingido e alguns vizinhos ao acaso.
function Bunker:erode(row, col)
  for r = row - S.erodeRadius, row + S.erodeRadius do
    local line = self.blocks[r]
    if line then
      for c = col - S.erodeRadius, col + S.erodeRadius do
        local isCenter = (r == row and c == col)
        if line[c] and (isCenter or math.random() < S.erodeChance) then
          line[c] = false
        end
      end
    end
  end
end

--- Tiro contra o escudo. `fromBelow`: o tiro sobe (atinge primeiro as linhas de baixo).
function Bunker:hit(rect, fromBelow)
  if not Util.overlaps(rect, self) then return false end

  local col0, col1, row0, row1 = self:blockRange(rect)
  local first, last, step = row0, row1, 1
  if fromBelow then first, last, step = row1, row0, -1 end

  for row = first, last, step do
    for col = col0, col1 do
      if self.blocks[row][col] then
        self:erode(row, col)
        return true
      end
    end
  end
  return false
end

--- Apaga todos os blocos sob o retângulo (usado quando os aliens passam).
function Bunker:eraseArea(rect)
  if not Util.overlaps(rect, self) then return end

  local col0, col1, row0, row1 = self:blockRange(rect)
  for row = row0, row1 do
    for col = col0, col1 do self.blocks[row][col] = false end
  end
end

function Bunker:draw()
  for row = 0, S.rows - 1 do
    for col = 0, S.cols - 1 do
      if self.blocks[row][col] then
        love.graphics.rectangle("fill", self.x + col * S.cell, self.y + row * S.cell, S.cell, S.cell)
      end
    end
  end
end

-- ------------------------------------------------------------
--  Shields: o conjunto de escudos
-- ------------------------------------------------------------
local Shields = {}
Shields.__index = Shields

function Shields.new()
  local bunkers = {}
  for i = 1, S.count do
    local centerX = C.WIDTH / S.count * (i - 0.5)
    bunkers[i] = Bunker.new(centerX - S.cols * S.cell / 2)
  end
  return setmetatable({ bunkers = bunkers }, Shields)
end

--- Algum escudo foi atingido por `rect`? (erode e devolve true)
function Shields:hit(rect, fromBelow)
  for _, bunker in ipairs(self.bunkers) do
    if bunker:hit(rect, fromBelow) then return true end
  end
  return false
end

function Shields:erase(rect)
  for _, bunker in ipairs(self.bunkers) do bunker:eraseArea(rect) end
end

function Shields:draw()
  love.graphics.setColor(C.COLORS.green)
  for _, bunker in ipairs(self.bunkers) do bunker:draw() end
end

return Shields
