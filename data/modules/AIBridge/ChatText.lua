-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs82 -- CustomCodeDoc/change-sets/cs82-copilot-copy.md
--
-- The messages in the window of the AI copilot: they can be selected and copied, and what the player writes is green.

local ui = require 'pigui'
local colors = ui.theme.colors

local M = {}

M.player_color = ui.theme.styleColors.success_300

local who = { you = 'You: ', ai = 'AI: ', note = '- ' }

local function texts(chat)
	local out, tints = {}, {}
	for i, m in ipairs(chat) do
		out[i] = who[m.from] .. m.text
		tints[i] = m.from == 'you' and M.player_color or m.from == 'note' and colors.fontDim or colors.font
	end
	return out, tints
end

-- Returns true while text is selected
function M.draw(chat) return ui.selectableText('##aicopilot-chat', texts(chat)) end

function M.all(chat) return table.concat((texts(chat)), '\n') end

return M
