// Offsets.h — 8 Ball Pool v56.35.0 (arm64)
#pragma once
#include <cstdint>

#define GAME_VERSION "56.35.0"

// --- libloader internal function offsets ---
static const uint64_t kOffPhysicsTrajectory = 0x188000; // Guideline prediction
static const uint64_t kOffCushionCalc       = 0x188240; // Cushion bounce
static const uint64_t kOffBallSync          = 0x188560; // Ball state sync
static const uint64_t kOffMenuRender        = 0x188980; // ImGui Metal render

// --- SharedGameManager / ball table (verify per build) ---
static const uint64_t kOffSharedGameManager = 0x2A8F1C0;
static const uint64_t kOffBallArray         = 0x38;
static const uint64_t kOffBallCount         = 0x40;
static const uint64_t kOffCueBall           = 0x48;
