------------------------------------------------------------------------------
-- Treesitter: 構文ハイライト・コード理解
------------------------------------------------------------------------------
-- Neovim 0.12 では nvim-treesitter の main ブランチを使う。
-- master は 0.12 のクエリ形式に対応しておらず、起動時に range エラーになる。

local languages = {
  'lua',
  'javascript',
  'typescript',
  'tsx',
  'python',
  'php',
  'ruby',
  'go',
  'gomod',
  'gosum',
  'rust',
  'c',
  'cpp',
  'html',
  'css',
  'scss',
  'json',
  'yaml',
  'toml',
  'xml',
  'bash',
  'dockerfile',
  'terraform',
  'hcl',
  'markdown',
  'markdown_inline',
  'vim',
  'vimdoc',
  'regex',
  'query',
  'git_config',
  'gitcommit',
  'gitignore',
  'diff',
}

local max_filesize = 100 * 1024

local function file_is_too_large(buf)
  local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))
  return ok and stats and stats.size > max_filesize
end

return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false,
  build = ':TSUpdate',
  dependencies = {
    {
      'nvim-treesitter/nvim-treesitter-textobjects',
      branch = 'main',
    },
  },
  config = function()
    vim.treesitter.language.register('json', 'jsonc')
    require('nvim-treesitter').install(languages)

    local textobjects = require('nvim-treesitter-textobjects')
    textobjects.setup({
      select = { lookahead = true },
      move = { set_jumps = true },
    })

    local select = require('nvim-treesitter-textobjects.select')
    local move = require('nvim-treesitter-textobjects.move')

    for _, key in ipairs({
      { 'af', '@function.outer' },
      { 'if', '@function.inner' },
      { 'ac', '@class.outer' },
      { 'ic', '@class.inner' },
      { 'aa', '@parameter.outer' },
      { 'ia', '@parameter.inner' },
    }) do
      vim.keymap.set({ 'x', 'o' }, key[1], function()
        select.select_textobject(key[2], 'textobjects')
      end, { desc = 'Treesitter: ' .. key[2] })
    end

    local function map_move(lhs, method, capture)
      vim.keymap.set({ 'n', 'x', 'o' }, lhs, function()
        move[method](capture, 'textobjects')
      end, { desc = 'Treesitter: ' .. lhs })
    end

    map_move(']f', 'goto_next_start', '@function.outer')
    map_move(']c', 'goto_next_start', '@class.outer')
    map_move(']F', 'goto_next_end', '@function.outer')
    map_move(']C', 'goto_next_end', '@class.outer')
    map_move('[f', 'goto_previous_start', '@function.outer')
    map_move('[c', 'goto_previous_start', '@class.outer')
    map_move('[F', 'goto_previous_end', '@function.outer')
    map_move('[C', 'goto_previous_end', '@class.outer')

    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('dotfiles_treesitter', { clear = true }),
      callback = function(args)
        local buf = args.buf
        if file_is_too_large(buf) then
          return
        end

        local filetype = vim.bo[buf].filetype
        local lang = vim.treesitter.language.get_lang(filetype) or filetype
        if not lang or not vim.treesitter.language.add(lang) then
          return
        end

        vim.treesitter.start(buf, lang)
        vim.wo.foldmethod = 'expr'
        vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
        if filetype ~= 'python' then
          vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}
