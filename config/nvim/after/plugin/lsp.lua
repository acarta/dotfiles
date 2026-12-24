-- ============================================================
-- Global LSP defaults & keymaps
-- ============================================================
vim.lsp.config('*', {
    -- cmp_nvim_lsp advertises snippet + completionItem/resolve support, which
    -- servers need to send argument placeholders and auto-import edits.
    capabilities = require('cmp_nvim_lsp').default_capabilities(),
})

vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(ev)
        local opts = { buffer = ev.buf, remap = false }
        vim.keymap.set('n', 'gd',        vim.lsp.buf.definition,    opts)
        vim.keymap.set('n', 'gD',        vim.lsp.buf.declaration,   opts)
        vim.keymap.set('n', 'gi',        vim.lsp.buf.implementation,opts)
        vim.keymap.set('n', 'K',         vim.lsp.buf.hover,         opts)
        vim.keymap.set('n', '<leader>vrn',       vim.lsp.buf.rename,        opts)
        vim.keymap.set('n', '<leader>vra',       vim.lsp.buf.code_action,   opts)
        vim.keymap.set('n', '<leader>vrr',       vim.lsp.buf.references,    opts)
        vim.keymap.set('n', '<leader>vd', vim.diagnostic.open_float, opts)
        vim.keymap.set('n', '[d',        vim.diagnostic.goto_prev,  opts)
        vim.keymap.set('n', ']d',        vim.diagnostic.goto_next,  opts)
    end
})

-- ============================================================
-- Server configs (must come before enable() calls)
-- ============================================================

vim.lsp.config('lua_ls', {
    cmd = { 'lua-language-server' },
    filetypes = { 'lua' },
    root_markers = { '.luarc.json', '.git' },
    settings = {
        Lua = {
            runtime = { version = 'LuaJIT' },
            diagnostics = { globals = { 'vim' } },
            workspace = {
                library = vim.api.nvim_get_runtime_file("", true),
                checkThirdParty = false,
            },
            telemetry = { enable = false },
        },
    },
})

vim.lsp.config('julials', {
    cmd = {
        "julia",
        "--project=" .. vim.fn.expand("~/.julia/environments/lsp/"),
        "--startup-file=no",
        "--history-file=no",
        "-e", [[
            using Pkg
            Pkg.instantiate()
            using LanguageServer
            depot_path = get(ENV, "JULIA_DEPOT_PATH", "")
            project_path = let
                dirname(something(
                    Base.load_path_expand((
                        p = get(ENV, "JULIA_PROJECT", nothing);
                        p === nothing ? nothing : isempty(p) ? nothing : p
                    )),
                    Base.current_project(),
                    get(Base.load_path(), 1, nothing),
                    Base.load_path_expand("@v#.#"),
                ))
            end
            @info "Running language server" VERSION pwd() project_path depot_path
            server = LanguageServer.LanguageServerInstance(stdin, stdout, project_path, depot_path)
            server.runlinter = true
            run(server)
        ]]
    },
    filetypes = { 'julia' },
    root_markers = { "Project.toml", "JuliaProject.toml", ".git" },
    settings = {}
})

vim.lsp.config('texlab', {
    cmd = { 'texlab' },
    filetypes = { 'tex', 'bib' },
    root_markers = { '.git', '.' },
    settings = {
        texlab = {
            forwardSearch = {
                executable = "/Applications/Skim.app/Contents/SharedSupport/displayline",
                args = { "-reuse", "%l", "%p", "%f" },
            },
            chktex = { onOpenAndSave = true },
        },
    },
})

vim.lsp.config('clangd', {
    cmd = { "clangd", "--background-index", "--clang-tidy", "--header-insertion=iwyu", "--completion-style=detailed" },
    filetypes = { 'c', 'cpp', 'objc', 'objcpp', 'cuda' },
    root_markers = { "compile_commands.json", ".clangd", "CMakeLists.txt", ".git" },
})

vim.lsp.config('basedpyright', {
    cmd = { 'basedpyright-langserver', '--stdio' },
    filetypes = { 'python' },
    root_markers = { 'pyproject.toml', 'setup.py', 'setup.cfg', 'pyrightconfig.json', '.git' },
    settings = {
        python = {
            pythonPath = vim.fn.exepath('python3'),
        }
    }
})

vim.lsp.config('bashls', {
    cmd = { 'bash-language-server', 'start' },
    filetypes = { 'sh', 'bash' },
    root_markers = { '.git', '.' },
})
vim.lsp.config('cmake', {
    cmd = { 'cmake-language-server' },
    filetypes = { 'cmake' },
    root_markers = { 'CMakeLists.txt', '.git' },
})
vim.lsp.config('fortls', {
    cmd = { 'fortls' },
    filetypes = { 'fortran' },
    root_markers = { '.fortls', '.git' },
})
vim.lsp.config('glsl_analyzer', {
    cmd = { 'glsl_analyzer' },
    filetypes = { 'glsl' },
    root_markers = { '.git', '.' },
})
vim.lsp.config('jsonls', {
    cmd = { 'vscode-json-language-server', '--stdio' },
    filetypes = { 'json', 'jsonc' },
    -- Skip big files: the whole document is shipped over JSON-RPC and re-validated on change.
    root_dir = function(bufnr, on_dir)
        if vim.b[bufnr].bigfile then return end
        on_dir(vim.fs.root(bufnr, '.git') or vim.fn.getcwd())
    end,
})
-- Root a Kotlin/Android buffer at the top of its Gradle build (settings.gradle[.kts]),
-- not the nearest module build.gradle -- otherwise every module spawns its own
-- server with its own classpath resolution, index, and JVM heap.
local function gradle_root(bufnr, on_dir)
    local root = vim.fs.root(bufnr, { 'settings.gradle.kts', 'settings.gradle' })
        or vim.fs.root(bufnr, { 'build.gradle.kts', 'build.gradle', 'gradlew' })
        or vim.fs.root(bufnr, '.git')
    if root then on_dir(root) end
end

local kls_storage = vim.fn.stdpath('cache') .. '/kotlin-language-server'
vim.fn.mkdir(kls_storage, 'p')  -- KLS won't create it; silently falls back to an in-memory index

vim.lsp.config('kotlin_language_server', {
    cmd = { 'kotlin-language-server' },
    filetypes = { 'kotlin' },
    root_dir = gradle_root,
    cmd_env = {
        KOTLIN_LANGUAGE_SERVER_OPTS = '-Xmx6g -XX:+UseG1GC -XX:+UseStringDeduplication',
    },
    init_options = {
        -- Persist the symbol index across restarts instead of re-indexing from scratch.
        storagePath = kls_storage,
    },
    settings = {
        kotlin = {
            compiler = { jvm = { target = '17' } },
            linting  = { debounceTime = 1000 },
            -- Analyzing .gradle.kts scripts is a big memory sink and rarely useful.
            scripts  = { enabled = false, buildScriptsEnabled = false },
        },
    },
})
vim.lsp.config('ltex', {
    cmd = { 'ltex-ls' },
    filetypes = { 'tex', 'bib' },  -- removed markdown/rst to stop attaching to Python files
    root_markers = { '.git' },      -- removed "." fallback
})
vim.lsp.config('marksman', {
    cmd = { 'marksman', 'server' },
    filetypes = { 'markdown' },
    root_markers = { '.marksman.toml', '.git' },  -- removed "." fallback
})
vim.lsp.config('rust_analyzer', {
    cmd = { 'rust-analyzer' },
    filetypes = { 'rust' },
    root_markers = { 'Cargo.toml', '.git' },
})
vim.lsp.config('taplo', {
    cmd = { 'taplo', 'lsp', 'stdio' },
    filetypes = { 'toml' },
    root_markers = { '.git', '.' },
})

-- ============================================================
-- Mason setup
-- ============================================================
require('mason').setup({})
require('mason-lspconfig').setup({
    ensure_installed = {
        "clangd", "cmake", "ltex", "kotlin_language_server",
        "lua_ls", "marksman", "taplo", "bashls", "fortls",
        "rust_analyzer", "jsonls", "basedpyright", "glsl_analyzer",
        "texlab",
    },
    automatic_enable = false,
})

-- ============================================================
-- Enable all servers explicitly
-- ============================================================
vim.lsp.enable({
    'julials',
    'clangd',
    'basedpyright',
    'lua_ls',
    'texlab',
    'kotlin_language_server',
    'cmake',
    'ltex',
    'marksman',
    'taplo',
    'bashls',
    'fortls',
    'rust_analyzer',
    'jsonls',
    'glsl_analyzer',
})

-- ============================================================
-- Retroactive keymaps for buffers attached before this file loaded
-- ============================================================
for _, client in ipairs(vim.lsp.get_clients()) do
    for _, bufnr in ipairs(vim.lsp.get_buffers_by_client_id(client.id)) do
        local opts = { buffer = bufnr, remap = false }
        vim.keymap.set('n', 'gd',        vim.lsp.buf.definition,    opts)
        vim.keymap.set('n', 'gD',        vim.lsp.buf.declaration,   opts)
        vim.keymap.set('n', 'gi',        vim.lsp.buf.implementation,opts)
        vim.keymap.set('n', 'K',         vim.lsp.buf.hover,         opts)
        vim.keymap.set('n', 'grn',       vim.lsp.buf.rename,        opts)
        vim.keymap.set('n', 'gra',       vim.lsp.buf.code_action,   opts)
        vim.keymap.set('n', 'grr',       vim.lsp.buf.references,    opts)
        vim.keymap.set('n', '<leader>d', vim.diagnostic.open_float, opts)
        vim.keymap.set('n', '[d',        vim.diagnostic.goto_prev,  opts)
        vim.keymap.set('n', ']d',        vim.diagnostic.goto_next,  opts)
    end
end

-- ============================================================
-- nvim-cmp
-- ============================================================
local cmp = require('cmp')
local cmp_select = { behavior = cmp.SelectBehavior.Select }
local luasnip = require('luasnip')

cmp.setup({
    snippet = {
        expand = function(args) luasnip.lsp_expand(args.body) end,
    },
    sources = {
        { name = 'path' },
        { name = 'nvim_lsp' },
        { name = 'nvim_lua' },
        { name = 'luasnip', keyword_length = 2 },
        { name = 'buffer',  keyword_length = 3 },
    },
    mapping = cmp.mapping.preset.insert({
        ['<CR>'] = cmp.mapping.confirm({ select = true }),
        ['<C-Space>'] = cmp.mapping.complete(),
        ['<Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then cmp.select_next_item(cmp_select)
            elseif luasnip.expand_or_jumpable() then luasnip.expand_or_jump()
            else fallback() end
        end, { 'i', 's' }),
        ['<S-Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then cmp.select_prev_item(cmp_select)
            elseif luasnip.jumpable(-1) then luasnip.jump(-1)
            else fallback() end
        end, { 'i', 's' }),
    }),
})

-- ============================================================
-- Misc
-- ============================================================
vim.filetype.add({ extension = { mat = "glsl" } })
