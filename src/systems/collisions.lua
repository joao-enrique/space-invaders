local C    = require("src.constants")
local Util = require("src.core.util")

local Collisions = {}

--- Tiro do jogador contra: escudos, aliens, UFO e tiros inimigos.
function Collisions.playerBullet(world)
  local player = world.player
  local bullet = player.bullet
  if not bullet then return end

  if world.shields:hit(bullet, true) then
    player.bullet = nil
    return
  end

  for alien in world.swarm:eachAlive() do
    if Util.overlaps(bullet, alien) then
      player.bullet = nil
      world:onAlienKilled(alien)
      return
    end
  end

  if world.ufo.active and Util.overlaps(bullet, world.ufo) then
    player.bullet = nil
    world:onUfoKilled()
    return
  end

  for i, enemyBullet in ipairs(world.alienBullets) do
    if Util.overlaps(bullet, enemyBullet) then
      table.remove(world.alienBullets, i)
      world.particles:explode(enemyBullet.x + enemyBullet.w / 2, enemyBullet.y + enemyBullet.h / 2,
                              C.COLORS.text, 6)
      player.bullet = nil
      return
    end
  end
end

--- Tiros dos aliens contra: chão, escudos e jogador.
function Collisions.alienBullets(world)
  local bullets = world.alienBullets

  for i = #bullets, 1, -1 do
    local bullet = bullets[i]

    if bullet:isOffscreen() or world.shields:hit(bullet, false) then
      table.remove(bullets, i)
    elseif world.player:isVulnerable() and Util.overlaps(bullet, world.player) then
      table.remove(bullets, i)
      world:onPlayerHit()
      return
    end
  end
end

return Collisions
