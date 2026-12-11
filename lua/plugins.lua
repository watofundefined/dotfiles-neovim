-- See also:
-- - https://lazy.folke.io/spec/examples
-- - nvim/lua/config/lazy.lua
local tokyonight_opts = { style = "storm", styles = { comments = { italic = false }, keywords = { italic = false } } }

-- macOS only: switch between tokyonight-storm and tokyonight-day to match the system
-- appearance, also while running (on focus and every 5s). Leaves other colorschemes alone.
local function follow_macos_appearance()
  local cmd = { "defaults", "read", "-g", "AppleInterfaceStyle" }
  local function apply(result)
    if not (vim.g.colors_name or "tokyonight"):find("^tokyonight") then return end
    -- Prints "Dark" in dark mode; fails (empty stdout) in light mode.
    local name = (result.stdout or ""):match("Dark") and "tokyonight-storm" or "tokyonight-day"
    if vim.g.colors_name ~= name then vim.cmd.colorscheme(name) end
  end
  apply(vim.system(cmd, { text = true }):wait())
  local function check() vim.system(cmd, { text = true }, vim.schedule_wrap(apply)) end
  vim.api.nvim_create_autocmd("FocusGained", { callback = check })
  vim.uv.new_timer():start(5000, 5000, check)
end

require("lazy").setup({
  {
      'nvim-telescope/telescope.nvim',
      version = '*',
      dependencies = {
          'nvim-lua/plenary.nvim',
          -- optional but recommended
          { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
      },
      config = function()
        -- Cache the git root so we don't shell out on every displayed row.
        -- Refreshed whenever the working directory changes.
        local git_root
        local function refresh_git_root()
          local result = vim.fn.systemlist('git rev-parse --show-toplevel')
          git_root = (vim.v.shell_error == 0 and result[1] ~= '') and result[1] or nil
        end
        refresh_git_root()
        vim.api.nvim_create_autocmd('DirChanged', { callback = refresh_git_root })

        -- Windows LSP servers can report paths with a different drive-letter
        -- case than `cwd`/git root, which breaks Telescope's usual relative
        -- path detection and makes it fall back to full absolute paths.
        -- Do the relativization ourselves, case-insensitively.
        local function make_relative(base, full)
          if not base then return nil end
          local norm_base = base:gsub('\\', '/'):lower()
          local norm_full = full:gsub('\\', '/')
          if norm_full:lower():sub(1, #norm_base) == norm_base then
            local rel = norm_full:sub(#norm_base + 1):gsub('^/+', '')
            return rel ~= '' and rel or vim.fn.fnamemodify(full, ':t')
          end
          return nil
        end

        local function relative_path_display(_, path)
          return make_relative(vim.loop.cwd(), path)
              or make_relative(git_root, path)
              or path
        end

        require('telescope').setup({
          defaults = {
            -- Wait for a pause in typing before filtering/searching, instead of
            -- re-running the search on every keystroke.
            debounce = 250,
            -- Show paths relative to cwd (falling back to the git root)
            -- instead of Windows' absolute paths.
            path_display = relative_path_display,
            vimgrep_arguments = {
                "rg",
                "--color=never",
                "--no-heading",
                "--with-filename",
                "--line-number",
                "--column",
                "--smart-case",
                "--hidden", -- Allows searching inside hidden folders like .github
            },
          },
        })
        pcall(require('telescope').load_extension, 'fzf')
      end,
  },

  {
    "MagicDuck/grug-far.nvim",
    config = function()
      require("grug-far").setup({})
    end,
    keys = {
      {
        "<leader>sr",
        function()
          require("grug-far").open({
            prefills = { paths = vim.fn.getcwd() },
          })
        end,
        desc = "Search and replace",
      },
    },
  },

  {
    "kdheepak/lazygit.nvim",
    cmd = {
      "LazyGit",
      "LazyGitConfig",
      "LazyGitCurrentFile",
      "LazyGitFilter",
      "LazyGitFilterCurrentFile",
    },
    dependencies = { "nvim-lua/plenary.nvim" },
  },

  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = function()
      -- Buffer-local in Diffview, so they override the global gitsigns hunk maps.
      local a = require("diffview.actions")
      local entries = {
        { "n", "<leader>gJ", a.select_next_entry, { desc = "Next history entry" } },
        { "n", "<leader>gK", a.select_prev_entry, { desc = "Previous history entry" } },
      }
      local view = vim.list_extend({
        { "n", "<leader>gj", "]c", { desc = "Next change in diff" } },
        { "n", "<leader>gk", "[c", { desc = "Previous change in diff" } },
      }, entries)
      return { keymaps = { view = view, file_history_panel = entries } }
    end,
  },

  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {},
    keys = {
      { "<leader>ga", "<cmd>Gitsigns blame<cr>", desc = "Git blame current file" },
      { "<leader>gj", "<cmd>Gitsigns nav_hunk next<cr>", desc = "Next Git hunk" },
      { "<leader>gk", "<cmd>Gitsigns nav_hunk prev<cr>", desc = "Previous Git hunk" },
    },
  },

  {
    "pwntester/octo.nvim",
    cmd = "Octo",
    opts = {
      picker = "telescope",
      enable_builtin = true,
    },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope.nvim",
      "nvim-tree/nvim-web-devicons",
    },
  },

  {
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      require('nvim-treesitter').install { 'markdown', 'markdown_inline', 'bash', 'javascript', 'typescript', 'tsx', 'http', 'json', 'html', 'xml' }

      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "markdown", "sh", "bash", "javascript", "typescript", "typescriptreact", "http", "json", "html", "xml" },
        callback = function()
          vim.treesitter.start()
        end,
      })

      -- Treesitter folds for Markdown (headings, lists, code blocks) so zc/zo/za work
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "markdown",
        callback = function()
          vim.wo[0][0].foldmethod = "expr"
          vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
          vim.wo[0][0].foldlevel = 99 -- start with everything open
          vim.wo[0][0].conceallevel = 2 -- hide **, backticks, link URLs
          vim.wo[0][0].wrap = true
          vim.wo[0][0].linebreak = true -- wrap at word boundaries
          vim.wo[0][0].breakindent = true -- align continuation lines with list text
        end,
      })
    end,
  },

  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    cmd = "Neotree",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      "MunifTanjim/nui.nvim",
    },
    keys = {
      { "<leader>ff", "<cmd>Neotree focus reveal left<cr>", desc = "Focus current file in sidebar" },
      { "<leader>ts", "<cmd>Neotree toggle left<cr>", desc = "Toggle file sidebar" },
    },
    opts = {
      close_if_last_window = true,
      popup_border_style = "rounded",
      window = {
        width = 30,
        mappings = {
          -- Esc leaves the sidebar: back to the previous window if it is a
          -- regular one, otherwise the first regular window.
          ["<esc>"] = function(state)
            pcall(require("neo-tree.sources.common.commands").cancel, state)
            local function is_regular(win)
              local buf = vim.api.nvim_win_get_buf(win)
              return vim.api.nvim_win_get_config(win).relative == ""
                  and vim.bo[buf].filetype ~= "neo-tree"
            end
            local prev = vim.fn.win_getid(vim.fn.winnr("#"))
            if prev ~= 0 and is_regular(prev) then
              vim.api.nvim_set_current_win(prev)
              return
            end
            for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
              if is_regular(win) then
                vim.api.nvim_set_current_win(win)
                return
              end
            end
          end,
        },
      },
      filesystem = {
        follow_current_file = { enabled = true },
        hijack_netrw_behavior = "open_default",
        use_libuv_file_watcher = true,
        filtered_items = { hide_dotfiles = false, hide_gitignored = true },
      },
    },
  },

  {
    "kylechui/nvim-surround",
    version = "^4.0.0", -- Use for stability; omit to use `main` branch for the latest features
    event = "VeryLazy",
    -- Optional: See `:h nvim-surround.configuration` and `:h nvim-surround.setup` for details
    -- config = function()
    --     require("nvim-surround").setup({
    --         -- Put your configuration here
    --     })
    -- end
  },
  { "tomasky/bookmarks.nvim", opts = {} },

  -- Extra colorschemes (from ThePrimeagen/neovimrc); try with :colorscheme tokyonight-storm / rose-pine
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("tokyonight").setup(tokyonight_opts)
      if vim.fn.has("mac") == 1 then
        follow_macos_appearance()
      else
        vim.cmd.colorscheme("tokyonight-storm")
      end
    end,
  },
  { "rose-pine/neovim", name = "rose-pine", lazy = true },

  -- Centered 80-column writing mode (adapted from ThePrimeagen/neovimrc zenmode.lua)
  {
    "folke/zen-mode.nvim",
    keys = { { "<leader>tz", "<cmd>ZenMode<cr>", desc = "Toggle zen mode" } },
    opts = function()
      -- Transparent background while in zen mode (tokyonight only); restores the previous state on exit.
      local was_transparent
      local function transparent(on)
        if not (vim.g.colors_name or ""):find("^tokyonight") then return end
        require("tokyonight").setup(vim.tbl_extend("force", tokyonight_opts, { transparent = on }))
        vim.cmd.colorscheme(vim.g.colors_name)
      end
      return {
        window = { width = 80, options = { number = false, relativenumber = false, colorcolumn = "0" } },
        on_open = function()
          was_transparent = vim.api.nvim_get_hl(0, { name = "Normal" }).bg == nil
          transparent(true)
        end,
        on_close = function() transparent(was_transparent) end,
      }
    end,
  },

  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = "markdown",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    opts = {
      -- no heading icons, so the raw #, ##, ### markers stay visible (background highlights remain)
      heading = { icons = {} },
    },
  },

  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function() require("harpoon"):setup() end,
  },
 
})
