-- Loads every variable of a 1Password Environment via `op run --environment`.
-- mise.toml: [env] _.op-environment = { environment = "<environment id>" }
local cmd = require("cmd")

-- op runs in an almost empty environment (env -i), so its child's variables are
-- these base ones plus the Environment's.
local base = { HOME = true, USER = true, PATH = true, PWD = true, OLDPWD = true, SHLVL = true, _ = true }

function PLUGIN:MiseEnv(ctx)
  local id = ctx.options.environment
  if not id then
    error('op-environment: set environment = "<1Password Environment ID>"')
  end

  -- Full path to op: an `op` mise shim would re-enter mise.
  -- env -i also drops OP_SERVICE_ACCOUNT_TOKEN, so op signs in through the desktop app.
  local out = cmd.exec(
    'env -i HOME="$HOME" USER="$USER" PATH=/usr/bin:/bin /opt/homebrew/bin/op run --no-masking --environment "$OP_ENV_ID" -- /usr/bin/env',
    { env = { OP_ENV_ID = id } }
  )

  local vars = {}
  for key, value in out:gmatch("([%w_]+)=([^\n]*)\n") do
    if not base[key] then
      table.insert(vars, { key = key, value = value })
    end
  end
  return { env = vars, redact = true }
end
