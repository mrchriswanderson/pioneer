//====================================================================================\
// Project: Pioneer
//    Repo: pioneer
//    File: src/test/TestSelectableText.cpp
// Version: 1.0.0
// Changed: 2026-12-31 08:46:45 AM PST
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// Notes:
//   FORK: cs82 -- CustomCodeDoc/change-sets/cs82-copilot-copy.md
//   Selects with a mouse and copies with keys that exist only inside Dear ImGui: no window, no game, and a clipboard of
//   its own, so the one of the computer is never touched.
//------------------------------------------------------------------------------------/

#include "doctest/doctest.h"
#include "imgui/imgui.h"
#include "imgui/imgui_internal.h"
#include "pigui/SelectableText.h"

namespace {
	const ImU32 GREEN = IM_COL32(119, 238, 33, 255), WHITE = IM_COL32(244, 244, 245, 255);
	std::string s_clipboard;

	struct Screen {
		std::vector<PiGui::Draw::ColoredText> parts;
		float width = 200;
		bool selecting = false;
		ImVec2 start;
		float line = 0, contentHeight = 0;
		int green = 0, white = 0, other = 0;

		Screen()
		{
			ImGui::CreateContext();
			ImGuiIO &io = ImGui::GetIO();
			io.IniFilename = nullptr;
			io.DisplaySize = ImVec2(800, 600);
			io.DeltaTime = 1.0f / 60.0f;
			io.BackendFlags |= ImGuiBackendFlags_RendererHasTextures;
			io.Fonts->AddFontDefault();
			s_clipboard = "untouched";
			ImGui::GetPlatformIO().Platform_SetClipboardTextFn = [](ImGuiContext *, const char *text) { s_clipboard = text; };
			ImGui::GetPlatformIO().Platform_GetClipboardTextFn = [](ImGuiContext *) { return s_clipboard.c_str(); };
		}
		~Screen()
		{
			for (ImTextureData *t : ImGui::GetPlatformIO().Textures) t->SetStatus(ImTextureStatus_Destroyed);
			ImGui::DestroyContext();
		}

		void Frame()
		{
			ImGui::NewFrame();
			ImGui::SetNextWindowPos(ImVec2(0, 0));
			ImGui::SetNextWindowSize(ImVec2(width, 500));
			ImGui::Begin("test", nullptr, ImGuiWindowFlags_NoDecoration);
			start = ImGui::GetCursorScreenPos();
			line = ImGui::GetFontSize();
			selecting = PiGui::Draw::SelectableText("##text", parts);
			contentHeight = ImGui::GetItemRectSize().y;
			green = white = other = 0;
			for (const ImDrawVert &v : ImGui::GetWindowDrawList()->VtxBuffer) {
				if (v.col == GREEN) green++;
				if (v.col == WHITE) white++;
			}
			ImGui::End();
			ImGui::Render();
			for (ImTextureData *t : ImGui::GetPlatformIO().Textures)
				if (t->Status != ImTextureStatus_Destroyed) { t->SetTexID(ImTextureID(1)); t->SetStatus(ImTextureStatus_OK); }
		}
		void Mouse(float x, float y) { ImGui::GetIO().AddMousePosEvent(start.x + x, start.y + y); Frame(); }
		void Button(bool down) { ImGui::GetIO().AddMouseButtonEvent(0, down); Frame(); }
		void Drag(ImVec2 from, ImVec2 to) { Mouse(from.x, from.y); Button(true); Mouse(to.x, to.y); Button(false); Frame(); }
		// The key of the command as the Mac sends it, Cmd, or Ctrl elsewhere
		void Command(ImGuiKey key)
		{
			ImGuiIO &io = ImGui::GetIO();
			const ImGuiKey mod = io.ConfigMacOSXBehaviors ? ImGuiMod_Super : ImGuiMod_Ctrl;
			io.AddKeyEvent(mod, true); io.AddKeyEvent(key, true); Frame(); Frame();
			io.AddKeyEvent(key, false); io.AddKeyEvent(mod, false); Frame(); Frame();
		}
	};
} // namespace

TEST_CASE("Selectable text")
{
	Screen s;
	s.parts = { { "You: fly to Mars", GREEN }, { "AI: on the way", WHITE } };
	s.Frame();
	s.Frame();

	SUBCASE("each part has its color")
	{
		CHECK(s.green == 4 * 13); // four corners for each letter that is not a blank
		CHECK(s.white == 4 * 11);
	}
	SUBCASE("one part is selected and copied")
	{
		s.Drag(ImVec2(0, 3), ImVec2(190, 3));
		CHECK(s.selecting);
		CHECK(ImGui::GetIO().WantCaptureKeyboard);
		CHECK(s_clipboard == "untouched");
		s.Command(ImGuiKey_C);
		CHECK(s_clipboard == "You: fly to Mars");
	}
	SUBCASE("a selection goes across the parts, and stays when a line is added")
	{
		s.Drag(ImVec2(0, 3), ImVec2(190, s.line + 3));
		s.parts.push_back({ "You: thanks", GREEN });
		s.Frame();
		s.Frame();
		s.Command(ImGuiKey_C);
		CHECK(s_clipboard == "You: fly to Mars\nAI: on the way");
	}
	SUBCASE("everything is selected with the key for it")
	{
		s.Drag(ImVec2(0, 3), ImVec2(40, 3));
		s.Command(ImGuiKey_A);
		s.Command(ImGuiKey_C);
		CHECK(s_clipboard == "You: fly to Mars\nAI: on the way");
	}
	SUBCASE("a double click selects a word")
	{
		s.Mouse(5, 3);
		for (int i = 0; i < 2; i++) { s.Button(true); s.Button(false); }
		s.Command(ImGuiKey_C);
		CHECK(s_clipboard.substr(0, 3) == "You");
		CHECK(s_clipboard.size() < 6);
	}
	SUBCASE("a plain click leaves the keys to the game")
	{
		s.Mouse(20, 3);
		s.Button(true);
		s.Button(false);
		s.Frame();
		CHECK_FALSE(s.selecting);
		CHECK_FALSE(ImGui::GetIO().WantCaptureKeyboard);
	}
	SUBCASE("Escape ends the selection, and so does a click beside the text")
	{
		s.Drag(ImVec2(0, 3), ImVec2(190, 3));
		ImGui::GetIO().AddKeyEvent(ImGuiKey_Escape, true);
		s.Frame();
		ImGui::GetIO().AddKeyEvent(ImGuiKey_Escape, false);
		s.Frame();
		CHECK_FALSE(s.selecting);
		s.Drag(ImVec2(0, 3), ImVec2(190, 3));
		CHECK(s.selecting);
		s.Mouse(20, 400);
		s.Button(true);
		s.Button(false);
		CHECK_FALSE(s.selecting);
	}
	SUBCASE("long lines break at the same places as in the field")
	{
		s.parts = { { "You: one two  three four five six seven eight nine ten eleven twelve", GREEN }, { "", WHITE },
			{ "AI: averyveryveryveryveryveryverylongwordwithoutanyblank, then\n\nmore lines \xC3\xA9\xC3\xA8 and so on and on\n", WHITE }, { "You: end", GREEN } };
		std::string all;
		for (size_t i = 0; i < s.parts.size(); i++) all += (i ? "\n" : "") + s.parts[i].text;
		for (float width : { 90.0f, 133.0f, 200.0f, 411.0f }) {
			CAPTURE(width);
			s.width = width;
			s.Frame();
			s.Frame();
			const int lines = int(s.contentHeight / s.line + 0.5f);
			// The last line must hold exactly the last part, or the text and the field have moved apart
			s.Drag(ImVec2(0, (lines - 1) * s.line + 3), ImVec2(width, (lines - 1) * s.line + 3));
			REQUIRE(ImGui::GetInputTextState(ImGui::GetActiveID()) != nullptr);
			CHECK(ImGui::GetInputTextState(ImGui::GetActiveID())->LineCount == lines);
			s.Command(ImGuiKey_C);
			CHECK(s_clipboard == "You: end");
			s.Command(ImGuiKey_A);
			s.Command(ImGuiKey_C);
			CHECK(s_clipboard == all);
			s.Mouse(20, 480);
			s.Button(true);
			s.Button(false);
		}
	}
}

TEST_CASE("Selecting in a list that scrolls does not move it, also when a message arrives")
{
	Screen s;
	for (int i = 0; i < 40; i++) s.parts.push_back({ "AI: message " + std::to_string(i), WHITE });
	float scroll = -1, setScroll = -1;
	bool selecting = false;
	auto frame = [&]() {
		ImGui::NewFrame();
		ImGui::SetNextWindowPos(ImVec2(0, 0));
		ImGui::SetNextWindowSize(ImVec2(300, 300));
		ImGui::Begin("test", nullptr, ImGuiWindowFlags_NoDecoration);
		s.start = ImGui::GetCursorScreenPos();
		s.line = ImGui::GetFontSize();
		ImGui::BeginChild("chat", ImVec2(0, 10 * s.line));
		if (setScroll >= 0) ImGui::SetScrollY(setScroll);
		setScroll = -1;
		selecting = PiGui::Draw::SelectableText("##text", s.parts);
		scroll = ImGui::GetScrollY();
		ImGui::EndChild();
		ImGui::End();
		ImGui::Render();
		for (ImTextureData *t : ImGui::GetPlatformIO().Textures)
			if (t->Status != ImTextureStatus_Destroyed) { t->SetTexID(ImTextureID(1)); t->SetStatus(ImTextureStatus_OK); }
	};
	ImGuiIO &io = ImGui::GetIO();
	frame();
	frame();
	setScroll = 20 * s.line; // message 20 is at the top
	frame();
	frame();
	REQUIRE(scroll == 20 * s.line);
	io.AddMousePosEvent(s.start.x, s.start.y + 3);
	frame();
	io.AddMouseButtonEvent(0, true);
	frame();
	io.AddMousePosEvent(s.start.x + 250, s.start.y + s.line + 3);
	frame();
	s.parts.push_back({ "AI: new, while the button is down", WHITE });
	frame();
	io.AddMouseButtonEvent(0, false);
	frame();
	s.parts.push_back({ "AI: new, after it", WHITE });
	frame();
	frame();
	CHECK(selecting);
	CHECK(scroll == 20 * s.line);
	const ImGuiKey mod = io.ConfigMacOSXBehaviors ? ImGuiMod_Super : ImGuiMod_Ctrl;
	io.AddKeyEvent(mod, true);
	io.AddKeyEvent(ImGuiKey_C, true);
	frame();
	frame();
	CHECK(s_clipboard == "AI: message 20\nAI: message 21");
	io.AddKeyEvent(ImGuiKey_C, false);
	io.AddKeyEvent(mod, false);
	frame();
	// The wheel still scrolls the list, over the text
	io.AddMouseWheelEvent(0, 1);
	for (int i = 0; i < 5; i++) frame();
	CHECK(scroll < 20 * s.line);
}

TEST_CASE("An input field takes 4,000 pasted letters, and lines become one line")
{
	Screen s;
	s_clipboard = "first line\nsecond line " + std::string(4000, 'x');
	std::vector<char> buffer(8192, 0);
	auto frame = [&](bool focus) {
		ImGui::NewFrame();
		ImGui::Begin("input");
		if (focus) ImGui::SetKeyboardFocusHere();
		ImGui::InputText("##in", buffer.data(), buffer.size(), ImGuiInputTextFlags_EnterReturnsTrue);
		ImGui::End();
		ImGui::Render();
		for (ImTextureData *t : ImGui::GetPlatformIO().Textures)
			if (t->Status != ImTextureStatus_Destroyed) { t->SetTexID(ImTextureID(1)); t->SetStatus(ImTextureStatus_OK); }
	};
	frame(true);
	frame(false);
	frame(false);
	ImGuiIO &io = ImGui::GetIO();
	io.AddKeyEvent(io.ConfigMacOSXBehaviors ? ImGuiMod_Super : ImGuiMod_Ctrl, true);
	io.AddKeyEvent(ImGuiKey_V, true);
	frame(false);
	frame(false);
	CHECK(std::string(buffer.data()) == "first line second line " + std::string(4000, 'x'));
}

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-31 - 1.0.0: First version, for cs82.
//------------------------------------------------------------------------------------/
