# Builtin Treesitter Migration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace nvim-treesitter's auto-loaded modules with Neovim 0.12.1 built-in treesitter, eliminating the broken `query_predicates.lua` directives that crash on Neovim 0.12.1.

**Architecture:** Neovim 0.12.1 includes treesitter with `vim.treesitter.start()` for highlighting. We block nvim-treesitter's plugin auto-loading (via `vim.g.loaded_nvim_treesitter`) so its broken directives never register, while still using its `install` module for parser management. Highlighting moves to a FileType autocmd. Textobjects are wired directly to `nvim-treesitter-textobjects` module functions — that plugin already uses `vim.treesitter` natively and needs no nvim-treesitter.configs bridge.

**Tech Stack:** Neovim 0.12.1 built-in treesitter (`vim.treesitter`), nvim-treesitter (parser install only), nvim-treesitter-textobjects (standalone), lazy.nvim

---

## File Map

| File | Change |
|------|--------|
| `lua/config/options.lua` | Add `vim.g.loaded_nvim_treesitter = true` at the top |
| `lua/plugins/treesitter.lua` | Full rewrite — remove configs.setup, wire textobjects keymaps directly |
| `lua/config/autocmds.lua` | Add FileType autocmd to call `vim.treesitter.start()` |
| `lua/plugins/misc.lua` | Revert render-markdown ft fix (re-add `"markdown"`) |

---

### Task 1: Block nvim-treesitter's plugin auto-loader

`plugin/nvim-treesitter.lua` (auto-sourced by Neovim) calls `require("nvim-treesitter").setup()` which loads `query_predicates.lua` — the file with the Neovim 0.12.1-incompatible directives. Setting `vim.g.loaded_nvim_treesitter = true` before plugins load makes that plugin file return early.

**Files:**
- Modify: `lua/config/options.lua` (top of file)

- [ ] **Step 1: Add the guard to options.lua**

  Open `lua/config/options.lua` and add this as the very first line, before any `vim.o` or `vim.opt` calls:

  ```lua
  -- Prevent nvim-treesitter's plugin/nvim-treesitter.lua from auto-loading.
  -- That file calls require("nvim-treesitter").setup() which loads query_predicates.lua,
  -- which is broken on Neovim 0.12.1. We use Neovim's built-in treesitter instead.
  vim.g.loaded_nvim_treesitter = true
  ```

- [ ] **Step 2: Verify the guard works**

  Launch nvim and run:
  ```
  :lua print(package.loaded["nvim-treesitter.query_predicates"])
  ```
  Expected output: `nil`  
  (If it prints a table, the guard isn't firing early enough — ensure the line is truly the first line in options.lua.)

---

### Task 2: Rewrite treesitter.lua

Remove the entire `require('nvim-treesitter.configs').setup()` call. Keep nvim-treesitter as a lazy.nvim plugin (so lazy keeps its parser directory on `rtp`), but only call `require('nvim-treesitter.install').ensure_installed(...)` — that module does NOT load `query_predicates`. Wire all textobject keymaps directly to module functions.

**Files:**
- Modify: `lua/plugins/treesitter.lua` (full rewrite)

- [ ] **Step 1: Replace treesitter.lua with the new config**

  Replace the entire contents of `lua/plugins/treesitter.lua` with:

  ```lua
  -- Treesitter: use Neovim 0.12.1 built-in for highlighting/indent.
  -- nvim-treesitter is kept only as a parser installer — we NEVER call
  -- require('nvim-treesitter.configs').setup() to avoid loading query_predicates.lua.
  return {
    {
      'nvim-treesitter/nvim-treesitter',
      branch = 'master',
      build = ':TSUpdate',
      -- VeryLazy so it runs after UI is ready (parser install may take a moment)
      event = 'VeryLazy',
      config = function()
        -- Only call the install module — does NOT load query_predicates
        require('nvim-treesitter.install').ensure_installed {
          'lua', 'python', 'javascript', 'typescript', 'vimdoc', 'vim',
          'regex', 'rust', 'terraform', 'sql', 'dockerfile', 'toml', 'json',
          'java', 'groovy', 'go', 'gitignore', 'graphql', 'yaml', 'make',
          'cmake', 'markdown', 'markdown_inline', 'bash', 'tsx', 'css', 'html',
          'query', 'c',
        }

        -- File extension → filetype mappings (unchanged from before)
        vim.filetype.add { extension = { tf       = 'terraform'   } }
        vim.filetype.add { extension = { tfvars   = 'terraform'   } }
        vim.filetype.add { extension = { pipeline = 'groovy'      } }
        vim.filetype.add { extension = { multibranch = 'groovy'   } }
      end,
    },

    {
      'nvim-treesitter/nvim-treesitter-textobjects',
      dependencies = { 'nvim-treesitter/nvim-treesitter' },
      event = 'VeryLazy',
      config = function()
        -- Global options (replaces the textobjects section of nvim-treesitter.configs)
        require('nvim-treesitter-textobjects').setup {
          select = { lookahead = true },
          move   = { set_jumps = true },
        }

        local select = require('nvim-treesitter-textobjects.select')
        local move   = require('nvim-treesitter-textobjects.move')
        local swap   = require('nvim-treesitter-textobjects.swap')

        -- ── Select textobjects ─────────────────────────────────────────────
        -- Works in operator-pending ('o') and visual ('x') mode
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
        vim.keymap.set('n', '<leader>a', function()
          swap.swap_next('@parameter.inner', 'textobjects')
        end, { desc = 'Swap with next parameter' })

        vim.keymap.set('n', '<leader>A', function()
          swap.swap_previous('@parameter.inner', 'textobjects')
        end, { desc = 'Swap with previous parameter' })
      end,
    },
  }
  ```

- [ ] **Step 2: Restart nvim and check for errors**

  ```
  nvim lua/plugins/treesitter.lua
  ```
  Expected: no red error messages at startup.  
  Run `:messages` to review any warnings.

---

### Task 3: Add FileType autocmd for built-in treesitter highlighting

`vim.treesitter.start(bufnr)` replaces nvim-treesitter's `highlight = { enable = true }`. It tells Neovim to use the treesitter parser for the current buffer's filetype. Indent is handled by `vim.bo.indentexpr` which Neovim sets automatically when treesitter is active.

**Files:**
- Modify: `lua/config/autocmds.lua`

- [ ] **Step 1: Add the FileType autocmd**

  Append to `lua/config/autocmds.lua`:

  ```lua
  -- Enable Neovim 0.12.1 built-in treesitter highlighting for all supported languages.
  -- This replaces nvim-treesitter's `highlight = { enable = true }` module.
  vim.api.nvim_create_autocmd('FileType', {
    pattern = {
      'lua', 'python', 'javascript', 'typescript', 'tsx', 'css', 'html',
      'rust', 'go', 'java', 'groovy', 'c',
      'bash', 'sh',
      'markdown', 'markdown_inline',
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
  ```

- [ ] **Step 2: Verify highlighting works**

  Open a Lua file:
  ```
  nvim lua/plugins/treesitter.lua
  ```
  Expected: syntax highlighting is present (keywords coloured, strings coloured).

  Confirm it's treesitter-based (not regex):
  ```
  :Inspect
  ```
  The output should show `@keyword`, `@string`, etc. (treesitter captures), not `Keyword`, `String` (legacy vim syntax groups).

---

### Task 4: Re-enable render-markdown for markdown files

We previously restricted `render-markdown.nvim` to `ft = { "codecompanion" }` as a workaround. Now that `query_predicates.lua` never loads (Task 1), render-markdown can safely parse markdown with treesitter injections.

**Files:**
- Modify: `lua/plugins/misc.lua` line 84

- [ ] **Step 1: Restore the original ft list**

  In `lua/plugins/misc.lua`, find:
  ```lua
  { "MeanderingProgrammer/render-markdown.nvim", ft = { "codecompanion" } },
  ```
  Change it back to:
  ```lua
  { "MeanderingProgrammer/render-markdown.nvim", ft = { "markdown", "codecompanion" } },
  ```

- [ ] **Step 2: Verify no treesitter errors on markdown files**

  ```
  nvim notes/nvim-overall.md
  ```
  Expected: no error messages, markdown renders correctly (headings, bold, code blocks styled by render-markdown).

  Run the headless check to confirm no warnings:
  ```bash
  nvim --headless -u ~/.config/nvim/init.lua notes/nvim-overall.md "+quit" 2>&1
  ```
  Expected: no `attempt to call method 'range'` errors. Only acceptable output is the `vim.tbl_flatten is deprecated` warning (from a different plugin — not related to this migration).

---

### Task 5: Smoke-test textobjects and incremental highlights

- [ ] **Step 1: Test textobject selection**

  Open a Lua file with a function:
  ```
  nvim lua/plugins/treesitter.lua
  ```
  Position cursor inside a function body, then press `vaf` (visual select, around-function).  
  Expected: the entire function including its definition line is selected.

- [ ] **Step 2: Test move keymaps**

  In the same Lua file, press `]m` in normal mode.  
  Expected: cursor jumps to the start of the next function.

- [ ] **Step 3: Confirm query_predicates is still not loaded**

  ```
  :lua print(package.loaded["nvim-treesitter.query_predicates"])
  ```
  Expected: `nil`

- [ ] **Step 4: Commit**

  ```bash
  cd ~/.config/nvim
  git add lua/config/options.lua lua/plugins/treesitter.lua lua/config/autocmds.lua lua/plugins/misc.lua
  git commit -m "feat: migrate to Neovim 0.12.1 built-in treesitter

  - Block nvim-treesitter plugin auto-load via vim.g.loaded_nvim_treesitter
  - Remove nvim-treesitter.configs.setup() (avoids broken query_predicates)
  - Enable highlighting via vim.treesitter.start() FileType autocmd
  - Wire textobject keymaps directly to nvim-treesitter-textobjects modules
  - Re-enable render-markdown for markdown (root cause of crash fixed)
  "
  ```
