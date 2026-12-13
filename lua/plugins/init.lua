---Plugin loader built on Neovim's native `vim.pack` (0.12+).
---
---Convention
---  * each `lua/plugins/<topic>.lua` returns a list of plugin specs
---  * this loader installs them with a single `vim.pack.add()` call, then runs
---    every spec's `config()` in `priority` order
---  * files starting with `_` are ignored (helpers/spec fragments)
---
---Spec = |vim.pack.Spec| (`src`, `name`, `version`) plus:
---  * `priority` (number, default 50)  lower `config()` runs first
---  * `config`   (fun())               runs after all plugins are on 'runtimepath'
---  * `enabled`  (boolean|fun())       skip this plugin entirely
---
---Spec files are executed *while* 'init.lua' is sourced, i.e. before plugin/
---files are sourced. Keep them side-effect free: `require()` plugin modules
---inside `config()`, or inside the function that actually needs them.

local M = {}

local DEFAULT_PRIORITY = 50

---Directory holding the spec files.
---@return string
function M.dir()
  return vim.fs.joinpath(vim.fn.stdpath('config'), 'lua', 'plugins')
end

---Module names of all spec files ('ui', 'git', ...) in file name order.
---@return string[]
function M.modules()
  local names = {}
  for _, path in ipairs(vim.fn.globpath(M.dir(), '*.lua', false, true)) do
    local name = vim.fn.fnamemodify(path, ':t:r')
    if name ~= 'init' and not vim.startswith(name, '_') then
      names[#names + 1] = name
    end
  end
  table.sort(names)
  return names
end

---@param spec table
---@return boolean
local function enabled(spec)
  if type(spec.enabled) == 'function' then
    return spec.enabled()
  end
  return spec.enabled ~= false
end

---Read every spec file and return the flat list of enabled specs.
---@return table[]
function M.collect()
  local specs = {}
  for _, module in ipairs(M.modules()) do
    local ok, chunk = pcall(require, 'plugins.' .. module)
    if not ok then
      error(('lua/plugins/%s.lua: %s'):format(module, chunk), 0)
    end

    if type(chunk) == 'function' then
      chunk = chunk()
    end
    chunk = chunk or {}
    if chunk.src then -- a file may return a single spec instead of a list
      chunk = { chunk }
    end

    for _, spec in ipairs(chunk) do
      if type(spec) == 'string' then
        spec = { src = spec }
      end
      if type(spec.src) ~= 'string' then
        error(('lua/plugins/%s.lua: spec without `src`'):format(module), 0)
      end
      if enabled(spec) then
        spec._module = module
        specs[#specs + 1] = spec
      end
    end
  end
  return specs
end

---Install missing plugins and put all of them on 'runtimepath'/'packpath'.
---@param specs table[]
local function install(specs)
  local pack_specs = {}
  for _, spec in ipairs(specs) do
    pack_specs[#pack_specs + 1] = { src = spec.src, name = spec.name, version = spec.version }
  end
  vim.pack.add(pack_specs)
end

---Run `config()` for every spec: by priority, then in spec order.
---@param specs table[]
local function configure(specs)
  local ordered = {}
  for index, spec in ipairs(specs) do
    ordered[index] = { index = index, spec = spec }
  end

  table.sort(ordered, function(a, b)
    local pa = a.spec.priority or DEFAULT_PRIORITY
    local pb = b.spec.priority or DEFAULT_PRIORITY
    if pa ~= pb then
      return pa < pb
    end
    return a.index < b.index
  end)

  for _, item in ipairs(ordered) do
    local spec = item.spec
    if spec.config then
      local ok, err = pcall(spec.config)
      if not ok then
        M.notify_error(spec, err)
      end
    end
  end
end

---@param spec table
---@param err string
function M.notify_error(spec, err)
  vim.notify(
    ('lua/plugins/%s.lua (%s): %s'):format(spec._module, spec.name or spec.src, err),
    vim.log.levels.ERROR,
    { title = 'plugin setup failed' }
  )
end

function M.setup()
  local specs = M.collect()
  install(specs)
  configure(specs)
end

return M
