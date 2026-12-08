return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        harper_ls = {
          -- Avoid Mason errors or startup delays before `sudo pacman -S harper` is installed.
          enabled = vim.fn.executable("harper-ls") == 1,
          mason = false,
          filetypes = {
            "asciidoc",
            "c",
            "cpp",
            "cs",
            "gitcommit",
            "go",
            "html",
            "java",
            "javascript",
            "lua",
            "markdown",
            "nix",
            "python",
            "ruby",
            "rust",
            "swift",
            "tex",
            "text",
            "toml",
            "typescript",
            "typescriptreact",
            "haskell",
            "cmake",
            "typst",
            "php",
            "dart",
            "clojure",
            "sh",
          },
          settings = {
            ["harper-ls"] = {
              dialect = "American",
              linters = {
                -- Do not warn on lowercase fragments, bullet points, or ASCII double hyphens (--flags).
                SentenceCapitalization = false,
                Dashes = false,
              },
            },
          },
        },
      },
    },
  },
}
