# Space Invaders — LÖVE2D

Recriação do clássico em Lua com [LÖVE](https://love2d.org) 11.x.
Sem assets externos: sprites e sons são gerados por código.

## Como jogar

```bash
love .                  # janela 1280x720 (redimensionável)
love . --fullscreen     # já abre em tela cheia (ideal para TV)
```

Ou use o arquivo `space-invaders.love` (duplo clique, com o LÖVE instalado).

| Tecla            | Ação      |
|------------------|-----------|
| ← → / A D        | Mover     |
| Espaço / ↑ / W   | Atirar    |
| P                | Pausar    |
| F / F11 / Alt+Enter | Tela cheia |
| Esc              | Sair      |

## Tela (TV e qualquer monitor)

- **Proporção 16:9**: o jogo é desenhado numa tela virtual de 1280×720 e escalado
  automaticamente para qualquer resolução (720p, 1080p, 4K...).
- **Responsivo**: ao redimensionar a janela, a proporção é mantida com barras
  pretas (letterbox/pillarbox) — funciona em 4:3, ultrawide etc.
- **Tela cheia nativa** (`desktop`): usa a resolução da própria TV, sem trocar o modo de vídeo.
- **Área segura de TV**: HUD e textos ficam ~5% para dentro das bordas, pois muitas TVs
  cortam a imagem (overscan). Ajuste em `SAFE_X` / `SAFE_Y` (`src/constants.lua`).
- **Texto nítido**: as fontes são recriadas na resolução real a cada resize.
- Em telas pequenas (notebooks), a janela inicial é reduzida automaticamente para caber.

## Estrutura

```
space-invaders/
├── main.lua                 # ponto de entrada (só repassa callbacks)
├── conf.lua                 # configuração da janela
└── src/
    ├── constants.lua        # TODO o balanceamento, layout e cores
    ├── core/                # infraestrutura genérica
    │   ├── assets.lua       #   carrega sprites e fontes
    │   ├── audio.lua        #   sons procedurais
    │   ├── controls.lua     #   mapeamento de teclas
    │   ├── fonts.lua        #   fontes recriadas por escala
    │   ├── screen.lua       #   tela virtual 16:9, escala, letterbox, tela cheia
    │   ├── sprite.lua       #   bitmap de texto -> imagem
    │   ├── state_manager.lua#   troca de estados (menu/jogo/fim)
    │   └── util.lua         #   overlaps, clamp, random
    ├── data/
    │   └── sprites.lua      # desenhos dos sprites (editáveis!)
    ├── game/                # regras e dados da partida
    │   ├── highscore.lua    #   recorde persistente
    │   └── session.lua      #   pontos, vidas, nível
    ├── entities/            # objetos do jogo
    │   ├── player.lua, player_bullet.lua
    │   ├── swarm.lua, alien_bullet.lua
    │   ├── shields.lua, ufo.lua
    │   └── particles.lua
    ├── systems/
    │   └── collisions.lua   # colisões dos tiros
    ├── states/              # telas
    │   ├── menu.lua, play.lua, gameover.lua
    └── ui/                  # interface
        ├── hud.lua, starfield.lua, text.lua
```

## Dicas para modificar

- **Resolução virtual / área segura / tamanho das fontes**: `src/constants.lua`.
- **Dificuldade**: edite `src/constants.lua` (vidas, velocidade, chance de mira...).
- **Sprites**: edite os bitmaps em `src/data/sprites.lua`.
- **Sons**: ajuste as "receitas" em `src/core/audio.lua`.
- **Teclas**: `src/core/controls.lua`.
- **Novo estado/tela**: crie um módulo em `src/states/` com
  `enter/update/draw/keypressed` e registre-o em `main.lua`.
