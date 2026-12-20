require("nvchad.configs.lspconfig").defaults()

local servers = { "html", "cssls", "ts_ls", "angularls", "tailwindcss" }

-- Arch's global npm root. The container image installs these packages globally.
local npm_root = "/usr/lib/node_modules"
local local_root = "/usr/local/lib/node_modules"
local angular_node_modules = npm_root .. "/@angular/language-server/node_modules"
local probes = table.concat({ angular_node_modules, npm_root, local_root }, ",")

-- angularls resolves TypeScript and @angular/language-service from these probe
-- locations. The nested language-server node_modules is the most reliable one
-- because it contains matching versions of both packages.
vim.lsp.config("angularls", {
  cmd = {
    "ngserver",
    "--stdio",
    "--tsProbeLocations",
    probes,
    "--ngProbeLocations",
    probes,
    "--tsdk",
    npm_root .. "/typescript/lib",
  },
})

-- ts_ls needs an explicit tsserver.js path when TypeScript is installed globally.
vim.lsp.config("ts_ls", {
  init_options = {
    hostInfo = "neovim",
    tsserver = { path = npm_root .. "/typescript/lib/tsserver.js" },
  },
})

vim.lsp.enable(servers)

-- read :h vim.lsp.config for changing options of lsp servers
