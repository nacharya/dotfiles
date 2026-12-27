# Using Neovim

Last reviewed: 2026-12-27, on Neovim 0.13.0. Check yours with `:version`.

The leader key is `Space`.

## Layout

- `init.lua`: loads the options, keymaps and autocmds, then the plugins through `lazy.nvim`
- `lua/config/`: `options.lua`, `keymaps.lua`, `autocmds.lua`
- `lua/plugins/`: one file per plugin or group of plugins

| File                    | What it sets up                                                             |
| ----------------------- | --------------------------------------------------------------------------- |
| `alpha.lua`             | Start screen, customized                                                    |
| `autocompletion.lua`    | Completion with `coq`                                                       |
| `bufferline.lua`        | Tab line showing open buffers                                               |
| `colortheme.lua`        | Solarized Osaka theme                                                       |
| `conform.lua`           | Formatting, on save and on demand                                           |
| `gitsigns.lua`          | Git change markers in the gutter                                            |
| `indent-blankline.lua`  | Vertical indentation lines                                                  |
| `lualine.lua`           | Status line                                                                 |
| `markdown-preview.lua`  | Markdown preview in the browser                                             |
| `misc.lua`              | LazyGit, fugitive, which-key, todo-comments, CodeCompanion, render-markdown |
| `miscai.lua`            | Claude Code, and noice for messages and the command line                    |
| `nvim-lspconfig.lua`    | Language servers                                                            |
| `oil.lua`               | File explorer                                                               |
| `telescope.lua`         | Fuzzy finder                                                                |
| `treesitter.lua`        | Syntax parsers and textobjects                                              |

## AI

### Claude Code

Runs the `claude` CLI in a split on the right, connected to Neovim.

| Key          | Mode   | What it does                               |
| ------------ | ------ | ------------------------------------------ |
| `<leader>cc` | normal | Open or hide Claude                        |
| `<leader>cf` | normal | Jump to the Claude window                  |
| `<leader>cr` | normal | Pick an earlier session to resume          |
| `<leader>cC` | normal | Continue the last session                  |
| `<leader>cb` | normal | Add the current file to Claude's context   |
| `<leader>cs` | visual | Send the selected text                     |
| `<leader>ca` | normal | Accept Claude's proposed change            |
| `<leader>cd` | normal | Reject Claude's proposed change            |

- To leave the Claude window: `<C-\><C-n>`, then `<C-h>` to move left.
- To connect a `claude` running in another terminal, type `/ide` in it.
- `:ClaudeCodeStatus` shows the connection state.

### CodeCompanion

Uses Gemini by default, or a local model through LM Studio.

| Key           | Mode           | What it does           |
| ------------- | -------------- | ---------------------- |
| `<leader>aca` | normal, visual | List of actions        |
| `<leader>ai`  | normal, visual | Inline prompt          |
| `<leader>CCG` | normal         | Chat using Gemini      |
| `<leader>CCL` | normal         | Chat using LM Studio   |

## Files with Oil

Open it with `-`, `<leader>e` or `<leader>E`. `<leader>~` opens the home directory.

Inside the Oil window:

| Key     | What it does                                   |
| ------- | ---------------------------------------------- |
| `g?`    | Show all keys                                  |
| `<CR>`  | Open the entry under the cursor                |
| `-`     | Go to the parent directory                     |
| `_`     | Go to Neovim's current directory               |
| `` ` `` | `:cd` to this directory                        |
| `g~`    | `:cd` to this directory, for this tab only     |
| `gs`    | Change the sort order                          |
| `gx`    | Open in an external program                    |
| `g.`    | Show or hide hidden files                      |
| `g\`    | Switch to or from the trash                    |
| `<C-l>` | Refresh                                        |
| `q`     | Close                                          |

To rename, create or delete files, edit the listing like text and save it with `:w`.

## Search with Telescope

| Key                              | What it does                       |
| -------------------------------- | ---------------------------------- |
| `<leader>sf`                     | Find files by name                 |
| `<leader>sg`                     | Search file contents               |
| `<leader>sw`                     | Search for the word under the cursor |
| `<leader>s/`                     | Search in open files               |
| `<leader>/`                      | Search in the current file         |
| `<leader><leader>`, `<leader>sb` | Open buffers                       |
| `<leader>?`, `<leader>s.`        | Recent files                       |
| `<leader>sy`                     | Symbols in the current file        |
| `<leader>sd`                     | Diagnostics                        |
| `<leader>sm`                     | Marks                              |
| `<leader>sh`                     | Help pages                         |
| `<leader>sr`                     | Reopen the last search             |

`:Telescope builtin` lists everything else.

## Git

`<leader>lg` opens LazyGit, the main tool for version control here.

| Key                        | What it does                                 |
| -------------------------- | -------------------------------------------- |
| `<leader>gs`               | Changed files                                |
| `<leader>gf`               | Files tracked by git                         |
| `<leader>gc`, `<leader>gC` | Commits for the repo, or for this file       |
| `<leader>gb`               | Branches                                     |

## Code

### Language servers

A server is only turned on if its program is installed. Active on this machine: C/C++
(`clangd`), Go (`gopls`), Rust (`rust-analyzer`), Python (`pylsp`, `ruff`), Lua
(`lua_ls`), Bash (`bashls`), TypeScript/JavaScript (`tsc`) and Typst (`tinymist`).

To add one, see the comments in `lua/plugins/nvim-lspconfig.lua`.

| Key          | What it does                          |
| ------------ | ------------------------------------- |
| `grn`        | Rename                                |
| `gra`        | Code actions                          |
| `grr`        | References                            |
| `gri`        | Implementation                        |
| `grt`        | Type definition                       |
| `]d`, `[d`   | Next or previous diagnostic           |
| `<leader>d`  | Show the diagnostic on this line      |
| `<leader>q`  | List diagnostics                      |
| `<leader>td` | Turn diagnostics on or off            |

### Formatting

Files are formatted on save. `<leader>f` formats now, and `<leader>sn` saves without
formatting. `:ConformInfo` shows which formatter is used.

### Moving and selecting by structure

| Key          | What it does                                      |
| ------------ | ------------------------------------------------- |
| `]m`, `[m`   | Next or previous function                         |
| `]]`, `[[`   | Next or previous class                            |
| `af`, `if`   | Around or inside a function (`vaf`, `dif`, ...)   |
| `ac`, `ic`   | Around or inside a class                          |
| `aa`, `ia`   | Around or inside a parameter                      |
| `<leader>an` | Swap with the next parameter                      |
| `<leader>ap` | Swap with the previous parameter                  |

## Windows, buffers and tabs

| Key                              | What it does                         |
| -------------------------------- | ------------------------------------ |
| `<leader>v`, `<leader>h`         | Split vertically or horizontally     |
| `<C-h>` `<C-j>` `<C-k>` `<C-l>`  | Move between splits                  |
| Arrow keys                       | Resize the split                     |
| `<leader>se`, `<leader>sx`       | Equalize splits, or close this one   |
| `<Tab>`, `<S-Tab>`               | Next or previous buffer              |
| `<leader>b`, `<leader>x`         | New buffer, or close this one        |
| `<leader>to`, `<leader>tx`       | Open or close a tab                  |
| `<leader>tn`, `<leader>tp`       | Next or previous tab                 |
| `<leader>ss`, `<leader>sl`       | Save or load the session             |

Press `<leader>` and wait to see the available keys in which-key.

## Maintenance

- `:Lazy update` updates plugins, and `:Lazy restore` goes back to the versions in `lazy-lock.json`.
- `:TSUpdate` updates the syntax parsers.
- `:checkhealth` lists problems, and `:checkhealth vim.deprecated` lists deprecated calls.

`lua/config/options.lua` has two temporary workarounds, for `vim.F.if_nil` and
`vim.uri_from_bufnr`. Some plugins still call these, and Neovim 0.15 removes them.
Delete the workarounds once the plugins stop using them.
