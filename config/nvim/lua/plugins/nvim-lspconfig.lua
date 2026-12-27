return {
  'neovim/nvim-lspconfig',
  lazy = false,

  -- How to add an LSP for a specific programming language?
  -- 1. Install the language server binary (brew, npm, cargo, ...).
  -- 2. Add <name> = '<binary>' to the servers table below, plus a vim.lsp.config(<name>, ...)
  --    call if it needs custom settings. Servers whose binary isn't on $PATH are skipped.
  -- Hint (find <name> here): https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md
  -- See `:help lspconfig-nvim-0.11` for the vim.lsp.config/vim.lsp.enable API.
  config = function()
    -- No capabilities wrapper needed: coq v2 picks up LSP completions with
    -- Neovim 0.12's default client capabilities.

    -- clangd:
    -- Case 1. For CMake Users
    --     $ cmake -DCMAKE_EXPORT_COMPILE_COMMANDS=ON .
    -- Case 2. For Bazel Users, use https://github.com/hedronvision/bazel-compile-commands-extractor
    -- Case 3. If you don't use any build tool and all files in a project use the same build flags
    --     Place your compiler flags in the compile_flags.txt file, located in the root directory
    --     of your project. Each line in the file should contain a single compiler flag.
    -- src: https://clangd.llvm.org/installation#compile_commandsjson
    vim.lsp.config('clangd', {
      -- Default list minus 'c.doxygen'/'cpp.doxygen', which Neovim doesn't know
      filetypes = { 'c', 'cpp', 'objc', 'objcpp', 'cuda' },
    })
    vim.lsp.config('gopls', {
      filetypes = { 'go', 'gomod', 'gowork', 'gotmpl' }, -- This ensures gopls works with Go files
      settings = { -- Optional: Configure gopls settings
        --  e.g., format on save, etc.
      },
    })
    vim.lsp.config('tinymist', {
      settings = {
        formatterMode = 'typstyle',
        exportPdf = 'onType',
        semanticTokens = 'disable',
      },
    })
    vim.lsp.config('pylsp', {
      settings = {
        -- configure plugins in pylsp
        pylsp = {
          plugins = {
            pyflakes = { enabled = false },
            pylint = { enabled = false },
            pycodestyle = { enabled = false },
          },
        },
      },
    })

    -- <name> = binary that must be on $PATH; servers without it are not enabled.
    local servers = {
      clangd = 'clangd',
      gopls = 'gopls',
      bashls = 'bash-language-server',
      rust_analyzer = 'rust-analyzer',
      hls = 'haskell-language-server-wrapper',
      ocamllsp = 'ocamllsp',
      ruby_lsp = 'ruby-lsp',
      -- src: https://docs.astral.sh/ruff/editors/setup/#neovim
      ruff = 'ruff',
      -- TypeScript 7's native `tsc --lsp` (ts_ls needs the pre-7 JS tsserver)
      tsc = 'tsc',
      elixirls = 'elixir-ls',
      tinymist = 'tinymist',
      pylsp = 'pylsp',
      lua_ls = 'lua-language-server',
    }
    for name, bin in pairs(servers) do
      if vim.fn.executable(bin) == 1 then
        vim.lsp.enable(name)
      end
    end
  end,
}
