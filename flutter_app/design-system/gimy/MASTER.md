# Gimy Glass Design System

This file is the visual source of truth for the Flutter application.

## Direction

- Native-feeling iOS glass language, adapted to Android touch targets.
- Persian-first, RTL-aware layouts. Directional padding/alignment is required.
- Glass is used for hierarchy, not decoration: one blur layer per meaningful surface.
- Brand action color is iOS blue; green is reserved for success and progress.

## Color tokens

| Token | Light | Dark | Purpose |
| --- | --- | --- | --- |
| primary | `#0A84FF` | `#64A8FF` | Primary action, selection, focus |
| secondary | `#5E5CE6` | `#8E8CFF` | Supporting accent and background glow |
| background | `#F4F7FB` | `#080B12` | App canvas |
| foreground | `#111827` | `#F7F9FC` | Main text |
| muted | `#526071` | `#AAB4C3` | Secondary text, AA on its canvas |
| success | `#16834A` | `#4CD47B` | Completed state only |
| warning | `#A26000` | `#FFD166` | Deferred state only |
| danger | `#C93737` | `#FF7B7B` | Error/destructive state only |

Glass surfaces use white at 62–78% in light mode and white at 8–14% in dark
mode, a 1px highlight border, and blur radius 18px.

## Geometry and spacing

- Radius: 12 (small), 16 (controls), 20 (cards), 24 (hero/modal), 999 (pill).
- Spacing follows a 4px base: 4, 8, 12, 16, 20, 24, 32, 40.
- Minimum touch target: 48dp on Android, never below the requested 44px.
- Page horizontal padding: 20px; compact screens: 16px.

## Elevation and motion

- Card shadow: black 8–14%, blur 24–32, vertical offset 8–12.
- Focus: 2px primary ring with visible contrast.
- Press feedback: scale to 0.97, 90ms down / 180ms release.
- Standard transition: 240ms, `easeOutCubic`; modal: 280ms.
- `MediaQuery.disableAnimations` turns non-essential transitions into zero duration.

## Typography

- Persian: Vazirmatn. English fallback: Roboto.
- Display 34/700, title 22/700, body 16/400 with 1.5 line height,
  label 14/600, caption 12/500.
- Do not use letter spacing on Persian text.

## Components

- `GlassSurface`: reusable blurred card/container.
- `GimyBackground`: calm mesh-like gradient canvas.
- `GimyPressable`: scale, hover, focus and semantic feedback.
- `GimySegmentedControl`: iOS-like animated segmented selection.
- `showGimyBottomSheet`: rounded top sheet with safe-area and drag handle.

## Postpone behavior

An exercise is a single queue block. A contiguous Superset is also one block so
its membership remains valid. Postpone swaps the active block with the directly
following block, marks the moved block deferred, preserves every recorded set,
and activates the swapped-in block. The last block and a one-block queue cannot
be postponed.
