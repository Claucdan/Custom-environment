local M = {
  -- Parser names, including dependencies used by the selected parsers.
  parsers = {
    "bash",
    "c",
    "cmake",
    "cpp",
    "diff",
    "dockerfile",
    "dtd",
    "ecma",
    "gitcommit",
    "gitignore",
    "go",
    "haskell",
    "html",
    "html_tags",
    "javascript",
    "json",
    "jsx",
    "lua",
    "make",
    "markdown",
    "markdown_inline",
    "nix",
    "php",
    "php_only",
    "python",
    "query",
    "sql",
    "tlaplus",
    "toml",
    "tsx",
    "typescript",
    "vim",
    "vimdoc",
    "xml",
    "yaml",
  },
}

local function can_install(lang)
  local required = require("nvim-treesitter.config").norm_languages({ lang }, { unsupported = true })
  for _, dependency in ipairs(required) do
    if not vim.list_contains(M.parsers, dependency) then
      vim.notify_once(("Tree-sitter: add %s to parsers to install %s"):format(dependency, lang), vim.log.levels.WARN)
      return false
    end
  end
  return vim.list_contains(required, lang)
end

function M.update()
  local parsers = vim.tbl_filter(can_install, M.parsers)
  if #parsers > 0 then
    require("nvim-treesitter").update(parsers)
  end
end

local function start_highlighting(buf, lang)
  local ok, err = pcall(function()
    if vim.treesitter.query.get(lang, "highlights") then
      vim.treesitter.start(buf, lang)
    end
  end)
  if not ok then
    vim.notify_once(("Tree-sitter (%s): %s"):format(lang, err), vim.log.levels.WARN)
  end
end

function M.setup()
  local treesitter = require("nvim-treesitter")
  vim.treesitter.language.register("bash", "env")

  local pending = {}
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("TreesitterHighlight", { clear = true }),
    callback = function(args)
      local lang = vim.treesitter.language.get_lang(args.match)
      if not vim.list_contains(M.parsers, lang) then
        -- Some built-in ftplugins start highlighting before this handler runs.
        vim.treesitter.stop(args.buf)
        return
      end
      local loaded, parser = pcall(vim.treesitter.language.add, lang)
      if loaded and parser then
        start_highlighting(args.buf, lang)
        return
      end
      if pending[lang] then
        pending[lang][args.buf] = true
        return
      end
      if not can_install(lang) then
        return
      end

      local buffers = { [args.buf] = true }
      pending[lang] = buffers
      treesitter.install({ lang }):await(vim.schedule_wrap(function(err, installed)
        pending[lang] = nil
        if err then
          vim.notify(("Tree-sitter (%s): %s"):format(lang, err), vim.log.levels.WARN)
        end
        if not installed then
          return
        end
        -- The installation may have created a previously missing runtime directory.
        vim.o.runtimepath = vim.o.runtimepath
        for buf in pairs(buffers) do
          if vim.api.nvim_buf_is_loaded(buf) and vim.treesitter.language.get_lang(vim.bo[buf].filetype) == lang then
            start_highlighting(buf, lang)
          end
        end
      end))
    end,
  })
end

return M
