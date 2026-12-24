require('nvim-treesitter').setup()

-- Parsers and queries are installed into stdpath('data')/site by the `main`
-- branch; installing is async and needs the tree-sitter CLI on $PATH.
local ensure_installed = {
  'bash', 'c', 'cmake', 'cpp', 'json', 'julia', 'kotlin', 'latex', 'lua', -- jsonc buffers use the json parser
  'markdown', 'markdown_inline', 'python', 'query', 'vim', 'vimdoc',
}

local installed = require('nvim-treesitter.config').get_installed('parsers')
local missing = vim.tbl_filter(function(lang)
  return not vim.tbl_contains(installed, lang)
end, ensure_installed)

if #missing > 0 then
  if vim.fn.executable('tree-sitter') == 1 then
    require('nvim-treesitter').install(missing)
  else
    vim.notify('nvim-treesitter: tree-sitter CLI not on $PATH (brew install tree-sitter-cli); '
      .. 'cannot install: ' .. table.concat(missing, ', '), vim.log.levels.WARN)
  end
end

-- True if `lang` has a real highlights query (not just an `; extends` file from
-- a colorscheme's after/ dir). Starting treesitter without one disables regex
-- syntax and leaves the buffer uncolored.
local function has_highlights(lang)
  for _, f in ipairs(vim.treesitter.query.get_files(lang, 'highlights')) do
    if not f:find('/after/queries/', 1, true) then return true end
  end
  return false
end

-- `main` no longer enables highlighting for you.
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('acarta_treesitter', { clear = true }),
  callback = function(ev)
    if vim.b[ev.buf].bigfile then return end
    local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
    if lang and pcall(vim.treesitter.language.add, lang) and has_highlights(lang) then
      pcall(vim.treesitter.start, ev.buf, lang)
    end
  end,
})
