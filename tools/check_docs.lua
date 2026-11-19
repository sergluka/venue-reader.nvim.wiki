local wiki = vim.fs.normalize(vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h"))
local select_checkout = dofile(wiki .. "/tools/checkout_paths.lua")(wiki)
wiki = select_checkout("venue-reader.nvim.wiki", "Home.md", vim.env.VENUE_READER_DOC_PLUGIN_WIKI)
local plugin =
  select_checkout("venue-reader.nvim", "lua/venue-reader/init.lua", vim.env.VENUE_READER_DOC_PLUGIN)
local server = select_checkout("venue-reader", "Cargo.toml", vim.env.VENUE_READER_DOC_SERVER)
local server_wiki = select_checkout("venue-reader.wiki", "Home.md", vim.env.VENUE_READER_DOC_WIKI)
local errors, links_checked, examples = {}, 0, 0

local function check(condition, message)
  if not condition then
    errors[#errors + 1] = message
  end
end

local function read(path)
  check(vim.fn.filereadable(path) == 1, "Missing file: " .. path)
  return vim.fn.filereadable(path) == 1 and vim.fn.readfile(path) or {}
end

local function prose(path)
  local lines, fenced = {}, false
  for _, line in ipairs(read(path)) do
    if line:match("^%s*```") then
      fenced = not fenced
    elseif not fenced then
      lines[#lines + 1] = line
    end
  end
  check(not fenced, "Unclosed Markdown fence: " .. path)
  return lines
end

local function anchors(path)
  local result, counts = {}, {}
  for _, line in ipairs(prose(path)) do
    local title = line:match("^#+%s+(.+)")
    if title then
      local slug = title:lower():gsub("[^%w_ %-]", ""):gsub(" ", "-")
      local count = counts[slug] or 0
      result[count == 0 and slug or slug .. "-" .. count] = true
      counts[slug] = count + 1
    end
  end
  return result
end

local function target(path, url)
  local raw, fragment = url:match("^([^#]+)#(.*)$")
  raw = (raw or url):gsub("%?.*$", "")
  local repository, page = raw:match("^https://github.com/sergluka/([^/]+)/wiki/(.+)$")
  if page then
    local root = repository == "venue-reader.nvim" and wiki
      or repository == "venue-reader" and server_wiki
    return root and root .. "/" .. page .. ".md", fragment
  end
  local filename
  repository, filename = raw:match("^https://github.com/sergluka/([^/]+)/blob/master/(.+)$")
  if filename then
    local root = repository == "venue-reader.nvim" and plugin
      or repository == "venue-reader" and server
    return root and root .. "/" .. filename, fragment
  end
  if raw:match("^%a[%w+.-]*:") then
    return
  end
  if url:sub(1, 1) == "#" then
    return path, url:sub(2)
  end
  return vim.fs.normalize(vim.fs.dirname(path) .. "/" .. raw), fragment
end

local function check_link(path, url)
  local destination, fragment = target(path, url)
  if destination then
    links_checked = links_checked + 1
    check(vim.fn.filereadable(destination) == 1, path .. ": missing target " .. url)
    if fragment and destination:match("%.md$") and vim.fn.filereadable(destination) == 1 then
      check(anchors(destination)[fragment], path .. ": missing anchor " .. url)
    end
  end
  return destination
end

local function markdown_links(path)
  local targets = {}
  for _, line in ipairs(prose(path)) do
    for url in line:gmatch("%[[^%]]+%]%(([^%s%)]+)%)") do
      local destination = check_link(path, url)
      if destination then
        targets[destination] = true
      end
    end
  end
  return targets
end

local function lua_examples(path)
  local block, start
  for index, line in ipairs(read(path)) do
    if line == "```lua" or line:match(">lua$") then
      block, start = {}, index
    elseif block and (line == "```" or line == "<") then
      local source = table.concat(block, "\n")
      local compiled = loadstring(source) or loadstring("return " .. source)
      check(compiled ~= nil, path .. ":" .. start .. ": invalid Lua example")
      examples = examples + 1
      block = nil
    elseif block then
      block[#block + 1] = line
    end
  end
  check(block == nil, "Unclosed Lua example: " .. path)
end

for _, path in ipairs({
  plugin .. "/lua/venue-reader/init.lua",
  server .. "/Cargo.toml",
  server_wiki .. "/Home.md",
}) do
  check(vim.fn.filereadable(path) == 1, "Required checkout is missing: " .. path)
end
for _, path in ipairs(vim.fn.glob(wiki .. "/**/*.md", false, true)) do
  check(vim.fs.dirname(path) == wiki, "Wiki pages must be at the repository root: " .. path)
end
local pages = vim.fn.glob(wiki .. "/*.md", false, true)
pages = vim.tbl_filter(function(path)
  return vim.fs.basename(path) ~= "AGENTS.md"
end, pages)
check(#pages > 2, "Wiki topic pages are missing")
local home, sidebar = wiki .. "/Home.md", wiki .. "/_Sidebar.md"
local home_targets, sidebar_targets = markdown_links(home), markdown_links(sidebar)
for _, path in ipairs(pages) do
  markdown_links(path)
  lua_examples(path)
  if path ~= home and path ~= sidebar then
    check(home_targets[path], "Home.md does not link to " .. vim.fs.basename(path))
    check(sidebar_targets[path], "_Sidebar.md does not link to " .. vim.fs.basename(path))
  end
end
local readme = plugin .. "/README.md"
markdown_links(readme)
lua_examples(readme)

local temporary = vim.fn.tempname()
vim.fn.mkdir(temporary .. "/doc", "p")
local help = vim.fn.glob(plugin .. "/doc/*.txt", false, true)
check(#help > 1, "Split native help is missing")
for _, path in ipairs(help) do
  vim.fn.writefile(read(path), temporary .. "/doc/" .. vim.fs.basename(path))
  lua_examples(path)
end
local generated, reason = pcall(vim.cmd, "helptags " .. vim.fn.fnameescape(temporary .. "/doc"))
check(generated, tostring(reason))
local tags = {}
for _, path in ipairs({ temporary .. "/doc/tags", vim.env.VIMRUNTIME .. "/doc/tags" }) do
  for _, line in ipairs(read(path)) do
    tags[line:match("^[^\t]+") or ""] = true
  end
end
vim.opt.runtimepath:append(temporary)
for _, path in ipairs(help) do
  local code = false
  for _, line in ipairs(read(path)) do
    if line:match(">%w*$") then
      code = true
    elseif line == "<" then
      code = false
    elseif not code then
      for url in line:gmatch("https://github.com/[^%s]+") do
        check_link(path, url)
      end
      for reference in line:gmatch("|([^|%s]+)|") do
        check(tags[reference], path .. ": unresolved help reference " .. reference)
      end
    end
  end
  local tag = vim.fs.basename(path)
  local opened, message = pcall(vim.cmd, "help " .. tag)
  check(opened, "Cannot open " .. tag .. ": " .. tostring(message))
  check(
    vim.api.nvim_buf_get_name(0) == temporary .. "/doc/" .. tag,
    "Help opened wrong file: " .. tag
  )
end
vim.fn.delete(temporary, "rf")
if #errors > 0 then
  error(table.concat(errors, "\n"))
end
print(
  ("Checked %d wiki pages, README, %d links, %d Lua examples and %d help files."):format(
    #pages,
    links_checked,
    examples,
    #help
  )
)
