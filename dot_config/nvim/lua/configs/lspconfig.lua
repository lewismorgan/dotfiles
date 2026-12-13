require("nvchad.configs.lspconfig").defaults()

-- lua_ls is configured and enabled by defaults() above, with nvim runtime,
-- NvChad types and lazy.nvim on its library path.

-- Shell: bash-language-server (diagnostics via shellcheck, formatting via shfmt).
-- zsh isn't officially supported by bashls, but completion/hover/go-to-def work well enough.
vim.lsp.config("bashls", {
  filetypes = { "sh", "bash", "zsh" },
})

vim.lsp.enable { "bashls" }
