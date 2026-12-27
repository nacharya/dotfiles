return {
  {
    "github/copilot.vim",
    lazy = false,
    init = function()
      -- Run the language server bundled with the plugin instead of fetching it
      -- via `npx`, and run it with a known-good system Node. A `node` earlier
      -- on PATH (e.g. ~/.local/bin) may not be runnable on this OS, which makes
      -- the client quit with exit code 126; `npx` would hit the same `node`.
      vim.g.copilot_npx = false
      for _, node in ipairs({ "/opt/homebrew/bin/node", "/usr/local/bin/node", "/usr/bin/node" }) do
        if vim.fn.executable(node) == 1 then
          vim.g.copilot_node_command = node
          break
        end
      end
    end,
    config = function()
      -- Disable default Tab mapping so it doesn't conflict with completion
      vim.g.copilot_no_tab_map = true
      -- Accept suggestion with Ctrl+J (like VS Code's Tab accept)
      vim.keymap.set("i", "<C-j>", 'copilot#Accept("\\<CR>")', {
        expr = true,
        replace_keycodes = false,
        desc = "Copilot: Accept suggestion",
      })
      -- Cycle suggestions (<C-[> is the same byte as <Esc>, so use Alt instead)
      vim.keymap.set("i", "<M-]>", "<Plug>(copilot-next)", { desc = "Copilot: Next suggestion" })
      vim.keymap.set("i", "<M-[>", "<Plug>(copilot-previous)", { desc = "Copilot: Previous suggestion" })
      -- Dismiss suggestion
      vim.keymap.set("i", "<C-e>", "<Plug>(copilot-dismiss)", { desc = "Copilot: Dismiss suggestion" })
    end,
  },
  {
    -- Claude Code IDE integration: runs the `claude` CLI in a split and speaks the
    -- same protocol as the VS Code extension (selection context, diff review, /ide).
    "coder/claudecode.nvim",
    -- Load at startup so the IDE server is up for `/ide` from an external `claude`
    lazy = false,
    opts = {
      terminal = {
        provider = "native", -- built-in :terminal, no snacks.nvim dependency
        split_side = "right",
        split_width_percentage = 0.4,
      },
    },
    keys = {
      { "<leader>cc", "<cmd>ClaudeCode<cr>", desc = "Claude: Toggle" },
      { "<leader>cf", "<cmd>ClaudeCodeFocus<cr>", desc = "Claude: Focus" },
      { "<leader>cr", "<cmd>ClaudeCode --resume<cr>", desc = "Claude: Resume session" },
      { "<leader>cC", "<cmd>ClaudeCode --continue<cr>", desc = "Claude: Continue last session" },
      { "<leader>cb", "<cmd>ClaudeCodeAdd %<cr>", desc = "Claude: Add buffer to context" },
      { "<leader>cs", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Claude: Send selection" },
      { "<leader>ca", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Claude: Accept diff" },
      { "<leader>cd", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Claude: Reject diff" },
    },
  },
  {
    "folke/noice.nvim",
    config = function()
      require("noice").setup({
        lsp = {
          -- Render LSP markdown (hover, signature help) through noice/treesitter
          override = {
            ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
            ["vim.lsp.util.stylize_markdown"] = true,
          },
        },
        routes = {
          {
            filter = {
              event = 'msg_show',
              any = {
                { find = '%d+L, %d+B' },
                { find = '; after #%d+' },
                { find = '; before #%d+' },
                { find = '%d fewer lines' },
                { find = '%d more lines' },
              },
            },
            opts = { skip = true },
          }
        },
        presets = {
          bottom_search = true,
          command_palette = true,
          long_message_to_split = true,
          lsp_doc_border = false,
        },
      })
    end,
    dependencies = {
      "MunifTanjim/nui.nvim",
      -- Backend for noice's `notify` view (auto-detected when present).
      "rcarriga/nvim-notify",
    },
  },
}
