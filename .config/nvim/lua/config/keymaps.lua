-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Quick spelling helpers (]s/[s jump typos, z= pick replacement, <leader>ca harper-ls quick fix)
vim.keymap.set("n", "<leader>zf", "1z=", { desc = "Auto-fix word with top spelling suggestion" })
vim.keymap.set("n", "<leader>ts", "<cmd>setlocal spell!<cr>", { desc = "Toggle buffer spellcheck" })
