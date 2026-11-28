require("pato.core.highlights")
require("pato.core.options")
require("pato.core.aesthetics")
require("pato.core.keymaps")
require("pato.core.lsp-buffer")
require("pato.core.macro-define")
require("pato.core.docs").setup()
require("pato.core.web").setup()
require("pato.core.image").setup()
require("pato.core.pt-dictionary").setup()
require("pato.core.case-convert").setup()

local ks = require("pato.core.kitty_spacing")

vim.api.nvim_create_augroup("KittySpacing", { clear = true })

vim.api.nvim_create_autocmd("VimEnter", {
  group = "KittySpacing",
  callback = function() ks.zero() end,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
  group = "KittySpacing",
  callback = function() ks.restore() end,
})
