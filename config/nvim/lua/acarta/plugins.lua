-- Plugin manager: Neovim's built-in vim.pack (:help vim.pack, requires Nvim >= 0.12)
--
-- Plugins live in stdpath('data')/site/pack/core/opt. Revisions are recorded in
-- nvim-pack-lock.json next to init.lua: keep it in git.
--
--   :packupdate            review and apply updates (:write to accept, :quit to discard)
--   :packupdate ++lockfile reset every plugin to the revision in the lockfile
--   :packdel <name>        delete a plugin after removing it from this file
--   :checkhealth vim.pack  diagnose problems
--
-- Plugins are added with `:packadd!` semantics while init.lua runs, so their plugin/
-- scripts load at the normal point in startup and after/plugin/*.lua (where all the
-- per-plugin configuration lives) runs after them.

local function gh(repo) return "https://github.com/" .. repo end

-- Build hooks. Registered before vim.pack.add() so they also fire on first install.
vim.api.nvim_create_autocmd("PackChanged", {
    group = vim.api.nvim_create_augroup("acarta_pack_hooks", { clear = true }),
    callback = function(ev)
        local name, kind, path = ev.data.spec.name, ev.data.kind, ev.data.path

        -- Parsers must be rebuilt when nvim-treesitter changes. On first install,
        -- after/plugin/treesitter.lua installs the missing parsers instead.
        if name == "nvim-treesitter" and kind == "update" then
            if not ev.data.active then vim.cmd.packadd("nvim-treesitter") end
            vim.cmd("TSUpdate")
        end

        -- Download markdown-preview's prebuilt server binary (no node/yarn needed).
        if name == "markdown-preview.nvim" and (kind == "install" or kind == "update") then
            local pkg = vim.json.decode(table.concat(vim.fn.readfile(path .. "/package.json"), "\n"))
            vim.system({ "./install.sh", "v" .. pkg.version }, { cwd = path .. "/app" }, function(res)
                if res.code ~= 0 then
                    vim.schedule(function()
                        vim.notify("markdown-preview.nvim: binary download failed:\n" .. res.stderr,
                            vim.log.levels.ERROR)
                    end)
                end
            end)
        end
    end,
})

vim.pack.add({
    -- Dependencies first (vim.pack has no `requires`; list them explicitly)
    gh("nvim-lua/plenary.nvim"),       -- telescope, neovim-tasks
    gh("nvim-tree/nvim-web-devicons"), -- nvim-tree

    { src = gh("nvim-telescope/telescope.nvim"), version = "v0.2.2" },
    { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },

    gh("theprimeagen/harpoon"),
    gh("mbbill/undotree"),
    gh("tpope/vim-fugitive"),

    -- gh("neovim/nvim-lspconfig"),
    gh("williamboman/mason.nvim"),
    gh("williamboman/mason-lspconfig.nvim"),
    gh("hrsh7th/nvim-cmp"),
    gh("hrsh7th/cmp-nvim-lsp"),
    gh("hrsh7th/cmp-path"),
    gh("hrsh7th/cmp-buffer"),
    gh("hrsh7th/cmp-nvim-lua"),
    gh("saadparwaiz1/cmp_luasnip"),
    gh("L3MON4D3/LuaSnip"),

    gh("scrooloose/nerdcommenter"),
    gh("sbdchd/neoformat"),
    gh("windwp/nvim-autopairs"),
    gh("vim-airline/vim-airline"),
    gh("vim-airline/vim-airline-themes"),
    gh("nvim-tree/nvim-tree.lua"),
    gh("aserowy/tmux.nvim"),
    gh("jpalardy/vim-slime"),
    { src = gh("kylechui/nvim-surround"), version = vim.version.range("*") }, -- latest release
    gh("shatur/neovim-tasks"),
    gh("mfussenegger/nvim-dap"),
    gh("JuliaEditorSupport/julia-vim"),
    gh("iamcco/markdown-preview.nvim"),
    gh("f-person/auto-dark-mode.nvim"),
    gh("aklt/plantuml-syntax"),
    -- gh("weirongxu/plantuml-previewer.vim"),
    gh("3rd/image.nvim"),
    gh("3rd/diagram.nvim"),
    gh("tyru/open-browser.vim"),
    gh("lervag/vimtex"),
    gh("tpope/vim-dadbod"),
    gh("kristijanhusak/vim-dadbod-ui"),
    gh("kristijanhusak/vim-dadbod-completion"),
    gh("RaafatTurki/hex.nvim"),

    -- Colorscheme (selected by after/plugin/colors.lua)
    gh("miikanissi/modus-themes.nvim"),
})

-- Plugins that only need a setup() call with default options.
require("nvim-autopairs").setup({})
require("tmux").setup()
require("nvim-surround").setup({})
require("hex").setup()
