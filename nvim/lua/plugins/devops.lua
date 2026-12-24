return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        virtual_text = {
          spacing = 4,
          source = "if_many",
          prefix = "●",
        },
        signs = true,
        underline = true,
        severity_sort = true,
        update_in_insert = false,
      },
      servers = {
        yamlls = {
          settings = {
            yaml = {
              -- Keep YAML as written on save (e.g. '0644' stays single-quoted).
              format = { enable = false },
            },
          },
        },
        dockerls = {},
        docker_compose_language_service = {},
        helm_ls = {},
        groovyls = {
          filetypes = { "groovy", "Jenkinsfile" },
        },
      },
    },
  },

  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        "yaml-language-server",
        "dockerfile-language-server",
        "docker-compose-language-service",
        "helm-ls",
        "groovy-language-server",
        "hadolint",
        "yamllint",
        -- Run automatically by bash-language-server.
        "shellcheck",
      },
    },
  },

  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        dockerfile = { "hadolint" },
        yaml = { "yamllint" },
      },
    },
  },
}
