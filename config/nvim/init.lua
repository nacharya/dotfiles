-- Load private env vars (API keys etc.) before plugins initialise
local env_file = vim.fn.expand("~/.config/xenv/.env")
if vim.fn.filereadable(env_file) == 1 then
  for line in io.lines(env_file) do
    local key, value = line:match('^export%s+([%w_]+)="(.-)"')
    if key and value then
      vim.env[key] = value
    end
  end
end

require 'config.options'
require 'config.keymaps'

-- [[ Install `lazy.nvim` plugin manager ]]
--    See `:help lazy.nvim.txt` or https://github.com/folke/lazy.nvim for more info
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
    local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
    if vim.v.shell_error ~= 0 then
        error('Error cloning lazy.nvim:\n' .. out)
    end
end ---@diagnostic disable-next-line: undefined-field
vim.opt.rtp:prepend(lazypath)

-- [[ Configure and install plugins ]]
--
--  To check the current status of your plugins, run
--    :Lazy
--
--  You can press `?` in this menu for help. Use `:q` to close the window
--
--  To update plugins you can run
--    :Lazy update
--
-- Load autocmds (not auto-sourced since this isn't a LazyVim setup)
require 'config.autocmds'

-- NOTE: Here is where you install your plugins.
require('lazy').setup({
    require 'plugins.colortheme',
    require 'plugins.alpha',
    require 'plugins.oil',
    require 'plugins.telescope',
    require 'plugins.markdown-preview',
    require 'plugins.nvim-lspconfig',
    require 'plugins.indent-blankline',
    require 'plugins.treesitter',
    require 'plugins.bufferline',
    require 'plugins.autocompletion',
    require 'plugins.gitsigns',
    require 'plugins.conform',
    require 'plugins.lualine',
    require 'plugins.misc',
    require 'plugins.miscai',
}, {
    -- No installed plugin needs luarocks; disable to avoid the hererocks
    -- bootstrap error in :checkhealth lazy.
    rocks = { enabled = false },
    ui = {
        -- If you have a Nerd Font, set icons to an empty table which will use the
        -- default lazy.nvim defined Nerd Font icons otherwise define a unicode icons table
        icons = vim.g.have_nerd_font and {} or {
            cmd = '⌘',
            config = '🛠',
            event = '📅',
            ft = '📂',
            init = '⚙',
            keys = '🗝',
            plugin = '🔌',
            runtime = '💻',
            require = '🌙',
            source = '📄',
            start = '🚀',
            task = '📌',
            lazy = '💤 ',
        },
    },
})
