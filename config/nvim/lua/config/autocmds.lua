-- Autocmds, required from init.lua before lazy.nvim setup.
-- Add any additional autocmds here with `vim.api.nvim_create_autocmd`.

-- Enable Neovim 0.12.1 built-in treesitter highlighting for all supported languages.
-- This replaces nvim-treesitter's `highlight = { enable = true }` module.
vim.api.nvim_create_autocmd('FileType', {
  pattern = {
    'lua', 'python', 'javascript', 'typescript', 'tsx', 'css', 'html',
    'rust', 'go', 'java', 'groovy', 'c',
    'bash', 'sh',
    'markdown',
    'terraform', 'sql', 'dockerfile', 'toml', 'json', 'yaml',
    'graphql', 'make', 'cmake', 'vim', 'vimdoc', 'regex', 'query',
    'gitignore',
  },
  callback = function(ev)
    -- pcall: silently skip if the parser isn't installed yet
    pcall(vim.treesitter.start, ev.buf)
  end,
  desc = 'Enable built-in treesitter highlighting',
})

-- Register custom file extensions (previously in treesitter.lua)
vim.filetype.add { extension = { tf          = 'terraform' } }
vim.filetype.add { extension = { tfvars      = 'terraform' } }
vim.filetype.add { extension = { pipeline    = 'groovy'    } }
vim.filetype.add { extension = { multibranch = 'groovy'    } }
vim.filetype.add { extension = { gotmpl      = 'gotmpl'    } } -- Go templates (gopls)
