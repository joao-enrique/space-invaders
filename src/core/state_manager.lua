local StateManager = {
  states  = {},
  current = nil,
}

function StateManager.register(name, state)
  StateManager.states[name] = state
end

--- Troca de estado; os argumentos extras vão para `enter`.
function StateManager.switch(name, ...)
  local nextState = assert(StateManager.states[name], "estado desconhecido: " .. tostring(name))
  local previous = StateManager.current

  if previous and previous.leave then previous:leave() end
  StateManager.current = nextState
  if nextState.enter then nextState:enter(...) end
end

local function forward(method, ...)
  local state = StateManager.current
  if state and state[method] then state[method](state, ...) end
end

function StateManager.update(dt)      forward("update", dt)      end
function StateManager.draw()          forward("draw")            end
function StateManager.keypressed(key) forward("keypressed", key) end

return StateManager
