return {
    "neovim/nvim-lspconfig",
    lazy = false,

    -- How to add an LSP for a specific programming language?
    -- 1. Install the language server binary (brew, npm, cargo, ...).
    -- 2. Add its <name> to the vim.lsp.enable list below, plus a vim.lsp.config(<name>, ...)
    --    call if it needs custom settings. Servers whose binary isn't on $PATH are skipped.
    -- Hint (find <name> here): https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md
    -- See `:help lspconfig-nvim-0.11` for the vim.lsp.config/vim.lsp.enable API.
    config = function ()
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
        vim.lsp.config("gopls", {
            filetypes = { "go", "gomod", "gowork", "gotmpl" }, -- This ensures gopls works with Go files
            settings = { -- Optional: Configure gopls settings
                --  e.g., format on save, etc.
            },
        })
        vim.lsp.config("tinymist", {
            settings = {
                formatterMode = "typstyle",
                exportPdf = "onType",
                semanticTokens = "disable",
            },
        })
        vim.lsp.config("pylsp", {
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
        vim.lsp.config("lua_ls", {
            settings = {
                Lua = {
                    runtime = {
                        -- Tell the language server which version of Lua you're using (most likely LuaJIT in the case of Neovim).
                        version = "LuaJIT",
                    },
                    diagnostics = {
                        -- Get the language server to recognize the `vim` global.
                        globals = { "vim" },
                    },
                    workspace = {
                        -- Make the server aware of Neovim runtime files.
                        library = vim.api.nvim_get_runtime_file("", true),
                    },
                    -- Do not send telemetry data containing a randomized but unique identifier.
                    telemetry = {
                        enable = false,
                    },
                },
            },
        })

        vim.lsp.enable({
            "clangd",
            "gopls",
            "bashls",
            "rust_analyzer",
            "hls",
            "ocamllsp",
            "ruby_lsp",
            -- src: https://docs.astral.sh/ruff/editors/setup/#neovim
            "ruff",
            -- TypeScript 7's native `tsc --lsp` (ts_ls needs the pre-7 JS tsserver)
            "tsc",
            "elixirls",
            "tinymist",
            "pylsp",
            "lua_ls",
        })
    end
}
