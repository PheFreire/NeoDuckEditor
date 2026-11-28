-- =-=-=-=-=-=-=-=-=-=-=-=-=-=-=-(Case Convert)-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
-- :upper :lower :pascal :snake :camel na seleção visual ou nas regiões do visual-multi, com as mesmas regras do VM
local M = {}

local sub = vim.fn.substitute

local conv = {}

function conv.upper(s) return vim.fn.toupper(s) end
function conv.lower(s) return vim.fn.tolower(s) end

function conv.camel(s)
  local w = sub(s, [[[.-]], "_", "g")
  w = sub(w, " ", "_", "g")
  if not w:find("_", 1, true) and vim.fn.match(w, [[\l]]) >= 0 then
    return sub(w, "^.", [[\l&]], "")
  end
  return sub(w, [[\C\(_\)\=\(.\)]],
    [[\=submatch(1)==""?tolower(submatch(2)) : toupper(submatch(2))]], "g")
end

function conv.pascal(s)
  return sub(conv.camel(s), "^.", [[\u&]], "")
end

function conv.snake(s)
  local w = sub(s, "::", "/", "g")
  w = sub(w, [[\(\u\+\)\(\u\l\)]], [[\1_\2]], "g")
  w = sub(w, [[\(\l\|\d\)\(\u\)]], [[\1_\2]], "g")
  w = sub(w, [[[.-]], "_", "g")
  w = sub(w, " ", "_", "g")
  return vim.fn.tolower(w)
end

-- converte só o miolo de cada trecho, preservando a indentação e espaços nas pontas
local function convert_text(kind, text)
  local lead, core, trail = text:match("^(%s*)(.-)(%s*)$")
  if core == "" then return text end
  return lead .. conv[kind](core) .. trail
end

local function convert_visual(kind)
  local mode = vim.fn.visualmode()
  if mode == "" then return end
  local regions = vim.fn.getregionpos(vim.fn.getpos("'<"), vim.fn.getpos("'>"), { type = mode })

  -- de baixo para cima, para as posições das linhas seguintes não mudarem
  for i = #regions, 1, -1 do
    local s, e = regions[i][1], regions[i][2]
    local row = s[2] - 1
    local line = vim.api.nvim_buf_get_lines(0, row, row + 1, false)[1] or ""
    local scol = s[3] - 1
    local ecol = math.min(e[3], #line)
    if ecol > scol then
      local text = line:sub(scol + 1, ecol)
      local new = convert_text(kind, text)
      if new ~= text then
        vim.api.nvim_buf_set_text(0, row, scol, row, ecol, { new })
      end
    end
  end
end

local function convert(kind)
  if vim.b.visual_multi then
    vim.fn.execute(("call b:VM_Selection.Case.convert('%s')"):format(kind))
    return
  end
  convert_visual(kind)
end

function M.setup()
  for _, kind in ipairs({ "upper", "lower", "pascal", "snake", "camel" }) do
    local cmd = kind:sub(1, 1):upper() .. kind:sub(2)

    vim.api.nvim_create_user_command(cmd, function() convert(kind) end, {
      range = true,
      desc = "Converte a seleção para " .. kind,
    })

    -- comandos de usuário exigem maiúscula, então :upper vira :Upper via abreviação
    vim.cmd(([[cnoreabbrev <expr> %s getcmdtype() ==# ':' && getcmdline() =~# '^\%%(''<,''>\)\=%s$' ? '%s' : '%s']])
      :format(kind, kind, cmd, kind))
  end
end

return M
