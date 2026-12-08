------------------------------------------------------------------------------
-- which-key: リーダーキーの候補を表示する
------------------------------------------------------------------------------

return {
  'folke/which-key.nvim',
  event = 'VeryLazy',
  opts = {
    preset = 'modern',
    delay = 400,
  },
  config = function(_, opts)
    local which_key = require('which-key')
    which_key.setup(opts)
    which_key.add({
      { '<leader>b', group = 'バッファ' },
      { '<leader>c', group = 'コード' },
      { '<leader>d', group = 'デバッグ' },
      { '<leader>D', group = 'Dev Container' },
      { '<leader>f', group = '探す' },
      { '<leader>g', group = 'Git' },
      { '<leader>l', group = 'リント' },
      { '<leader>m', group = 'Markdown' },
      { '<leader>o', group = '開く' },
      { '<leader>t', group = 'ターミナル' },
      { '<leader>T', group = 'タブ' },
      { '<leader>w', group = 'ウィンドウ' },
      { '<leader>y', group = 'Yazi' },
    })
  end,
}
