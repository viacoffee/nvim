-- Servers are installed + enabled by mason-lspconfig (see lua/plugins.lua).

vim.diagnostic.config {
  virtual_text = false,
  severity_sort = true,
}

vim.lsp.config("clangd", {
  cmd = { "clangd", "--background-index", "--clang-tidy", "--header-insertion=never" },
  init_options = { fallbackFlags = { "-std=c11", "-Wall", "-Wextra" } },
})
vim.lsp.enable "clangd"

-- LSP navigation, set per buffer on attach (completion is blink.cmp, see plugins.lua)
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local map = function(keys, fn, desc)
      vim.keymap.set("n", keys, fn, { buffer = ev.buf, desc = "LSP " .. desc })
    end

    map("gd", vim.lsp.buf.definition, "Go to definition")
    map("gD", vim.lsp.buf.declaration, "Go to declaration")
    map("gi", vim.lsp.buf.implementation, "Go to implementation")
    map("gr", vim.lsp.buf.references, "References")
    map("K", vim.lsp.buf.hover, "Hover")
    map("<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("<leader>ra", vim.lsp.buf.rename, "Rename")

  end,
})
