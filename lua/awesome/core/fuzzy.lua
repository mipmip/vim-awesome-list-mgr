local M = {}

local function score(query, items, text_fn, limit)
  if not query or query:match("^%s*$") then
    local out = {}
    for i = 1, math.min(limit or 50, #items) do
      table.insert(out, { item = items[i], positions = {} })
    end
    return out
  end
  local scored = {}
  local q = query:lower()
  local texts = {}
  for i, item in ipairs(items) do
    texts[i] = text_fn(item):lower()
  end
  local res = vim.fn.matchfuzzypos(texts, q)
  local matched = res[1] or {}
  local all_pos = res[2] or {}
  local by_text = {}
  for i, t in ipairs(texts) do
    by_text[t] = by_text[t] or {}
    table.insert(by_text[t], i)
  end
  for j, mt in ipairs(matched) do
    local pos = all_pos[j] or {}
    if #pos > 0 then
      local spread = 0
      for _, p in ipairs(pos) do
        spread = spread + tonumber(p)
      end
      for _, i in ipairs(by_text[mt] or {}) do
        table.insert(scored, { item = items[i], score = spread, len = #texts[i], positions = pos })
      end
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
    table.insert(out, scored[i])
  end
  return out
end

function M.rank(query, items, text_fn, limit)
  local out = {}
  for _, s in ipairs(score(query, items, text_fn, limit)) do
    table.insert(out, s.item)
  end
  return out
end

function M.rank_pos(query, items, text_fn, limit)
  return score(query, items, text_fn, limit)
end

return M
