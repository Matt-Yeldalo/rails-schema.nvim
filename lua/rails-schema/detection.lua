local M = {}

local function normalize(path)
  return vim.fs.normalize(path)
end

function M.find_root(path)
  path = path or vim.api.nvim_buf_get_name(0)
  if path == "" then
    path = vim.fn.getcwd()
  end

  local start = vim.fn.isdirectory(path) == 1 and path or vim.fs.dirname(path)
  local found = vim.fs.find({ "config/application.rb" }, {
    path = start,
    upward = true,
    type = "file",
  })

  return found[1] and vim.fs.dirname(vim.fs.dirname(found[1])) or nil
end

function M.model_name(path, root)
  path = normalize(path or vim.api.nvim_buf_get_name(0))
  root = normalize(root)

  -- vim.fs.relpath only exists in Neovim 0.11+
  local prefix = root:gsub("/+$", "") .. "/"
  local relative = path:sub(1, #prefix) == prefix and path:sub(#prefix + 1) or nil
  if not relative or not relative:match("^app/models/.+%.rb$") then
    return nil, "Current file is not under app/models"
  end

  return relative:gsub("^app/models/", ""):gsub("%.rb$", "")
end

local irregular = { person = "people", child = "children", man = "men", woman = "women" }

local function pluralize(word)
  local head, last = word:match("^(.*_)([^_]+)$")
  head, last = head or "", last or word
  if irregular[last] then return head .. irregular[last] end
  if last:match("[^aeiou]y$") then return head .. last:sub(1, -2) .. "ies" end
  if last:match("s$") or last:match("x$") or last:match("z$") or last:match("ch$") or last:match("sh$") then
    return head .. last .. "es"
  end
  return head .. last .. "s"
end

-- Statically guesses the table name without booting Rails. Returns candidates in
-- priority order; the caller decides which one exists in the schema.
function M.table_candidates(root, model_path)
  local candidates = {}
  local function add(name)
    if name and not vim.tbl_contains(candidates, name) then table.insert(candidates, name) end
  end

  local file = io.open(root .. "/app/models/" .. model_path .. ".rb", "r")
  if file then
    local content = file:read("*a")
    file:close()
    add(content:match([=[self%.table_name%s*=%s*["']([^"']+)["']]=]))
  end

  local segments = vim.split(model_path, "/", { plain = true })
  add(pluralize(segments[#segments]))
  add(pluralize((model_path:gsub("/", "_"))))
  add(segments[#segments])
  return candidates
end

return M
