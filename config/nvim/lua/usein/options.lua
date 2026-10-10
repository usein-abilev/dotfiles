vim.opt.relativenumber = true
vim.opt.number = true

vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.showmode = true
vim.opt.smartindent = true
vim.opt.scrolloff = 8
vim.opt.inccommand = "split";
vim.opt.smoothscroll = true

vim.opt.laststatus = 2
vim.opt.statusline = "%{toupper(mode())} | %f %y %m %= %l:%c [%p%%]"
vim.opt.termguicolors = true
vim.opt.cursorline = true
vim.opt.signcolumn = "yes"
vim.g.omni_sql_no_default_maps = 1

vim.opt.langmap = table.concat({
    "ФИСВУАПРШОЛДЬТЩЗЙКЫЕГМЦЧНЯ;ABCDEFGHIJKLMNOPQRSTUVWXYZ",
    "фисвуапршолдьтщзйкыегмцчня;abcdefghijklmnopqrstuvwxyz",
    "ёЁ;`~", "хХ;[{", "ъЪ;]}", "№;#",
    "жЖ;\\;:", "эЭ;'\\\"", "бБ;\\,<", "юЮ;.>",
}, ",")
