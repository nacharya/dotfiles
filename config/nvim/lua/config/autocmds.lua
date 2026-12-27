-- Autocmds, required from init.lua before lazy.nvim setup.
-- Add any additional autocmds here with `vim.api.nvim_create_autocmd`.

-- Enable Neovim's built-in treesitter highlighting for all supported languages.
-- Patterns are filetypes, not parser names (e.g. 'typescriptreact' uses the tsx parser).
-- This replaces nvim-treesitter's `highlight = { enable = true }` module.
vim.api.nvim_create_autocmd('FileType', {
  pattern = {
    'lua', 'python', 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'css', 'html',
    'rust', 'go', 'java', 'groovy', 'c',
    'bash', 'sh',
    'markdown',
    'sql', 'dockerfile', 'toml', 'json', 'yaml',
    'graphql', 'make', 'cmake', 'vim', 'help', 'regex', 'query',
    'gitignore',
  },
  callback = function(ev)
    -- pcall: silently skip if the parser isn't installed yet
    pcall(vim.treesitter.start, ev.buf)
  end,
  desc = 'Enable built-in treesitter highlighting',
})

-- Register custom file extensions (previously in treesitter.lua)
vim.filetype.add { extension = { pipeline    = 'groovy'    } }
vim.filetype.add { extension = { multibranch = 'groovy'    } }
vim.filetype.add { extension = { gotmpl      = 'gotmpl'    } } -- Go templates (gopls)
