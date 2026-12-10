-- https://github.com/mrnugget/vimconfig/blob/master/nvim/init.lua
--https://github.com/nvim-lua/kickstart.nvim/blob/master/init.lua

vim.loader.enable()

vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.have_nerd_font = true

vim.opt.guicursor = ""
vim.cmd.syntax("enable")

vim.opt.mouse = ""
vim.wo.number = true
vim.o.relativenumber = true
vim.o.autoread = true
vim.o.wildmenu = true

vim.o.background = "dark"
vim.o.showmode = true
--
vim.o.undofile = true
vim.o.tabstop = 2
vim.o.shiftwidth = 2
vim.o.softtabstop = 2
vim.o.shiftround = true
vim.o.expandtab = true
vim.o.autoindent = true

vim.o.backup = false
vim.o.writebackup = false
vim.opt.swapfile = false

vim.o.incsearch = true
vim.o.hlsearch = false
vim.o.ignorecase = true
vim.o.smartcase = true
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

vim.keymap.set("n", "-", ":Ex<CR>")

local opts = { noremap = true, silent = true }

-- Disable the spacebar key's default behavior in Normal and Visual modes
vim.keymap.set({ "n", "v" }, "<Space>", "<Nop>", { silent = true })

vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

vim.keymap.set({ "n", "v", "x" }, "<leader>y", '"+y', opts)
vim.keymap.set({ "n", "v", "x" }, "<leader>p", '"+p', opts)

vim.keymap.set("v", "<leader>g", "$%", opts)

vim.keymap.set("n", "<C-_>", "gcc", { remap = true })
vim.keymap.set("v", "<C-_>", "gc", { remap = true })

vim.keymap.set("n", "<C-/>", "gcc", { remap = true })
vim.keymap.set("v", "<C-/>", "gc", { remap = true })

-- Vertical scroll and center
vim.keymap.set("n", "<C-d>", "<C-d>zz", opts)
vim.keymap.set("n", "<C-u>", "<C-u>zz", opts)

-- Find and center
vim.keymap.set("n", "n", "nzzzv", opts)
vim.keymap.set("n", "N", "Nzzzv", opts)

-- Buffers
vim.keymap.set("n", "<leader>d", ":bdelete!<CR>", opts)

-- Stay in indent mode
vim.keymap.set("v", "<", "<gv", opts)
vim.keymap.set("v", ">", ">gv", opts)

-- Keep last yanked when pasting
vim.keymap.set("v", "p", '"_dP', opts)

---diagnostics
vim.diagnostic.config({
  severity_sort = true,
  float = { border = "rounded", source = "if_many" },
  -- float = false,
  underline = { severity = vim.diagnostic.severity.ERROR },
  virtual_text = false,
  update_in_insert = false,
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float({
        bufnr = bufnr,
        scope = "cursor",
        focus = false,
      })
    end,
  },
})

vim.keymap.set(
  "n",
  "<leader>v",
  vim.diagnostic.open_float,
  { desc = "Open floating diagnostic message", silent = true, noremap = true }
)
-- vim.keymap.set("n", "<leader>t", vim.diagnostic.setqflist, opts)
vim.keymap.set("n", "<leader>t", function()
  require("fzf-lua").diagnostics_workspace()
end, opts)

local highlight_group = vim.api.nvim_create_augroup("YankHighlight", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    vim.hl.hl_op()
  end,
  group = highlight_group,
  pattern = "*",
})

vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local name = ev.data.spec.name
    local kind = ev.data.kind
    if kind ~= "install" and kind ~= "update" then
      return
    end

    if name == "nvim-treesitter" then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
      return
    end
  end,
})

vim.pack.add({
  "https://github.com/nvim-treesitter/nvim-treesitter",
  "https://github.com/saghen/blink.lib",
  "https://github.com/saghen/blink.cmp",
  "https://github.com/stevearc/conform.nvim",
  "https://github.com/ibhagwan/fzf-lua",
  "https://github.com/vague-theme/vague.nvim",
})

require("vague").setup({
  italic = false,
  colors = {
    bg = "none",
  },
})
vim.cmd.colorscheme("vague")

local treesitter_languages = {
  "c",
  "go",
  "json",
  "lua",
  "markdown",
  "markdown_inline",
  "python",
  "rust",
  "toml",
  "odin",
  "zig",
}
require("nvim-treesitter").setup()

vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    local installed = {}
    for _, language in ipairs(require("nvim-treesitter").get_installed()) do
      installed[language] = true
    end

    local missing = {}
    for _, language in ipairs(treesitter_languages) do
      if not installed[language] then
        table.insert(missing, language)
      end
    end

    if #missing > 0 then
      require("nvim-treesitter").install(missing)
    end
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = treesitter_languages,
  callback = function()
    pcall(vim.treesitter.start)
    vim.bo.indentexpr = [[v:lua.require'nvim-treesitter'.indentexpr()]]
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("lsp-start", { clear = true }),
  callback = function()
    vim.cmd("silent! lsp enable")
  end,
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
  callback = function(event)
    local map = function(keys, func, desc, mode)
      mode = mode or "n"
      vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
    end

    map("gd", vim.lsp.buf.definition, "[G]oto [D]efinition")
    map("gr", vim.lsp.buf.references, "Show References")
    -- map("sd", vim.lsp.buf.document_symbol, "")
    map("<C-l>", vim.lsp.buf.signature_help, "Signature Help", "i")
  end,
})

vim.api.nvim_create_autocmd("LspDetach", {
  group = vim.api.nvim_create_augroup("lsp-detach", { clear = true }),
  callback = function()
    vim.lsp.buf.clear_references()
  end,
})

-- https://www.youtube.com/watch?v=s7zb73fgXqU&t=9s
-- vim.o.autocomplete = true
-- vim.o.autocompletedelay = 150
-- vim.o.completeopt = "menu,menuone,noinsert,fuzzy,popup"
-- vim.o.pumheight = 5
-- vim.o.pumborder = "rounded"
-- vim.o.pummaxwidth = 75
--
-- -- vim.opt.complete:append("o")
-- vim.opt.complete = "o,.,w,b,u" Not good enough

local cmp = require("blink-cmp")
cmp.build():pwait()

cmp.setup({
  keymap = {
    preset = "default",
  },

  appearance = {
    use_nvim_cmp_as_default = true,
    nerd_font_variant = "mono",
  },
  completion = {
    accept = {
      auto_brackets = {
        enabled = false,
      },
    },
    ghost_text = {
      enabled = false,
      show_with_selection = false,
      show_without_menu = false,
    },
    documentation = {
      auto_show = true,
      treesitter_highlighting = true,
    },

    menu = {
      auto_show = true,
      draw = {
        columns = {
          { "label", "label_description", gap = 1 },
          { "kind_icon", "kind" },
        },
        treesitter = { "lsp" },
      },
    },
  },

  cmdline = {
    enabled = true,
    completion = {
      menu = {
        auto_show = true,
      },
    },
  },
  sources = {
    default = { "lsp", "path", "buffer" },
  },
})

require("conform").setup({
  formatters_by_ft = {
    -- go = { "gofumpt" },
    javascript = { "prettier" },
    typescript = { "prettier" },
    javascriptreact = { "prettier" },
    typescriptreact = { "prettier" },
    css = { "prettier" },
    html = { "prettier" },
    json = { "prettier" },
    yaml = { "prettier" },
    lua = { "stylua" },
    python = { "black" },
    java = { "google-java-format" },
    zig = { "zigfmt" },
  },
  format_on_save = {
    lsp_fallback = true,
    async = false,
    timeout_ms = 1000,
  },
})

require("fzf-lua").setup({
  "telescope",
  files = {
    fd_opts = [[--color=never --type f --type l --exclude .git --exclude target --exclude '.zig-cache' --exclude zig-out --exclude zig-pkg]],
  },
})

vim.keymap.set("n", "<leader>f", function()
  require("fzf-lua").files()
end)

vim.keymap.set("n", "<leader>g", function()
  require("fzf-lua").grep()
end)

vim.keymap.set("n", "<leader>j", function()
  require("fzf-lua").live_grep()
end)

vim.keymap.set("n", "<leader>k", function()
  require("fzf-lua").lsp_workspace_symbols()
end)

vim.keymap.set("n", "<leader>b", function()
  require("fzf-lua").buffers()
end)

vim.keymap.set("n", "<leader>l", function()
  require("fzf-lua").grep_cWORD()
end)

--Execute Commands in neovim
local exec = {
  bufnr = nil,
  job = nil,
}

local function buffer()
  if not exec.bufnr or not vim.api.nvim_buf_is_valid(exec.bufnr) then
    exec.bufnr = vim.api.nvim_create_buf(true, true)
    vim.api.nvim_buf_set_name(exec.bufnr, "Command://output")
  end
  return exec.bufnr
end

local function stop_job()
  if exec.job and exec.job > 0 then
    local ok, pid = pcall(vim.fn.jobpid, exec.job)
    if ok and pid and pid > 0 then
      pcall(vim.uv.kill, -pid, 15)
    end
    vim.fn.jobstop(exec.job)
    exec.job = nil
  end
end

local function open_exec()
  local bufnr = assert(buffer())

  if vim.fn.bufwinid(bufnr) == -1 then
    vim.api.nvim_open_win(bufnr, false, {
      split = "below",
      height = 8,
      win = 0,
    })
  end
end

local function toggle_exec()
  local bufnr = buffer()
  local winid = vim.fn.bufwinid(bufnr)

  if winid ~= -1 then
    vim.api.nvim_win_close(winid, true)
  else
    open_exec()
  end
end

vim.api.nvim_create_user_command("Command", function()
  local raw = vim.fn.input("Command: ")
  if raw == "" then
    return
  end

  local command = vim.split(raw, " ", { trimempty = true })
  if #command == 0 then
    return
  end

  stop_job()

  local bufnr = assert(buffer())

  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, {})

  local function append_data(_, data)
    if not data or not vim.api.nvim_buf_is_valid(bufnr) then
      return false
    end
    if data[#data] == "" then
      table.remove(data)
    end
    if #data == 0 then
      return false
    end
    vim.api.nvim_buf_set_lines(bufnr, -1, -1, false, data)
    return true
  end

  exec.job = vim.fn.jobstart(command, {
    on_stdout = append_data,
    on_stderr = function(_, data)
      if append_data(_, data) then
        open_exec()
      end
    end,
  })

  if exec.job <= 0 then
    print("Failed to start command: " .. raw)
    exec.job = nil
  end
end, {})

vim.api.nvim_create_user_command("CommandStop", stop_job, {})
vim.api.nvim_create_autocmd("VimLeavePre", { callback = stop_job })

vim.keymap.set("n", "<leader>c", ":Command<CR>")
vim.keymap.set("n", "<leader>x", ":CommandStop<CR>")
vim.keymap.set("n", "<leader>z", toggle_exec)
--Generated by AI
vim.keymap.set("n", "gF", function()
  local raw = vim.fn.expand("<cfile>")
  local file, line = raw:match("^(.-):(%d+)")
  file = file or raw
  local lnum = tonumber(line) or 1

  if vim.fn.filereadable(file) == 0 then
    print("File not found: " .. file)
    return
  end

  local target_buf = vim.fn.bufadd(file)
  vim.fn.bufload(target_buf)

  -- 1. If the file is already visible in another window, jump there
  local existing_win = vim.fn.bufwinid(target_buf)
  if existing_win ~= -1 then
    vim.api.nvim_set_current_win(existing_win)
    vim.api.nvim_win_set_cursor(existing_win, { lnum, 0 })
    return
  end

  local prev_win = vim.fn.win_getid(vim.fn.winnr("#"))
  if prev_win ~= 0 and prev_win ~= vim.api.nvim_get_current_win() then
    vim.api.nvim_set_current_win(prev_win)
    vim.api.nvim_set_current_buf(target_buf)
    vim.api.nvim_win_set_cursor(prev_win, { lnum, 0 })
    return
  end

  local win = vim.api.nvim_open_win(target_buf, true, {
    split = "above",
    win = 0,
  })

  vim.api.nvim_win_set_cursor(win, { lnum, 0 })
end)
