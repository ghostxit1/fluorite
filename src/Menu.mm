#include "Menu.h"
#include "imgui.h"

bool gMenuVisible = true;
bool gProjectedBalls = true;
bool gProjectionLines = true;
bool gPocketMarkers = true;
bool gKeepPreview = true;
bool gOpponentPreview = true;
bool gPotAlert = true;
bool gScratchAlert = true;
float gPower = 0.5f;
float gLineThickness = 1.0f;
float gLineTransparency = 1.0f;
int gBallsStyle = 0;
int gLinesStyle = 1;
int gPocketStyle = 0;
int gPocketAnim = 1;

static ImVec4 purple = ImVec4(0.60f, 0.45f, 0.95f, 1.0f);
static ImVec4 bg     = ImVec4(0.06f, 0.06f, 0.09f, 0.97f);
static ImVec4 card   = ImVec4(0.11f, 0.11f, 0.14f, 1.0f);

static void toggle_pill(const char *label, bool *v) {
    ImGui::PushStyleVar(ImGuiStyleVar_FrameRounding, 14.0f);
    ImGui::PushStyleColor(ImGuiCol_FrameBg, *v ? purple : ImVec4(0.2f, 0.2f, 0.2f, 1.0f));
    ImGui::Checkbox(label, v);
    ImGui::PopStyleColor();
    ImGui::PopStyleVar();
}

static void slider_bubble(const char *label, float *v, float lo, float hi, const char *fmt) {
    ImGui::PushStyleVar(ImGuiStyleVar_FrameRounding, 12.0f);
    ImGui::PushStyleColor(ImGuiCol_FrameBg, ImVec4(0.2f, 0.2f, 0.2f, 1.0f));
    ImGui::SliderFloat(label, v, lo, hi, fmt);
    ImGui::PopStyleColor();
    ImGui::PopStyleVar();
}

static void tab_visualization() {
    ImGui::Columns(3, nullptr, false);

    ImGui::TextUnformatted("Prediction");
    ImGui::SameLine(ImGui::GetColumnWidth() - 60);
    static bool predictionOn = true;
    toggle_pill("##pred", &predictionOn);

    slider_bubble("Power", &gPower, 0.0f, 1.0f, "%.1f");
    ImGui::Checkbox("Lock power", &gProjectedBalls);
    ImGui::Checkbox("Projected Balls", &gProjectedBalls);
    ImGui::Checkbox("Projection Lines", &gProjectionLines);
    ImGui::Checkbox("Pocket Markers", &gPocketMarkers);
    ImGui::Checkbox("Keep Preview", &gKeepPreview);
    ImGui::Checkbox("Opponent Preview", &gOpponentPreview);

    ImGui::NextColumn();

    ImGui::TextUnformatted("Alerts");
    ImGui::SameLine(ImGui::GetColumnWidth() - 60);
    static bool alertsOn = true;
    toggle_pill("##alerts", &alertsOn);

    ImGui::Checkbox("Pot Alert", &gPotAlert);
    ImGui::Checkbox("Scratch Alert", &gScratchAlert);

    ImGui::NextColumn();

    ImGui::TextUnformatted("Styling");
    ImGui::Combo("Balls Style", &gBallsStyle, "Classic\0");
    ImGui::Combo("Lines Style", &gLinesStyle, "Neon\0");
    slider_bubble("Thickness", &gLineThickness, 0.0f, 2.0f, "%.2f");
    slider_bubble("Transparency", &gLineTransparency, 0.0f, 1.0f, "%.2f");
    ImGui::Combo("Pocket Style", &gPocketStyle, "Arrow\0");
    ImGui::Combo("Pocket Anim", &gPocketAnim, "Burst\0");

    ImGui::Columns(1);
}

static void tab_automation() {
    ImGui::Columns(3, nullptr, false);

    ImGui::TextUnformatted("Auto Aim");
    ImGui::SameLine(ImGui::GetColumnWidth() - 60);
    static bool autoAim = false;
    toggle_pill("##aim", &autoAim);

    ImGui::TextUnformatted("Aim Guide");
    ImGui::SameLine(ImGui::GetColumnWidth() - 60);
    static bool aimGuide = false;
    toggle_pill("##guide", &aimGuide);

    static int playStyle = 0;
    static int aimMethod = 0;
    static int spinMode = 0;
    static int fakeBreak = 0;
    static int fakeMode = 0;

    ImGui::Combo("Play Style", &playStyle, "Smart\0");
    ImGui::Combo("Aiming Method", &aimMethod, "Touches\0");
    ImGui::Combo("Use Spin", &spinMode, "On breakshot\0");
    ImGui::Combo("Fake Breakshot", &fakeBreak, "Off\0");
    ImGui::Combo("Fake Mode", &fakeMode, "No pocketing\0");

    ImGui::NextColumn();

    ImGui::TextUnformatted("ITER/SEC");
    ImGui::Dummy(ImVec2(80, 80));
    ImGui::TextUnformatted("---");

    static bool solverStatus = true;
    ImGui::Checkbox("Solver Status", &solverStatus);

    static bool luckyShot = false;
    toggle_pill("Lucky Shot", &luckyShot);

    static int target = 0;
    ImGui::Combo("Target", &target, "Gold\0");
    ImGui::Button("Play");

    ImGui::NextColumn();

    ImGui::TextUnformatted("Auto Queue");
    static int tier = 0;
    ImGui::Combo("Tier Selection", &tier, "Max\0");
    ImGui::Button("Play");
    ImGui::SameLine();
    ImGui::Button("Stop");

    ImGui::TextUnformatted("Stats");
    ImGui::TextColored(ImVec4(0.3f, 0.9f, 0.4f, 1.0f), "+0 coins");
    ImGui::Separator();
    ImGui::Text("Balance 0   Games 0   Win 0%%");

    ImGui::Columns(1);
}

static void tab_settings() {
    ImGui::Columns(3, nullptr, false);

    ImGui::TextUnformatted("Game");
    static bool adblock = false;
    ImGui::Checkbox("Adblock", &adblock);
    ImGui::Button("Unlock Achievements");
    ImGui::Button("Reset Guest");
    ImGui::Button("Load Guest");
    ImGui::Button("Save Guest");

    ImGui::NextColumn();

    ImGui::TextUnformatted("Appearance");
    static bool streamproof = false;
    static bool liquidGlass = false;
    ImGui::Checkbox("Streamproof", &streamproof);
    ImGui::Checkbox("Liquid Glass", &liquidGlass);

    static int watermark = 0;
    static int position = 0;
    ImGui::Combo("Watermark", &watermark, "Short\0");
    ImGui::Combo("Position", &position, "Bottom Right\0");

    ImGui::NextColumn();

    ImGui::TextUnformatted("Configs");
    ImGui::Button("Save Config");
    ImGui::Button("Load Config");
    ImGui::Button("Reset");

    ImGui::Separator();
    ImGui::TextUnformatted("About");
    ImGui::TextDisabled("Version 2.6.4");
    ImGui::TextDisabled("Telegram: @fluorite");

    ImGui::Columns(1);
}

extern "C" void draw_fluorite_menu() {
    if (!gMenuVisible) return;

    ImGui::SetNextWindowSize(ImVec2(620, 340), ImGuiCond_FirstUseEver);
    ImGui::PushStyleColor(ImGuiCol_WindowBg, bg);
    ImGui::PushStyleColor(ImGuiCol_FrameBg, card);
    ImGui::PushStyleVar(ImGuiStyleVar_WindowRounding, 18.0f);

    if (ImGui::Begin("FLUORITE", nullptr, ImGuiWindowFlags_NoTitleBar | ImGuiWindowFlags_NoResize)) {
        ImGui::TextColored(purple, "FLUORITE");
        ImGui::SameLine(120);

        static int tab = 0;
        if (ImGui::Button("Visualization")) tab = 0;
        ImGui::SameLine();
        if (ImGui::Button("Automation")) tab = 1;
        ImGui::SameLine();
        if (ImGui::Button("Settings")) tab = 2;

        ImGui::SameLine(ImGui::GetWindowWidth() - 30);
        if (ImGui::Button("X")) gMenuVisible = false;

        ImGui::Separator();

        if (tab == 0) tab_visualization();
        else if (tab == 1) tab_automation();
        else tab_settings();
    }

    ImGui::End();
    ImGui::PopStyleVar();
    ImGui::PopStyleColor(2);
}
