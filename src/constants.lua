local C = {}

C.WIDTH  = 1280
C.HEIGHT = 720

C.SPRITE_SCALE = 4 

C.SAFE_X = 64
C.SAFE_Y = 36

C.MARGIN    = C.SAFE_X 
C.TOP_LIMIT = 76 
C.GROUND_Y  = C.HEIGHT - 76 

C.WAVE_CLEAR_DELAY = 1.5 
C.PARTICLE_SIZE    = 4

C.FONT_SIZES = { small = 26, medium = 36, large = 80 }

C.COLORS = {
  background  = { 0.02, 0.02, 0.06 },
  text        = { 1, 1, 1 },
  muted       = { 0.8, 0.8, 0.8 },
  accent      = { 1, 1, 0.4 },
  danger      = { 1, 0.3, 0.3 },
  green       = { 0.3, 1, 0.3 },
  ufo         = { 1, 0.3, 0.3 },
  alienBullet = { 1, 0.9, 0.5 },
  overlay     = { 0, 0, 0, 0.65 },
}

C.PLAYER = {
  y                    = C.GROUND_Y - 40,
  speed                = 512,
  initialLives         = 3,
  maxLives             = 6,
  deathDuration        = 1.6,
  invulnerableDuration = 2,
  extraLifeEvery       = 1500,
  bulletSpeed          = 900,
  bulletWidth          = 4,
  bulletHeight         = 16,
}

local ALIEN_COLS, ALIEN_CELL_W, ALIEN_SLOT_W = 11, 64, 48

C.ALIENS = {
  cols       = ALIEN_COLS,
  rowTypes   = { 1, 2, 2, 3, 3 },
  slotWidth  = ALIEN_SLOT_W,
  cellWidth  = ALIEN_CELL_W,
  cellHeight = 52,
  originX    = (C.WIDTH - ((ALIEN_COLS - 1) * ALIEN_CELL_W + ALIEN_SLOT_W)) / 2,
  originY    = 140,

  levelDropStep = 20,
  maxLevelDrops = 5,

  stepDistance = 18,
  dropDistance = 32,

  stepDelayMin    = 0.03,
  stepDelayRange  = 0.55,
  speedupPerLevel = 0.08,

  maxBulletsBase       = 3,
  maxBulletsCap        = 6,
  shootDelayMin        = 0.4,
  shootDelayRange      = 0.8,
  shootSpeedupPerLevel = 0.1,
  aimChance            = 0.3,
  bulletWidth          = 9,
  bulletHeight         = 24,
  bulletBaseSpeed      = 380,
  bulletSpeedPerLevel  = 24,

  types = {
    [1] = { points = 30, color = { 0.4, 1, 1 } },
    [2] = { points = 20, color = { 1, 1, 0.4 } },
    [3] = { points = 10, color = { 1, 0.5, 0.6 } },
  },
}

C.UFO = {
  y                = 86,
  speed            = 220,
  firstDelayMin    = 12,
  firstDelayRange  = 10,
  delayMin         = 15,
  delayRange       = 10,
  minAliensToSpawn = 8,
  blipInterval     = 0.25,
  points           = { 50, 100, 150, 300 },
}

C.SHIELDS = {
  count  = 4,
  cols   = 22,
  rows   = 16,
  cell   = 4,
  y      = C.HEIGHT - 230,

  cornerSize   = 5,
  gapFirstRow  = 11,
  gapFirstCol  = 7,
  gapLastCol   = 14,

  erodeRadius  = 2,
  erodeChance  = 0.45,
}

return C
