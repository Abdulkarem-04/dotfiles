-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Treat extensionless temp prompt files (such as agy external editor buffers) as markdown
-- so LazyVim spellcheck and harper_ls skip backticked code, flags, and file paths.
vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
  group = vim.api.nvim_create_augroup("agy_tmp_prompt_spell", { clear = true }),
  pattern = { "/tmp/*" },
  callback = function(ev)
    if vim.bo[ev.buf].filetype == "" then
      vim.bo[ev.buf].filetype = "markdown"
    end
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.spell = true
  end,
})
