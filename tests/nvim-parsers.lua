-- Fails unless every treesitter parser listed in config/nvim compiles and installs.
-- Usage: nvim --headless -c 'luafile tests/nvim-parsers.lua'
local function run()
  -- Read the parser list from the real config, so it isn't duplicated here.
  local real = require('nvim-treesitter')
  local wanted
  package.loaded['nvim-treesitter'] = { install = function(langs) wanted = langs end }
  package.loaded['plugins.treesitter'] = nil
  local ok, err = pcall(function() require('plugins.treesitter')[1].config() end)
  package.loaded['nvim-treesitter'] = real
  assert(ok, err)
  assert(wanted and #wanted > 0, 'no parsers found in plugins/treesitter.lua')

  -- Neovim's bundled parsers don't count: look only at what nvim-treesitter compiled.
  local function find_missing()
    local installed = real.get_installed('parsers')
    return vim.tbl_filter(function(lang) return not vim.list_contains(installed, lang) end, wanted)
  end

  -- The config starts compiling at startup. Let that finish: stop waiting once
  -- everything is there, or when no new parser has appeared for 15 seconds.
  local count, changed = #find_missing(), vim.uv.now()
  vim.wait(300000, function()
    local n = #find_missing()
    if n ~= count then
      count, changed = n, vim.uv.now()
    end
    return n == 0 or vim.uv.now() - changed > 15000
  end, 500)

  -- Retry what is left. `force` is needed because install() skips a language whose
  -- queries exist even if its parser doesn't. This also prints the reason for a failure.
  local missing = find_missing()
  if #missing > 0 then
    real.install(missing, { force = true, summary = true }):wait(300000)
    missing = find_missing()
  end
  assert(#missing == 0, 'parsers not installed: ' .. table.concat(missing, ', '))
  -- Load by path: on a first run the parser directory is newer than the runtimepath.
  local dir = require('nvim-treesitter.config').get_install_dir('parser')
  for _, lang in ipairs(wanted) do
    local loaded, why = vim.treesitter.language.add(lang, { path = vim.fs.joinpath(dir, lang .. '.so') })
    assert(loaded, ('parser does not load: %s (%s)'):format(lang, tostring(why)))
  end
  return #wanted
end

local ok, result = pcall(run)
if ok then
  io.stdout:write(('\nPASS: %d treesitter parsers installed\n'):format(result))
  vim.cmd('qa!')
else
  io.stderr:write('\nFAIL: ' .. tostring(result) .. '\n')
  vim.cmd('cquit 1')
end
