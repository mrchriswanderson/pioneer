//====================================================================================\
// Project: Pioneer
//    Repo: pioneer
//    File: src/pigui/SelectableText.cpp
// Version: 1.0.0
// Changed: 2026-12-31 08:46:45 AM PST
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// Notes:
//   FORK: cs82 -- CustomCodeDoc/change-sets/cs82-copilot-copy.md
//   Dear ImGui can select only in an input field, and that has one color. So this draws the colored text itself, and puts
//   a read-only field with invisible text exactly over it, for the selection and the keys. Both must break the lines at
//   the same places: LINE_BREAKS and the width are those of InputTextMultiline() with ImGuiInputTextFlags_WordWrap.
//   src/test/TestSelectableText.cpp compares the two.
//------------------------------------------------------------------------------------/

#include "SelectableText.h"

#include "imgui/imgui_internal.h"

namespace {
	constexpr ImDrawTextFlags LINE_BREAKS = ImDrawTextFlags_WrapKeepBlanks;
	constexpr float NO_SCROLLBAR = 1.0f; // the field keeps this much free at the right, and ImGui does not allow 0
} // namespace

bool PiGui::Draw::SelectableText(const char *label, const std::vector<ColoredText> &parts)
{
	ImGuiWindow *window = ImGui::GetCurrentWindow();
	if (window->SkipItems || parts.empty()) return false;

	std::string all;
	std::vector<size_t> ends;
	for (const ColoredText &part : parts) {
		if (!all.empty() || !ends.empty()) all += '\n';
		all += part.text;
		ends.push_back(all.size());
	}

	ImFont *font = ImGui::GetFont();
	const float height = ImGui::GetFontSize();
	const float width = ImMax(ImGui::GetContentRegionAvail().x, 2.0f * NO_SCROLLBAR);
	const float wrap = width - NO_SCROLLBAR;
	const ImVec2 start = ImGui::GetCursorScreenPos();
	const ImRect clip = window->ClipRect;

	const char *begin = all.c_str(), *end = begin + all.size();
	int lines = 0;
	size_t part = 0;
	for (const char *s = begin; s < end; lines++) {
		while (size_t(s - begin) > ends[part]) part++;
		const char *eol = ImFontCalcWordWrapPositionEx(font, height, s, end, wrap, LINE_BREAKS);
		const float y = start.y + lines * height;
		if (eol > s && y < clip.Max.y && y + height > clip.Min.y)
			font->RenderText(window->DrawList, height, ImVec2(start.x, y), parts[part].color, clip.ToVec4(), s, eol, 0.0f, LINE_BREAKS | ImDrawTextFlags_CpuFineClip);
		s = (eol < end && *eol == '\n') ? eol + 1 : eol;
	}
	if (all.empty() || all.back() == '\n') lines++;

	const ImGuiID id = window->GetID(label);
	ImGui::PushStyleVar(ImGuiStyleVar_FramePadding, ImVec2(0, 0));
	ImGui::PushStyleVar(ImGuiStyleVar_FrameBorderSize, 0.0f);
	ImGui::PushStyleVar(ImGuiStyleVar_ScrollbarSize, NO_SCROLLBAR);
	for (ImGuiCol color : { ImGuiCol_Text, ImGuiCol_FrameBg, ImGuiCol_InputTextCursor })
		ImGui::PushStyleColor(color, IM_COL32_BLACK_TRANS);
	ImGui::InputTextMultiline(label, all.data(), all.size() + 1, ImVec2(width, lines * height), ImGuiInputTextFlags_ReadOnly | ImGuiInputTextFlags_WordWrap | ImGuiInputTextFlags_NoHorizontalScroll);
	ImGui::PopStyleColor(3);
	ImGui::PopStyleVar(3);

	if (ImGui::GetActiveID() != id) return false;
	// A click that selects nothing must not keep the keys away from the game
	const ImGuiInputTextState *state = ImGui::GetInputTextState(id);
	if (!ImGui::IsMouseDown(ImGuiMouseButton_Left) && !(state && state->HasSelection())) {
		ImGui::ClearActiveID();
		return false;
	}
	return true;
}

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-31 - 1.0.0: First version, for cs82.
//------------------------------------------------------------------------------------/
