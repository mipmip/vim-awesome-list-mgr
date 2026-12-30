local M = {}

function M.rank(query, items, text_fn, limit)
  if not query or query:match("^%s*$") then
    local out = {}
    for i = 1, math.min(limit or 50, #items) do
      table.insert(out, items[i])
    end
    return out
  end
  local scored = {}
  local q = query:lower()
  for _, item in ipairs(items) do
    local text = text_fn(item)
    local res = vim.fn.matchfuzzypos({ text:lower() }, q)
    local pos = res[2] and res[2][1] or {}
    if #pos > 0 then
      local spread = 0
      for _, p in ipairs(pos) do
        spread = spread + tonumber(p)
      end
      table.insert(scored, { item = item, score = spread, len = #text })
    end
  end
  table.sort(scored, function(a, b)
    if a.score ~= b.score then
      return a.score < b.score
    end
    return a.len < b.len
  end)
  local out = {}
  for i = 1, math.min(limit or 50, #scored) do
    table.insert(out, scored[i].item)
  end
  return out
end

return M
