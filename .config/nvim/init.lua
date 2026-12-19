local opt = vim.opt
local map = vim.keymap.set
local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup('init', { clear = true })

opt.ignorecase = true
opt.smartcase = true

opt.expandtab = true
opt.shiftround = true
opt.shiftwidth = 4
opt.tabstop = 4

opt.number = true
opt.list = true
opt.listchars = { tab = '» ', extends = '»', trail = '·', nbsp = '%' }

opt.fileencodings = { 'utf-8', 'euc-jp', 'iso-2022-jp', 'cp932' }

opt.clipboard = 'unnamedplus'

-- === plugins =============================================================
vim.pack.add({
  'https://github.com/kristijanhusak/vim-hybrid-material',
}, { confirm = false })

vim.cmd.colorscheme('hybrid_reverse')

-- === tabs ================================================================
map('n', 'tc', '<Cmd>tabnew<CR><Cmd>tabmove<CR>')
map('n', 'tn', '<Cmd>tabnext<CR>')
map('n', 'tp', '<Cmd>tabprevious<CR>')
map('n', 'th', '<Cmd>-tabmove<CR>')
map('n', 'tl', '<Cmd>+tabmove<CR>')
map('n', 'bn', '<Cmd>bnext<CR>')
map('n', 'bp', '<Cmd>bprevious<CR>')
map('n', 'bd', '<Cmd>bdelete<CR>')
for n = 1, 9 do
  map('n', 'g' .. n, '<Cmd>buffer ' .. n .. '<CR>')
end

map('n', 'sj', '<C-w>j')
map('n', 'sk', '<C-w>k')
map('n', 'sh', '<C-w>h')
map('n', 'sl', '<C-w>l')

-- === find / grep =========================================================
local files_cache

vim.o.findfunc = function(arg)
  files_cache = files_cache or vim.fn.systemlist({ 'rg', '--files' })
  return arg == '' and files_cache or vim.fn.matchfuzzy(files_cache, arg)
end

opt.wildmode = { 'noselect:lastused', 'full' }

autocmd('CmdlineEnter', {
  group = augroup,
  pattern = ':',
  callback = function()
    files_cache = nil
  end,
})

-- :find系のときだけ、入力のたびに候補を出し直して絞り込めるようにする
autocmd('CmdlineChanged', {
  group = augroup,
  pattern = ':',
  callback = function()
    if vim.fn.getcmdline():match('^%s*%a*find?%s') then
      vim.fn.wildtrigger()
    end
  end,
})

opt.grepprg = 'rg --vimgrep --smart-case'

autocmd('QuickFixCmdPost', {
  group = augroup,
  pattern = 'grep',
  command = 'cwindow',
})

local function grep_cword()
  vim.cmd('silent grep! -w -F -- ' .. vim.fn.shellescape(vim.fn.expand('<cword>')))
end

map('n', 'bg', ':tabfind ')
map('n', 'bc', function()
  return ':tabfind ' .. vim.fn.expand('<cword>')
end, { expr = true })
map('n', 'bf', ':silent grep! ')
map('n', 'bb', grep_cword)

autocmd('BufEnter', {
  group = augroup,
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= '' then
      return
    end
    map('n', '<C-]>', grep_cword, { buffer = ev.buf })
    map('n', [[<C-\>]], function()
      vim.cmd('tab split')
      grep_cword()
    end, { buffer = ev.buf })
    map('n', '<C-j>', '<Cmd>jumps<CR>', { buffer = ev.buf })
  end,
})

-- === misc ================================================================
map('', '<C-p>', '<C-o>')
map('', '<C-n>', '<C-i>')

map('i', '<BS>', '<Del>')
map('i', '<C-f>', '<C-x><C-o>')
map('i', '<Tab>', function()
  return vim.fn.pumvisible() == 1 and '<C-n>' or '<Tab>'
end, { expr = true })

map('v', 's', '!sort<CR>')
map('v', 'w', [[:s/\(..\)/\\x\1/g<CR>]])

map('n', '<S-Tab>', '<<')
map('i', '<S-Tab>', '<C-d>')

autocmd('FileType', {
  group = augroup,
  callback = function()
    vim.opt_local.formatoptions:remove({ 'r', 'o' })
  end,
})
