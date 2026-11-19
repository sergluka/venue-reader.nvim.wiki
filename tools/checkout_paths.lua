local function checkouts(owner)
  local result = vim
    .system(
      { "git", "-C", owner, "rev-parse", "--path-format=absolute", "--git-common-dir" },
      { text = true }
    )
    :wait()
  assert(result.code == 0, "Cannot find primary checkout: " .. (result.stderr or ""))
  local permanent = vim.fs.dirname(vim.fs.dirname(vim.trim(result.stdout)))
  local feature
  if vim.fs.basename(permanent) == "repos" then
    local workspaces = vim.fs.dirname(permanent) .. "/workspaces/"
    for _, context in ipairs({ vim.uv.cwd(), owner }) do
      context = vim.uv.fs_realpath(context) or context
      if context:sub(1, #workspaces) == workspaces then
        local slug = context:sub(#workspaces + 1):match("^[^/]+")
        if slug then
          feature = workspaces .. slug
          break
        end
      end
    end
  else
    feature = vim.fs.dirname(owner)
  end
  return function(name, marker, override)
    local selected
    if override and override ~= "" then
      selected = vim.fs.normalize(vim.fn.fnamemodify(vim.fn.expand(override), ":p")):gsub("/$", "")
    elseif feature and vim.uv.fs_lstat(feature .. "/" .. name) then
      selected = feature .. "/" .. name
    else
      selected = permanent .. "/" .. name
    end
    assert(
      vim.fn.filereadable(selected .. "/" .. marker) == 1,
      "Invalid " .. name .. " checkout: " .. selected
    )
    selected = vim.uv.fs_realpath(selected) or selected
    print("Documentation " .. name .. ": " .. selected)
    return selected
  end
end

return checkouts
