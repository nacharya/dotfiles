return {
  -- main one
  {
    'ms-jpq/coq_nvim',
    branch = 'coq',
    lazy = false, -- REQUIRED: coq must be available at startup
    dependencies = {
      -- 9000+ Snippets
      { 'ms-jpq/coq.artifacts', branch = 'artifacts' },

      -- lua & third party sources -- See https://github.com/ms-jpq/coq.thirdparty
      -- Need to **configure separately**
      { 'ms-jpq/coq.thirdparty', branch = '3p' },
      -- - shell repl
      -- - nvim lua api
      -- - scientific calculator
      -- - comment banner
      -- - etc
    },
    init = function()
      -- coq v2 attaches on setup() — there is no `auto_start` (or `xdg`) option.
      vim.g.coq_settings = {
        -- Your COQ settings here
      }
    end,
  },
}
