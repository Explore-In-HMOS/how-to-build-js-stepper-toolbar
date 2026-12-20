# How to build JS Stepper Toolbar

HarmonyOS smart watch codelab: a three-step watch face setup wizard (dial, complication, color) built with `Stepper`/`StepperItem` and `Select`, with a live `PreviewCard` that receives the color swatch through a `@BuilderParam` slot. Each change is saved to `@ohos.data.preferences` and restored on launch; Done confirms with a toast and "Reset to defaults" restores the start state. Layout insets content into the round screen's safe square using `display` size and shape. A legacy JS UI version (`@system.storage`) remains in `js/` but is not part of the Stage build. Part of the [Explore-In-HMOS sample catalog](https://github.com/Explore-In-HMOS/hmos-index).

## Project

| | |
|---|---|
| Platform | Smart wearable (HarmonyOS watch), `deviceTypes: ["wearable"]` |
| Language | ArkTS with ArkUI, Stage model (`apiType: "stageMode"`) |
| SDK | HarmonyOS 6.1.1(24), target and compatible (`build-profile.json5`); hvigor model 6.1.1 |
| Kits | ArkUI (`display`, `UIContext` prompt), ArkData (`preferences`), Ability Kit (`common.Context`), Performance Analysis Kit (`hilog`) |
| Permissions | None |

## Layout

| Path | Role |
|---|---|
| `entry/src/main/ets/pages/Index.ets` | Wizard: three `StepperItem`s with `Select` options, `onFinish` toast, reset, `display.on('change')` listener |
| `entry/src/main/ets/components/PreviewCard.ets` | Live preview; color swatch injected via `@BuilderParam swatch` |
| `entry/src/main/ets/common/WatchFaceStore.ets` | `WatchFaceConfig`, `defaultConfig()`, preferences store `wf_store` with per-key fallbacks |
| `entry/src/main/ets/common/ScreenMetrics.ets` | Screen size and `ScreenShape.ROUND` detection, inscribed-square safe area |
| `entry/src/main/js/MainAbility/`, `entry/src/main/config.json` | Legacy FA/JS UI version; ignored by the Stage build |

## Gotchas

- `Stepper`/`StepperItem` are deprecated since API 22; the build warns but they still run on API 24.
- `screenShape` needs API 18; without it the shape is inferred from square bounds.
- If preferences fail to open, the store falls back to in-memory defaults; keep that path non-throwing.
- `display.off('change')` runs on page disappear; keep the pair balanced if you move the listener.

## Build and run

1. Open the repository root in DevEco Studio 6.1.1 or later; the first sync runs `ohpm install`.
2. Signing: `signingConfigs` in `build-profile.json5` is empty on purpose. Use File > Project Structure > Signing Configs > Automatically generate signature, or a manual profile with the watch UDID.
3. Build: Build > Build Hap(s), or `hvigorw assembleHap --mode module -p product=default` with the DevEco command line tools.
4. Run on a watch or the emulator (the Previewer does not reflect real display metrics, toasts or preference flushing). Device setup: [Run on a Smart Wearable](https://github.com/Explore-In-HMOS/hmos-index/blob/main/docs/GETTING_STARTED.md#5-run-on-a-smart-wearable).

## Conventions

- Write "HarmonyOS", never "HarmonyOS NEXT" or "Harmony OS", in code, strings and docs.
- The first line of `README.md` is the catalog index note; keep it first. README titles use "How To ..." with every word capitalized.
- Never commit signing material (`*.p12`, `*.cer`, `*.p7b`).
- License: MIT, `Copyright (c) <year> Explore-In-HMOS`.
