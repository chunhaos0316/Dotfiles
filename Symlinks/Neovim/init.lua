-- 1. Map leader keys
-- The leader key is used for custom shortcuts; space is a popular choice.
vim.g.mapleader = " "
vim.g.maplocalleader = " "



-- 2. Setup lazy.nvim path
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"



-- 3. Bootstrap lazy.nvim
-- Automatically clone lazy.nvim if it's not already installed.
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)



-- 4. Initialize lazy.nvim and load plugins
require("lazy").setup({
  -- vim-sensible
  "tpope/vim-sensible",
  
  -- lualine
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require('lualine').setup({
        sections = {
          lualine_c = {
            { 'aerial' }
          }
        }
      })
    end,
  },
  
  -- bufferline
  {
    "akinsho/bufferline.nvim",
    version = "*",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
        { "<leader>bn", "<cmd>BufferLineCycleNext<CR>", desc = "Buffer next" },
        { "<leader>bp", "<cmd>BufferLineCyclePrev<CR>", desc = "Buffer previous" },
        { "<leader>bc", function() Snacks.bufdelete() end, desc = "Close current Buffer" },
        { "<leader>br", "<cmd>BufferLineCloseRight<CR>", desc = "Close all buffers on the right" },
    },
    config = function()
      require("bufferline").setup({})

      for i = 1, 9 do
        vim.keymap.set("n", "<leader>" .. i, function()
          require("bufferline").go_to(i, true)
        end, {
          desc = "Go to Buffer " .. i,
          silent = true,
        })
      end
    end,
  },

  -- nvim-web-devicons
  "nvim-tree/nvim-web-devicons",

  -- nvim-treesitter
  "nvim-treesitter/nvim-treesitter",

  -- nvim-lspconfig
  {
    "neovim/nvim-lspconfig",
    config = function()
      vim.lsp.config("clangd", {
        cmd = {
          "clangd",
          "--background-index",
          "--clang-tidy",
          "--header-insertion=never",
        },
      })
      vim.lsp.enable("clangd")

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = ev.buf, desc = "Go to definition" })
          vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { buffer = ev.buf, desc = "Go to declaration" })
        end,
      })
    end,
  },

  -- snacks.nvim
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      bufdelete = { enabled = true },
      explorer = { enabled = true },
      indent = {
        enabled = true,
        indent = {
          char = "¦", -- ("|" or "¦")
        },
      },
      picker = {
        win = {
          input = {
            keys = {
              ["<C-k>"] = { "list_up", mode = { "i", "n" } },
              ["<C-j>"] = { "list_down", mode = { "i", "n" } },
              ["<C-q>"] = { "qflist", mode = { "i", "n" } },
              ["<Esc>"] = { "close", mode = { "i", "n" } },
            },
          },
        },
        sources = {
          files = {
            hidden = true,
            exclude = { "node_modules", ".git", "*.o", "*.a", "*.out" },
          },
          grep = {
            hidden = true,
            exclude = { "node_modules", ".git", "*.o", "*.a", "*.out" },
          },
          explorer = {
            hidden = true,
            layout = {
              layout = {
                position = "right",
                width = 30,
              },
            },
          },
        },
      },
    },
    keys = {
      { "<leader>ff", function() Snacks.picker.files() end,   desc = "Find files" },
      { "<leader>fg", function() Snacks.picker.grep() end,    desc = "Live grep" },
      { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Find buffers" },
      { "<leader>fh", function() Snacks.picker.help() end,    desc = "Help tags" },
      { "<leader>fr", function() Snacks.picker.resume() end,  desc = "Resume last picker" },
      { "<leader>fp", function() Snacks.picker.pickers() end, desc = "Display pickers" },
      { "<F8>",       function() Snacks.explorer() end,       desc = "Explorer toggle" },
    },
  },

  -- cscope_maps.nvim
  {
    "dhananjaylatkar/cscope_maps.nvim",
    event = "BufReadPost",
    dependencies = {
      "folke/snacks.nvim",
    },

    config = function()
      require("cscope_maps").setup({
        disable_maps = false,
        skip_input_conversion = true,
        prefix = "<leader>c",

        cscope = {
          db_file = "./GTAGS",
          exec = "gtags-cscope",
          picker = "snacks",
        }
      })
    end,
  },

  -- nvim-autopairs
  {
    'windwp/nvim-autopairs',
    event = "InsertEnter",
    config = function()
      require("nvim-autopairs").setup({
        check_ts = true,
      })
    end,
  },

  -- aerial.nvim
  {
    'stevearc/aerial.nvim',
    opts = {
      layout = {
        max_width = { 40, 0.2 },
        min_width = 20,
        default_direction = "prefer_left",
      },

      show_guides = true,

      filter_kind = {
        "Class",
        "Function",
        "Variable",
        "Constant",
        "Macro",
        "Struct",
        "Enum",
        "Method",
        "Field",
      },

      backends = {
        ["_"] = { "treesitter", "lsp" },
      },
    },

    keys = {
      { "<F7>", "<cmd>AerialToggle!<CR>", desc = "Trigger for Aerial" },

      { "{", "<cmd>AerialPrev<CR>", desc = "Jump to the previous symbol" },
      { "}", "<cmd>AerialNext<CR>", desc = "Jump to the next symbol" },
    },

    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons"
    },
  },

  -- gitsigns
  {
    "lewis6991/gitsigns.nvim",

    config = function()
      local gitsigns = require("gitsigns")

      gitsigns.setup({
        signs = {
          add = { text = "+" },
          change = { text = "|" },
          delete = { text = "_" },
          topdelete = { text = "‾" },
          changedelete = { text = "~" },
          untracked = { text = "┆" },
        },

        current_line_blame = true,

        on_attach = function(bufnr)
          local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
          end

          -- Navigation
          map("n", "]c", function()
            if vim.wo.diff then
              vim.cmd.normal({ "]c", bang = true })
            else
              gitsigns.nav_hunk("next")
            end
          end, "Next hunk")

          map("n", "[c", function()
            if vim.wo.diff then
              vim.cmd.normal({ "[c", bang = true })
            else
              gitsigns.nav_hunk("prev")
            end
          end, "Prev hunk")

          map('n', '<F6>', gitsigns.blame)
          map('n', '<leader>hd', gitsigns.diffthis)
          map('n', '<leader>hp', gitsigns.preview_hunk)
          map('n', '<leader>tb', gitsigns.toggle_current_line_blame)
        end,
      })
    end,
  },

  -- Tokyonight Colorscheme
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      style = "night", -- storm, night, moon, day
      transparent = true,
      styles = {
        sidebars = "transparent",
        floats = "transparent",
      },
      on_colors = function(colors)
        colors.bg = "#000000"
        colors.bg_dark = "#000000"
        colors.bg_float = "#000000"
        colors.border = "#FFFFFF"
        colors.fg = "#DCDCDC"
      end,

      on_highlights = function(hl, c)
        hl.Normal = { fg = "#C0C0C0", bg = "#000000" }
        hl.Comment = { fg = "#87CEFA", italic = false }

        hl.Constant = { fg = "#7B68EE" }
        hl.String = { fg = "#3CB371" }

        hl.Statement = { fg = "#F0E68C" }
        hl.Conditional = { fg = "#F0E68C" }
        hl.Repeat = { fg = "#F0E68C" }
        hl.Operator = { fg = "#DCDCDC" }

        hl.Type = { fg = "#00BFFF" }      -- (int, char)
        hl.PreProc = { fg = "#FFD700" }   -- (#include)

        hl.Special = { fg = "#DDA0DD" }   -- (\n)

        hl.Identifier = { fg = "#00D7FF" }
        hl.Function = { fg = "#00D7FF" }

        hl["@property"] = { fg = "#DCDCDC" }
        hl["@parameter"] = { fg = "#DCDCDC" }

        hl.LineNr = { fg = "#48D1CC", bg = "#000000" }

        hl.Visual = { bg = "#555555" }
      end,
    },
    config = function(_, opts)
      require("tokyonight").setup(opts)
      vim.cmd([[colorscheme tokyonight]])
    end,
  },
})

-- Keymap
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR><Esc>', { desc = "Disable highlight" })
vim.keymap.set('n', '<F5>', '<cmd>GtagsUpdate<CR>', { desc = "Update GTAGS database" })



-- 5. Basic Neovim settings
vim.opt.number = true             -- Show line numbers
vim.opt.relativenumber = false    -- Show relative line numbers for easier jumping
vim.opt.shiftwidth = 4            -- Size of an indent
vim.opt.expandtab = true          -- Use spaces instead of tabs
vim.opt.smartindent = true        -- Insert indents automatically
vim.opt.cursorline = true         -- Highlight the current line
vim.opt.termguicolors = true      -- Enable 24-bit RGB color in the TUI
vim.opt.ignorecase = true         -- Case insensitive when searching
vim.opt.smartcase = true          -- Case sensitive when there is upper case in the target strings



-- 6. AutoCMD
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "c", "cpp" },
  callback = function(ev)
    pcall(vim.treesitter.start, ev.buf)
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "make",
  callback = function()
    vim.opt_local.expandtab = false
    vim.opt_local.tabstop = 8
    vim.opt_local.shiftwidth = 8
    vim.opt_local.softtabstop = 0
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "c", "cpp" },
  once = true,
  callback = function()
    local main_win = vim.api.nvim_get_current_win()
    vim.schedule(function()
      if not vim.api.nvim_win_is_valid(main_win) then
        return
      end
      vim.api.nvim_set_current_win(main_win)
      require("lazy").load({ plugins = { "aerial.nvim" } })
      Snacks.explorer.open({ focus = false })
      vim.cmd("AerialOpen!")
      if vim.api.nvim_win_is_valid(main_win) then
        vim.api.nvim_set_current_win(main_win)
      end
    end)
  end,
})

vim.api.nvim_create_autocmd("QuitPre", {
  callback = function()
    local cur_win = vim.api.nvim_get_current_win()
    local cur_ft = vim.api.nvim_get_option_value("filetype", { buf = vim.api.nvim_win_get_buf(cur_win) })
    if cur_ft == "aerial" or cur_ft == "snacks_picker_list" or cur_ft == "snacks_picker_input" or cur_ft == "snacks_layout_box" then
      return
    end

    -- Get all current windows on the screen
    local invalid_win = {}
    local wins = vim.api.nvim_list_wins()
    local c_file_count = 0

    for _, win in ipairs(wins) do
      local buf = vim.api.nvim_win_get_buf(win)
      local ft = vim.api.nvim_get_option_value("filetype", { buf = buf })

      -- Check if the window is Snacks explorer or Aerial
      if ft == "snacks_picker_list" or ft == "snacks_picker_input" or ft == "snacks_layout_box" or ft == "aerial" then
        table.insert(invalid_win, win)
      -- Check if it's a regular file (excluding special buffers and empty buffers)
      elseif ft ~= "" and vim.api.nvim_get_option_value("buftype", { buf = buf }) == "" then
        c_file_count = c_file_count + 1
      end
    end

    -- If only 1 regular file is left (the one you are currently closing)
    -- and there are remaining Snacks explorer or Aerial windows, close them as well
    if c_file_count <= 1 then
      if Snacks and Snacks.picker then
        for _, picker in ipairs(Snacks.picker.get({ source = "explorer" })) do
          pcall(function()
            if picker.layout and not picker.layout.closed then
              picker.layout:close()
            end
            picker:close()
          end)
        end
      end

      for _, win in ipairs(invalid_win) do
        if vim.api.nvim_win_is_valid(win) then
          -- Safely close the remaining plugin windows
          pcall(vim.api.nvim_win_close, win, true)
        end
      end
    end
  end,
})

-- Incrementally update GNU Global (GTAGS) database in the background
local gtags_updating = false

local function run_gtags_update(args, start_dir, notify)
  if vim.fn.executable("global") ~= 1 then
    if notify then
      vim.notify("global executable not found", vim.log.levels.WARN)
    end
    return
  end

  local gtags = vim.fs.find("GTAGS", { upward = true, path = start_dir, type = "file" })[1]
  if not gtags then
    if notify then
      vim.notify("No GTAGS file found", vim.log.levels.WARN)
    end
    return
  end

  if gtags_updating then
    if notify then
      vim.notify("GTAGS update already in progress", vim.log.levels.INFO)
    end
    return
  end

  local root = vim.fs.dirname(gtags)
  local cmd = vim.list_extend({ "global", "-u" }, args)
  gtags_updating = true

  vim.system(cmd, { cwd = root, text = true }, function(obj)
    gtags_updating = false
    if not notify and obj.code == 0 then
      return
    end
    vim.schedule(function()
      if obj.code == 0 then
        vim.notify("GTAGS updated", vim.log.levels.INFO)
      else
        local err = vim.trim(obj.stderr or "")
        local msg = err ~= "" and err or ("exit code " .. obj.code)
        vim.notify("GTAGS update failed: " .. msg, vim.log.levels.WARN)
      end
    end)
  end)
end

vim.api.nvim_create_autocmd("BufWritePost", {
  pattern = { "*.c", "*.h", "*.cpp", "*.hpp", "*.cc", "*.hh", "*.cxx", "*.hxx", "*.S", "*.s" },
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= "" or ev.file == "" then
      return
    end
    run_gtags_update({ "--single-update", ev.file }, vim.fs.dirname(ev.file), false)
  end,
})

vim.api.nvim_create_user_command("GtagsUpdate", function()
  local buf_path = vim.api.nvim_buf_get_name(0)
  local start_dir = (buf_path ~= "" and vim.fs.dirname(buf_path)) or vim.fn.getcwd()
  run_gtags_update({}, start_dir, true)
end, { desc = "Incrementally update GTAGS database" })
