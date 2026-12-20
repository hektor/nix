if not nixInfo(false, "settings", "languages", "tailwind") then
  return
end

require("tailwind-fold").setup({ ft = { "html", "svelte", "typescriptreact" } })
