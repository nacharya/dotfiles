-- Treesitter: nvim-treesitter `main` branch installs parsers and queries;
-- Neovim's built-in vim.treesitter does highlighting (see config/autocmds.lua).
-- Requires the `tree-sitter` CLI (brew install tree-sitter-cli) and a C compiler.
return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    build = ':TSUpdate',
    -- main does not support lazy-loading
    lazy = false,
    config = function()
      -- No-op for parsers that are already installed; runs asynchronously.
      require('nvim-treesitter').install {
        'lua', 'python', 'javascript', 'typescript', 'vimdoc', 'vim',
        'regex', 'rust', 'terraform', 'sql', 'dockerfile', 'toml', 'json',
        'java', 'groovy', 'go', 'gitignore', 'graphql', 'yaml', 'make',
        'cmake', 'markdown', 'markdown_inline', 'bash', 'tsx', 'css', 'html',
        'query', 'c',
      }
    end,
  },

  {
    'nvim-treesitter/nvim-treesitter-textobjects',
    branch = 'main',
    -- lazy=false: keymaps must be available from the very first keystroke
    lazy = false,
    config = function()
      -- Global options
      require('nvim-treesitter-textobjects').setup {
        select = { lookahead = true },
        move   = { set_jumps = true },
      }

      local select = require('nvim-treesitter-textobjects.select')
      local move   = require('nvim-treesitter-textobjects.move')
      local swap   = require('nvim-treesitter-textobjects.swap')

      -- ── Select textobjects (operator-pending + visual) ─────────────────
      local select_maps = {
        ['aa'] = '@parameter.outer',
        ['ia'] = '@parameter.inner',
        ['af'] = '@function.outer',
        ['if'] = '@function.inner',
        ['ac'] = '@class.outer',
        ['ic'] = '@class.inner',
      }
      for key, query in pairs(select_maps) do
        vim.keymap.set({ 'x', 'o' }, key, function()
          select.select_textobject(query, 'textobjects')
        end, { desc = 'TS select ' .. query })
      end

      -- ── Move to next/previous textobjects ─────────────────────────────
      vim.keymap.set('n', ']m', function()
        move.goto_next_start('@function.outer', 'textobjects')
      end, { desc = 'Next function start' })

      vim.keymap.set('n', ']]', function()
        move.goto_next_start('@class.outer', 'textobjects')
      end, { desc = 'Next class start' })

      vim.keymap.set('n', ']M', function()
        move.goto_next_end('@function.outer', 'textobjects')
      end, { desc = 'Next function end' })

      vim.keymap.set('n', '][', function()
        move.goto_next_end('@class.outer', 'textobjects')
      end, { desc = 'Next class end' })

      vim.keymap.set('n', '[m', function()
        move.goto_previous_start('@function.outer', 'textobjects')
      end, { desc = 'Prev function start' })

      vim.keymap.set('n', '[[', function()
        move.goto_previous_start('@class.outer', 'textobjects')
      end, { desc = 'Prev class start' })

      vim.keymap.set('n', '[M', function()
        move.goto_previous_end('@function.outer', 'textobjects')
      end, { desc = 'Prev function end' })

      vim.keymap.set('n', '[]', function()
        move.goto_previous_end('@class.outer', 'textobjects')
      end, { desc = 'Prev class end' })

      -- ── Swap parameters ────────────────────────────────────────────────
      vim.keymap.set('n', '<leader>an', function()
        swap.swap_next('@parameter.inner', 'textobjects')
      end, { desc = 'Swap with next parameter' })

      vim.keymap.set('n', '<leader>ap', function()
        swap.swap_previous('@parameter.inner', 'textobjects')
      end, { desc = 'Swap with previous parameter' })
    end,
  },
}
