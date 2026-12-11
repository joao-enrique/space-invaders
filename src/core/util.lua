-- Funções utilitárias genéricas.

local Util = {}

--- Colisão entre dois retângulos (tabelas com x, y, w, h).
function Util.overlaps(a, b)
  return a.x < b.x + b.w and b.x < a.x + a.w
     and a.y < b.y + b.h and b.y < a.y + a.h
end

--- Limita `value` ao intervalo [min, max].
function Util.clamp(value, min, max)
  return math.max(min, math.min(max, value))
end

--- Número aleatório em [min, min + range).
function Util.randomRange(min, range)
  return min + math.random() * range
end

return Util
