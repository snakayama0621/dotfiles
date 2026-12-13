-- インストール済みプラグインとの契約を検証する。外部サーバー・インストーラーは起動しない。
local root = vim.env.DOTFILES_TEST_REPO .. '/nvim'
local plugins = vim.env.DOTFILES_NVIM_PLUGINS
for _, name in ipairs({ 'mason.nvim', 'mason-nvim-dap.nvim' }) do
  assert(vim.fn.isdirectory(plugins .. '/' .. name) == 1, 'plugin missing: ' .. name)
  vim.opt.rtp:prepend(plugins .. '/' .. name)
end

local passed, failed = 0, 0
local function test(name, callback)
  local ok, err = pcall(callback)
  if ok then
    passed = passed + 1
    io.stdout:write('PASS: ' .. name .. '\n')
  else
    failed = failed + 1
    io.stdout:write('FAIL: ' .. name .. '\n' .. tostring(err) .. '\n')
  end
end

test('DAP の導入対象が実際の Mason パッケージに解決される', function()
  local mapping = require('mason-nvim-dap.mappings.source').nvim_dap_to_package
  local resolved = {}
  for _, dependency in ipairs(dofile(root .. '/lua/plugins/dap.lua')[1].dependencies) do
    if dependency[1] == 'jay-babu/mason-nvim-dap.nvim' then
      for _, adapter in ipairs(dependency.opts.ensure_installed) do
        assert(mapping[adapter], 'unknown DAP adapter: ' .. adapter)
        resolved[mapping[adapter]] = true
      end
    end
  end
  for _, package in ipairs({ 'debugpy', 'delve', 'codelldb', 'js-debug-adapter', 'php-debug-adapter' }) do
    assert(resolved[package], 'package not resolved: ' .. package)
  end
end)

io.stdout:write(('Neovim plugin tests: %d passed, %d failed\n'):format(passed, failed))
vim.cmd(failed == 0 and 'qa!' or 'cquit 1')
