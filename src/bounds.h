// Generated from docs/specification/tokens.json. Do not edit, run node docs/specification/tokens.mjs
#pragma once
struct Bound { int least, most, defaults; };
inline constexpr Bound BoundTransparency{0, 100, 50};
inline constexpr Bound BoundBlur{0, 15, 13};
inline constexpr Bound BoundCorners{0, 16, 8};
inline constexpr Bound BoundPanelSize{40, 64, 52};
