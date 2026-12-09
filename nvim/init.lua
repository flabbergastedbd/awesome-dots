vim.g.mapleader = ";"

vim.pack.add({
  { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
  "https://github.com/folke/snacks.nvim",
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/olimorris/codecompanion.nvim",
  "https://github.com/nvim-lualine/lualine.nvim",
  "https://github.com/lewis6991/gitsigns.nvim",
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/folke/flash.nvim",
})
require("nvim-treesitter").install({ "yaml" })
require("catppuccin").setup({ flavour = "mocha" })
vim.cmd.colorscheme("catppuccin")
require("snacks").setup({
  bigfile = { enabled = true },
  bufdelete = { enabled = true },
  dashboard = {
    enabled = true,
    sections = {
      { section = "header" },
      { section = "keys", gap = 1, padding = 1 },
    },
  },
  dim = { enabled = true },
  explorer = { enabled = true },
  gh = { enabled = true },
  gitbrowse = { enabled = true },
  indent = { enabled = true, animate = { enabled = false } },
  input = { enabled = true },
  lazygit = { enabled = true },
  notifier = { enabled = true },
  picker = { enabled = true },
  quickfile = { enabled = true },
  rename = { enabled = true },
  scope = { enabled = true },
  statuscolumn = { enabled = true },
  words = { enabled = true },
  zen = { enabled = true },
})
require("gitsigns").setup()
require("flash").setup({ modes = { char = { enabled = false } } })
require("lualine").setup({ options = { theme = "catppuccin-mocha" } })
require("codecompanion").setup({
  interactions = { chat = { adapter = "claude_code" } },
  display = { chat = { show_reasoning = false, title = { position = "winbar" }, window = { buflisted = true } } },
  adapters = {
    acp = {
      pi = function()
        return require("codecompanion.adapters").extend("cagent", {
          name = "pi",
          formatted_name = "Pi",
          commands = { default = { "pi-acp" } },
          defaults = { session_config_options = { model = "litellm/muse-spark-open-816b-a42b-nvfp4" } },
        })
      end,
    },
  },
})

local o = vim.opt
o.number = true
o.relativenumber = true
o.wrap = false
o.modelines = 1
o.sidescroll = 10
o.shell = "fish"
o.colorcolumn = "120"
o.exrc = true
o.path:append("**")
o.ignorecase = true
o.backup = true
o.backupdir = vim.fn.stdpath("state") .. "/backup//"
vim.fn.mkdir(vim.fn.stdpath("state") .. "/backup", "p")

vim.cmd.packadd("justify")

vim.g.netrw_liststyle = 3
vim.g.netrw_browse_split = 4
vim.g.netrw_winsize = 25

vim.lsp.config("lua_ls", {
  settings = { Lua = { runtime = { version = "LuaJIT" }, workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } } } },
})
vim.lsp.enable({
  "ty", "ruff", "tombi", "terraformls", "jdtls", "gopls",
  "fish_lsp", "bashls", "rust_analyzer", "lua_ls", "yamlls",
})
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client:supports_method("textDocument/formatting") then
      vim.api.nvim_create_autocmd("BufWritePre", {
        buffer = args.buf,
        callback = function() vim.lsp.buf.format({ bufnr = args.buf, id = client.id }) end,
      })
    end
  end,
})

local map = vim.keymap.set

-- General
map("n", "<space>", "<Nop>")
map("n", "<leader>w", "<Cmd>w<CR>")
map("n", "<leader>x", function() Snacks.bufdelete() end)
map("n", "<leader>z", function() Snacks.zen() end)
map("n", "<leader>n", function() Snacks.notifier.show_history() end)
map("n", "]]", function() Snacks.words.jump(vim.v.count1) end)
map("n", "[[", function() Snacks.words.jump(-vim.v.count1) end)
map("n", "<leader>q", "<Cmd>q<CR>")
map("n", "<Esc><Esc>", '<Cmd>let @/=""<CR>', { silent = true })
map("", "<F11>", "<Cmd>setlocal spell! spelllang=en_us<CR>")

-- Motion
map({ "n", "x", "o" }, "s", function() require("flash").jump() end)
map({ "n", "x", "o" }, "S", function() require("flash").treesitter() end)

-- Windows
map("n", "<C-H>", "<C-W><C-H>")
map("n", "<C-J>", "<C-W><C-J>")
map("n", "<C-K>", "<C-W><C-K>")
map("n", "<C-L>", "<C-W><C-L>")

-- Pickers
map("n", "<leader>f", function() Snacks.picker.files() end)
map("n", "<leader>F", function() Snacks.picker.grep() end)
map("n", "<leader>b", function() Snacks.picker.buffers({ nofile = true }) end)
map("", "'", function() Snacks.picker.marks() end)
map("n", "<leader>d", function() vim.diagnostic.open_float() end)
map("n", "<leader>D", function() Snacks.picker.diagnostics_buffer() end)
map("n", "<leader>e", function() Snacks.explorer() end)
map("n", "<leader>o", function()
  for _, source in ipairs({ "lsp_symbols", "treesitter" }) do
    local open = Snacks.picker.get({ source = source })[1]
    if open then return open:close() end
  end
  local lsp = #vim.lsp.get_clients({ bufnr = 0, method = "textDocument/documentSymbol" }) > 0
  Snacks.picker[lsp and "lsp_symbols" or "treesitter"]({
    layout = { preset = "sidebar", layout = { position = "right" } },
    focus = "input",
    auto_close = false,
    jump = { close = false },
  })
end)
map("n", "<leader>gs", function() Snacks.picker.git_status({ layout = "sidebar" }) end)

-- Git
map("n", "]c", function() if vim.wo.diff then vim.cmd.normal({ "]c", bang = true }) else require("gitsigns").nav_hunk("next") end end)
map("n", "[c", function() if vim.wo.diff then vim.cmd.normal({ "[c", bang = true }) else require("gitsigns").nav_hunk("prev") end end)
map("n", "<leader>gg", function() Snacks.lazygit() end)
map("n", "<leader>gl", function() Snacks.lazygit.log_file() end)
map({ "n", "v" }, "<leader>go", function() Snacks.gitbrowse() end)
map("n", "<leader>hs", function() require("gitsigns").stage_hunk() end)
map("n", "<leader>hr", function() require("gitsigns").reset_hunk() end)
map("n", "<leader>hp", function() require("gitsigns").preview_hunk() end)
map("v", "<leader>hs", function() require("gitsigns").stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end)
map("v", "<leader>hr", function() require("gitsigns").reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end)

-- AI
map("n", "<leader>ac", "<Cmd>CodeCompanionChat Toggle<CR>")
map("v", "<leader>ac", "<Cmd>CodeCompanionChat<CR>")
map("n", "<leader>at", function() require("codecompanion").chat({ window_opts = { layout = "tab" } }) end)
map("v", "<leader>aa", "<Cmd>CodeCompanionChat Add<CR>")
map({ "n", "v" }, "<leader>ap", "<Cmd>CodeCompanionActions<CR>")

-- Completion popup
map("i", "<Tab>", function() return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>" end, { expr = true })
map("i", "<S-Tab>", function() return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>" end, { expr = true })
map("i", "<C-e>", function() return vim.fn.pumvisible() == 1 and "<C-y>" or "<C-g>u<CR>" end, { expr = true })

-- Terminal
map("t", "<Esc><Esc>", "<C-\\><C-n>")

vim.api.nvim_create_user_command("MakeTags", "!ctags -R --extra=+f --python-kinds=-iv .", {})
vim.api.nvim_create_user_command("Beautify", function()
  local ft = vim.bo.filetype
  vim.cmd(((ft == "javascript" or ft == "json") and "%!js-beautify") or "%!clang-format")
end, {})

vim.filetype.add({ extension = { webidl = "idl", ipdl = "idl", jsm = "javascript" } })

local au = vim.api.nvim_create_autocmd
au("FileType", {
  pattern = "python",
  callback = function() vim.opt_local.expandtab = true; vim.opt_local.tabstop = 4; vim.opt_local.shiftwidth = 4; vim.opt_local.softtabstop = 4 end,
})
au("FileType", {
  pattern = { "htmldjango", "html", "yaml", "javascript", "typescript", "xml", "ql" },
  callback = function() vim.opt_local.expandtab = true; vim.opt_local.tabstop = 2; vim.opt_local.shiftwidth = 2; vim.opt_local.softtabstop = 2 end,
})
au("BufWritePre", {
  callback = function()
    if vim.bo.modifiable and vim.b.trim_trailing_ws ~= false then
      local view = vim.fn.winsaveview()
      vim.cmd([[keeppatterns %s/\s\+$//e]])
      vim.fn.winrestview(view)
    end
  end,
})
