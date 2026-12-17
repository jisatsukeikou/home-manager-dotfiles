{ pkgs, ... }:

{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    withRuby = false;
    withPython3 = true;

    plugins = with pkgs.vimPlugins; [
      catppuccin-nvim
      lualine-nvim
      rainbow-delimiters-nvim
      vim-nix
      nvim-lspconfig
      nerdcommenter
    ];

    extraPackages = [ pkgs.nixd ];

    initLua = ''
      vim.g.mapleader = ","
      vim.opt.number = true
      vim.opt.expandtab = true
      vim.opt.tabstop = 2
      vim.opt.shiftwidth = 2
      vim.opt.softtabstop = 2
      vim.opt.smartindent = true
      vim.opt.termguicolors = true
      vim.opt.showtabline = 2

      require("catppuccin").setup({
        flavour = "frappe",
        transparent_background = true,
        integrations = {
          lualine = true,
          rainbow_delimiters = true,
        }
      })

      vim.cmd.colorscheme("catppuccin-nvim")

      require("lualine").setup({
        options = {
          icons_enabled = true,
        },

        sections = {
          lualine_a = { "mode" },
          lualine_b = { "branch", "diff", "diagnostics" },
          lualine_c = { "filename" },
          lualine_x = { "encoding", "fileformat", "filetype" },
          lualine_y = { "progress" },
          lualine_z = { "location" },
        },
      })

      vim.keymap.set("n", "J", "mzJ`z")
      vim.keymap.set("n", "<leader>tn", "<cmd>tabnew<CR>")
      vim.keymap.set("n", "<leader>tc", "<cmd>tabclose<CR>")
      vim.keymap.set("n", "<leader>th", "<cmd>tabprevious<CR>")
      vim.keymap.set("n", "<leader>tl", "<cmd>tabnext<CR>")

      vim.g.NERDSpaceDelims = 1
      vim.g.NERDCreateDefaultMappings = 1

      vim.lsp.config("nil_ls", {
        on_attach = function(_, b)
          local o = { buffer = b, silent = true }
          vim.keymap.set("n", "gd", vim.lsp.buf.definition, o)
          vim.keymap.set("n", "gr", vim.lsp.buf.references, o)
          vim.keymap.set("n", "K", vim.lsp.buf.hover, o)
          vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, o)
          vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, o)
          vim.keymap.set("n", "<leader>f", vim.lsp.buf.format, o)
        end,
      })

      vim.lsp.enable("nil_ls")

      vim.api.nvim_create_autocmd("FileType", {
        pattern = "nix",
        callback = function()
          vim.bo.tabstop = 2
          vim.bo.shiftwidth = 2
          vim.bo.expandtab = true
        end,
      })
    '';
  };
}
