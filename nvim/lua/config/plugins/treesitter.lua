return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            require("nvim-treesitter").install({
                "bash",
                "c",
                "go",
                "json",
                "lua",
                "markdown",
                "markdown_inline",
                "query",
                "toml",
                "vim",
                "vimdoc",
                "yaml",
            })

            -- Use the bash parser for zsh files.
            vim.treesitter.language.register("bash", "zsh")

            vim.api.nvim_create_autocmd("FileType", {
                callback = function()
                    pcall(vim.treesitter.start)
                end,
            })
        end,
    },
}
