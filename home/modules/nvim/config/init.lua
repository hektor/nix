-- https://github.com/nix-community/nix-wrapper-modules/blob/fc3e6579bb446e6bbdc8f0f11aea149e350fe8f6/templates/neovim/init.lua#L5-L28
do
  -- Set up a global in a way that also handles non-nix compat
  local ok
  local isNix = vim.g.nix_info_plugin_name ~= nil
  ok, _G.nixInfo = pcall(require, vim.g.nix_info_plugin_name)
  if not ok then
    vim.g.nix_info_plugin_name = "nix-info"
    package.loaded[vim.g.nix_info_plugin_name] = setmetatable({}, {
      __call = function(_, default)
        return default
      end,
    })
    _G.nixInfo = require(vim.g.nix_info_plugin_name)
    -- If you always use the fetcher function to fetch nix values,
    -- rather than indexing into the tables directly,
    -- it will use the value you specified as the default
  end
  nixInfo.isNix = isNix
end

vim.opt.termguicolors = true
vim.api.nvim_set_hl(0, "Normal", { ctermbg = "NONE", bg = "NONE" })

require("base")
require("cursor")
require("fold")
require("netrw")
require("ftdetect")
require("pandoc")
require("keymaps")
require("highlight")
require("statusline")
require("diagnostic")
require("utils")
require("zk")
require("skeleton")
require("reload")
require("theme")
