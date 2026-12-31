> **Note:** To access all shared projects, get information about environment setup, and view other guides, please visit [Explore-In-HMOS Index](https://github.com/Explore-In-HMOS/hmos-index).
>
> **Catalog:** See this project with related samples on the [catalog website](https://explore-in-hmos.github.io/projects/how-to-build-js-stepper-toolbar/), or [browse all samples](https://explore-in-hmos.github.io/). New here? Read the [introduction article](https://medium.com/huawei-developers/600-open-source-samples-for-building-harmonyos-apps-24bbb370caf6).

# How to build JS Stepper Toolbar

The **Watch-Face Setup Wizard** application is a HarmonyOS wearable application that demonstrates how to build a guided, multi-step configuration flow that lets a wearer assemble a custom watch face — dial, complications, and color — and persist it so it survives an app restart. It combines a Stepper-driven wizard, a real-time preview using content projection, and display-aware responsive layout to solve first-run watch-face setup on small circular and rectangular screens.

# Preview

<div>
    <img src="./screenshots/ss1.png" width="24%">
    <img src="./screenshots/ss2.png" width="24%">
    <img src="./screenshots/ss3.png" width="24%">
    <img src="./screenshots/ss4.png" width="24%">
</div>

# Use Cases

- The wearer walks through three steps — **Choose Dial → Complications → Color** — using the Stepper's built-in **Back / Next / Done** navigation.
- Selecting a dial, toggling a complication, or picking a color updates the in-app **live preview** immediately, with no explicit apply step.
- The layout reads the real screen via `@ohos.display` (size + shape) and insets content into the circle's inscribed-square safe area, so nothing clips on a round face; rectangular faces use full width.
- The multi-stage flow is driven by `<Stepper>` / `<StepperItem>`, while the live color swatch is projected into the preview component through a `@BuilderParam` slot.
- If the preferences store cannot be opened or a stored value is corrupt, the wizard silently falls back to sensible defaults instead of crashing.
- Every change is auto-saved to `@ohos.data.preferences` and re-hydrated on launch, so the configured face is tracked locally and survives an app restart.
- Tapping **Done** commits the configuration and confirms with a toast; the subtle **Reset to defaults** action restores the starting configuration and returns to step one.

# Technology

## Stack

- **Languages**: ArkTS / ArkUI (Stage model)
- **Frameworks**: HarmonyOS SDK 6.1.1(24)
- **Tools**: DevEco Studio Vers 6.1.1
- **Libraries**:
    - `@kit.AbilityKit` (`common` — `UIAbilityContext` / `Context`)
    - `@kit.ArkUI` (`@ohos.display` for screen size + shape; `UIContext`)
    - `@kit.ArkData` (`@ohos.data.preferences` for local persistence)
    - `@kit.PerformanceAnalysisKit` (`@ohos.hilog` logging)
    - `@kit.CoreFileKit` (backup extension ability)

# Directory Structure

```
HowToBuildJsStepperToolbar/
├── AppScope/
│   ├── app.json5
│   └── resources/
├── entry/
│   └── src/main/
│       ├── ets/
│       │   ├── entryability/
│       │   │   └── EntryAbility.ets          # UIAbility; loads pages/Index
│       │   ├── entrybackupability/
│       │   │   └── EntryBackupAbility.ets     # backup/restore extension
│       │   ├── pages/
│       │   │   └── Index.ets                  # 3-step wizard (Stepper/StepperItem, Select, Divider)
│       │   ├── components/
│       │   │   └── PreviewCard.ets            # live preview; color swatch injected via @BuilderParam (slot)
│       │   └── common/
│       │       ├── WatchFaceStore.ets         # persistence manager (@ohos.data.preferences)
│       │       └── ScreenMetrics.ets          # display-aware round-safe layout metrics (@ohos.display)
│       ├── module.json5
│       └── resources/
├── build-profile.json5
├── hvigorfile.ts
└── oh-package.json5
```

# Constraints and Restrictions

## Supported Devices

- This demo is supported on **HarmonyOS Wearables** (deviceTypes: `wearable`).
- HarmonyOS wearable emulators and physical devices are supported for development and testing.
- Running on a device or emulator requires a valid **signing configuration** in DevEco Studio; the built-in Previewer runs without signing.

## App Limits

- Configuration is stored in the app sandbox via `@ohos.data.preferences`; the data is private to the app and is removed when the app is uninstalled.
- Round-safe layout relies on `@ohos.display` reporting `screenShape` (available since API 18); on devices that do not report it, the shape is inferred from square screen bounds.
- `Stepper` / `StepperItem` are deprecated since API 22 (in favor of `Swiper`); they still compile and run on API 24 but emit deprecation warnings during the build.
- Some runtime behavior — real display metrics, the confirmation toast, and preference flushing — may not fully reflect in the DevEco Previewer; verify on a wearable emulator or physical device.

# License

**How to build JS Stepper Toolbar** is distributed under the terms of the MIT License.  
See the [LICENSE](/LICENSE) for more information.
