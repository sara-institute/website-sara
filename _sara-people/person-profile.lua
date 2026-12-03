-- Builds the header of every profile page (people/*.qmd) from its front matter:
-- photo, name, role, social buttons and, for speakers, the talk box.
-- The rest of the page (the biography you write in the .qmd) follows below it.

local function s(v)
  if v == nil then return nil end
  local str = pandoc.utils.stringify(v)
  if str == "" then return nil end
  return str
end

local function esc(str)
  return (str:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local function initials(name)
  name = name:gsub("^Dr%.?%s+", ""):gsub("^Prof%.?%s+", ""):gsub("^Mr%.?%s+", ""):gsub("^Ms%.?%s+", ""):gsub("^Mrs%.?%s+", "")
  local out = ""
  for w in name:gmatch("%S+") do
    if #out < 2 then out = out .. w:sub(1, 1):upper() end
  end
  return out
end

-- key in front matter, label, bootstrap-icons name
local SOCIAL = {
  { "linkedin",  "LinkedIn",       "linkedin" },
  { "x",         "X (Twitter)",    "twitter-x" },
  { "instagram", "Instagram",      "instagram" },
  { "facebook",  "Facebook",       "facebook" },
  { "youtube",   "YouTube",        "youtube" },
  { "github",    "GitHub",         "github" },
  { "scholar",   "Google Scholar", "mortarboard" },
  { "orcid",     "ORCID",          "person-badge" },
  { "website",   "Website",        "globe2" },
  { "email",     "Email",          "envelope" },
}

function Pandoc(doc)
  local m = doc.meta
  local name = s(m.title) or "Profile"
  local role = s(m.role)
  local group = s(m.group)
  local status = s(m.status)
  local year = s(m.year)
  local image = s(m.image)
  local talk = s(m.talk)
  local talk_link = s(m["talk-link"])

  local tag = "Volunteer"
  if group == "trustee" then tag = "Trustee"
  elseif group == "speaker" then tag = "Speaker" .. (year and (" · " .. year) or "")
  elseif status == "past" then tag = "Volunteer · Past" end

  local h = {}
  h[#h + 1] = '<div class="person-profile">'
  h[#h + 1] = '<a class="person-back" href="../people.html">&larr; All people</a>'
  h[#h + 1] = '<div class="person-profile-head">'

  h[#h + 1] = '<div class="person-profile-photo">'
  if image then
    h[#h + 1] = '<img src="' .. esc(image) .. '" alt="' .. esc(name) .. '">'
  else
    h[#h + 1] = '<span class="person-initials" aria-hidden="true">' .. esc(initials(name)) .. '</span>'
  end
  h[#h + 1] = '</div>'

  h[#h + 1] = '<div class="person-profile-info">'
  h[#h + 1] = '<span class="person-tag person-tag-' .. (group or "none") .. '">' .. esc(tag) .. '</span>'
  h[#h + 1] = '<h1 class="person-title">' .. esc(name) .. '</h1>'
  if role then h[#h + 1] = '<p class="person-profile-role">' .. esc(role) .. '</p>' end

  if talk then
    h[#h + 1] = '<div class="person-talk"><span class="person-talk-label">Talk at SARA</span>'
    h[#h + 1] = '<span class="person-talk-title">' .. esc(talk) .. '</span>'
    if talk_link then
      h[#h + 1] = ' &middot; <a href="' .. esc(talk_link) .. '" target="_blank" rel="noopener">Watch</a>'
    end
    h[#h + 1] = '</div>'
  end

  local links = m.links
  if links then
    local items = {}
    for _, row in ipairs(SOCIAL) do
      local url = s(links[row[1]])
      if url then
        if row[1] == "email" and not url:match("^mailto:") then url = "mailto:" .. url end
        items[#items + 1] = '<li><a href="' .. esc(url) .. '" target="_blank" rel="noopener" aria-label="'
          .. row[2] .. '"><i class="bi bi-' .. row[3] .. '"></i><span>' .. row[2] .. '</span></a></li>'
      end
    end
    if #items > 0 then h[#h + 1] = '<ul class="person-social">' .. table.concat(items) .. '</ul>' end
  end

  h[#h + 1] = '</div></div></div>'

  local head = pandoc.RawBlock("html", table.concat(h, "\n"))
  local open = pandoc.RawBlock("html", '<div class="person-bio">')
  local close = pandoc.RawBlock("html", '</div>')

  local blocks = { head, open }
  for _, b in ipairs(doc.blocks) do blocks[#blocks + 1] = b end
  blocks[#blocks + 1] = close
  doc.blocks = blocks
  -- our header already shows the name, so drop Quarto's own title block (keep the browser-tab title)
  doc.meta.pagetitle = name
  doc.meta.title = nil
  return doc
end
