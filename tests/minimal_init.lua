vim.opt.rtp:prepend(vim.fn.getcwd())
local plenary = vim.env.PLENARY_DIR or vim.fn.expand("~/.local/share/nvim/lazy/plenary.nvim")
vim.opt.rtp:prepend(plenary)
vim.cmd("runtime plugin/plenary.vim")
