require("modus-themes").setup({
    style = "auto", -- follow vim.o.background: light -> modus_operandi, dark -> modus_vivendi
    variants = {
        modus_operandi = "tinted",
        modus_vivendi = "tinted",
    },
})

require("auto-dark-mode").setup({
    update_interval = 1000,
    set_dark_mode = function()
        vim.o.background = "dark"
        vim.cmd("colorscheme modus_vivendi")
    end,
    set_light_mode = function()
        vim.o.background = "light"
        vim.cmd("colorscheme modus_operandi")
    end,
})
