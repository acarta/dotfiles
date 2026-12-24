vim.g.neoformat_enabled_python      = { 'black' }
vim.g.neoformat_enabled_shell       = { 'shfmt' }
vim.g.neoformat_enabled_cpp         = { 'clangformat' }
vim.g.neoformat_enabled_c           = { 'clangformat' }
vim.g.neoformat_enabled_cmake       = { 'cmakeformat' }
vim.g.neoformat_enabled_julia       = { 'juliaformatter' }
vim.g.neoformat_enabled_kotlin      = { 'ktlint' }
vim.g.neoformat_enabled_rust        = { 'rustfmt' }
vim.g.neoformat_enabled_toml        = { 'taplo' }
vim.g.neoformat_enabled_json        = { 'jq' }  -- prettier isn't installed; jq is fast on big files

vim.g.shfmt_opt = "-ci"

-- Format current buffer with <leader>f
vim.keymap.set('n', '<leader>f', function()
    local ft = vim.bo.filetype
    if ft == 'julia' then
        local filepath = vim.fn.expand('%:p')
        vim.fn.jobstart({
            'julia', '-e',
            'using JuliaFormatter; format("' .. filepath .. '")'
        }, {
            on_exit = function()
                vim.schedule(function()
                    vim.cmd('checktime')
                end)
            end
        })
    else
        vim.cmd('Neoformat')
    end
end, { desc = 'Format buffer' })

-- Format visual selection with <leader>f
vim.keymap.set('v', '<leader>f', ':Neoformat<CR>', { desc = 'Format selection' })
