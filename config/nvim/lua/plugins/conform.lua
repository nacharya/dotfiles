-- Format on save (replaces the old none-ls setup).
return {
  'stevearc/conform.nvim',
  event = { 'BufWritePre' },
  cmd = { 'ConformInfo' },
  keys = {
    {
      '<leader>f',
      function()
        require('conform').format { async = true, lsp_format = 'fallback' }
      end,
      mode = { 'n', 'v' },
      desc = '[F]ormat buffer',
    },
  },
  opts = {
    formatters_by_ft = {
      lua = { 'stylua' },
      -- organize imports (old: ruff --extend-select I) then format
      python = { 'ruff_organize_imports', 'ruff_format' },
      sh = { 'shfmt' },
      bash = { 'shfmt' },
      html = { 'prettier' },
      json = { 'prettier' },
      yaml = { 'prettier' },
      markdown = { 'prettier' },
      terraform = { 'terraform_fmt' },
      tf = { 'terraform_fmt' },
    },
    -- Fall back to LSP formatting for filetypes without a configured formatter.
    format_on_save = function(bufnr)
      -- Respect a "save without auto-formatting" toggle via a buffer/global flag.
      if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
        return
      end
      return { timeout_ms = 1000, lsp_format = 'fallback' }
    end,
    formatters = {
      shfmt = {
        prepend_args = { '-i', '4' }, -- 4-space indent (matches old none-ls config)
      },
    },
  },
}
