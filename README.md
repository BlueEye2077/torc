<div align="center">
  <img src="assets/images/icon/app_icon.png" alt="Torc logo" width="120" />

  # Torc

  *An offline automotive part scanner powered by on-device TensorFlow Lite. No generated Dart code, no network required.*

  [![Flutter](https://img.shields.io/badge/Flutter-stable-02569B?logo=flutter)](https://flutter.dev/)
  [![Dart](https://img.shields.io/badge/Dart-%5E3.13.0-0175C2?logo=dart)](https://dart.dev/)
  [![State Management](https://img.shields.io/badge/State_Management-Cubit-02569B)](https://pub.dev/packages/flutter_bloc)
  [![On-Device ML](https://img.shields.io/badge/ML-On--Device_TFLite-FF6F00?logo=tensorflow&logoColor=white)](https://pub.dev/packages/tflite_flutter)
  [![Design: Figma](https://img.shields.io/badge/Design-Figma-F24E1E?logo=figma&logoColor=white)](https://www.figma.com/design/eh3Dg0TTJRmyvSjteSPtDn/Torc?node-id=0-1&t=Pr1o0ClP72LyN4uK-1)
  [![CI](https://github.com/BlueEye2077/torc/actions/workflows/ci.yml/badge.svg)](https://github.com/BlueEye2077/torc/actions/workflows/ci.yml)
  [![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

  <p>
    <a href="#demo--walkthrough">Demo</a> ·
    <a href="#features">Features</a> ·
    <a href="#getting-started">Getting Started</a> ·
    <a href="#architecture">Architecture</a> ·
    <a href="#decisions--dead-ends">Decisions &amp; Dead Ends</a> ·
    <a href="#ai-assisted-workflow">AI Workflow</a> ·
    <a href="#on-device-ml-pipeline">ML Pipeline</a>
  </p>
</div>

## About

Torc identifies 50 automotive parts across 17 mechanical and electrical systems on-device using TensorFlow Lite, enriches each prediction with structured technical specs, and persists scan history locally in SQLite. It was built both as a practical offline field utility and a portfolio case study in on-device ML integration, native Dart 3 Clean Architecture, custom Flutter animations, and defensive async state handling.

Start with [Decisions & Dead Ends](#decisions--dead-ends) for the engineering trade-offs, or [tflite_data_source.dart](lib/features/home/data/datasources/tflite_data_source.dart) and [lib/features/library](lib/features/library) for the implementation.

## Demo & Walkthrough

Watch the walkthrough below, visit the portfolio demo page, or inspect the [initial Figma Make UI design](https://www.figma.com/design/eh3Dg0TTJRmyvSjteSPtDn/Torc?node-id=0-1&t=Pr1o0ClP72LyN4uK-1) (the System tab and Low Confidence flow were designed directly in Flutter):

<p align="center">
  <a href="https://ahmedbadawy.vercel.app/projects/torc" target="_blank" rel="noopener noreferrer">
    <img src="https://img.shields.io/badge/LAUNCH_DEMO-Portfolio_Page_%26_Walkthrough-D97B3F?style=for-the-badge&labelColor=0E0D0C&logo=flutter&logoColor=D97B3F" alt="Launch Demo: Portfolio Page & Walkthrough" height="42" />
  </a>
</p>

<div align="center">

https://github.com/user-attachments/assets/7e4930b1-d1a5-4269-a1b5-39709f06b533

</div>

| Analyzing | Scan Result | Low Confidence | System |
| :---: | :---: | :---: | :---: |
| <img src="assets/screenshots/analyzing_screen.png" alt="Analyzing screen" width="190" /> | <img src="assets/screenshots/scan_result_screen.png" alt="Scan result screen" width="190" /> | <img src="assets/screenshots/low_confidence_screen.png" alt="Low confidence candidates screen" width="190" /> | <img src="assets/screenshots/system_screen.png" alt="System telemetry screen" width="190" /> |

## Features

| Feature | Highlights |
|---|---|
| **Offline Part Scanner** | Captures or imports a part photo, opens a dark-themed free-form `image_cropper` step (`uCrop` on Android) to isolate the component, packs pixels into a `Float32List` inside `Isolate.run` (decode/resize off the UI isolate), runs TFLite inference on the CPU interpreter, and routes matches below 60% to a Low Confidence top-3 candidate view. |
| **Custom Scanning Animations** | Explicit `CustomPainter` laser-sweep animation over static corner reticles, a pulsing `ReadyStatusBadge`, 280 ms fade/slide `AnimatedSwitcher` state transitions, `Hero` detail handoffs, and a 700 ms minimum analyzing duration (added for fast AOT release inference). |
| **Part Telemetry & Web Lookup** | Displays confidence percentage, automotive system label, catalog code, structured technical specifications grid, and external browser search via `url_launcher`. |
| **Persistent Scan Library** | Saves confident scans to an indexed SQLite `scan_history` table alongside permanent sandboxed images via optional auto-save, supports explicit manual saving for user-selected low-confidence candidates, and provides detail inspection, single-item delete, and serialized clear-all. |
| **System Telemetry & Catalog Browser** | Computes live logged-scan count and combined SQLite + sidecar + image disk footprint, manages the Auto-Save preference with optimistic rollback, and exposes a system-filterable, single-expand 50-part accordion catalog. |
| **Onboarding & Native Launch Polish** | 3-slide first-launch walkthrough persisted in `SharedPreferences`, dark `#0E0D0C` native splash preserved across async startup, Android adaptive launcher icon (`6%` inset), and non-alpha iOS AppIcon catalog. |

## Getting Started

### Prerequisites

- **Flutter SDK** (`stable` channel) and **Dart** `^3.13.0`
- **Android device or emulator** (see [Known Limitations](#known-limitations) for iOS status)

> [!NOTE]
> Inference and storage are fully offline. No `.env` file, API keys, Firebase config, or codegen step is required. The quantized TFLite model (`assets/ml/car_part_classifier.tflite`), 50-part metadata catalog, and bundled fonts ship directly in the repository.

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/BlueEye2077/torc.git
   cd torc
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

4. *(Optional)* Build split-per-ABI release APKs (the `arm64-v8a` release APK weighs ~32.2 MiB):
   ```bash
   flutter build apk --release --split-per-abi
   ```

## Architecture

The codebase follows **Feature-First Clean Architecture** (`presentation` → `domain` → `data`). Three features (`home`, `library`, `system`) implement all three layers, while `onboarding` is `presentation`-only.

```mermaid
flowchart LR
    UI["Presentation (Screens & Widgets)"] --> Cubit["Cubit (Dart 3 sealed State)"]
    Cubit --> UC["Domain (UseCases & Entities)"]
    UC --> Repo["Data (Repositories -> Result#lt;T#gt;)"]
    Repo --> Local["On-Device Engines (TFLite / SQLite / Storage)"]
```

```text
lib/
├── core/
│   ├── constants/              # Asset paths and centralized UI/error strings
│   ├── data/                   # Cached offline 50-part metadata loader (PartsMetadataDataSource)
│   ├── database/               # SQLite helper, scan_history schema/index, and DB+sidecar size telemetry
│   ├── di/                     # get_it service locator registration and dispose hooks
│   ├── entities/               # Shared pure-Dart domain entities (AnalysisResultEntity, SpecsEntity)
│   ├── helpers/                # SharedPreferences, URL launcher, spacing, and navigation/nullable extensions
│   ├── models/                 # Shared metadata DTOs, sealed Result<T>, and errors/ (AppErrorHandler, AppException)
│   ├── routing/                # Route name constants and AppRouter
│   ├── storage/                # Permanent sandboxed scan image storage (filename-only persistence)
│   ├── theming/                # Dark industrial palette, typography styles, and font weight helpers
│   └── widgets/                # Shared UI primitives (ScanResultView, bottom sheet, error/confirm dialogs, badges)
├── features/
│   ├── home/                   # Camera/gallery scan, image cropper, TFLite inference, analyzing reticle, low-confidence top-3 & result (data, domain, presentation)
│   ├── library/                # SQLite scan history list, Hero detail screen, save/delete/clear-all (data, domain, presentation)
│   ├── onboarding/             # First-launch 3-slide walkthrough (presentation)
│   └── system/                 # Storage telemetry, Auto-Save toggle, How It Works sheet & 50-part catalog (data, domain, presentation)
├── main.dart                   # Native splash preservation, ScreenUtil & SharedPreferences init, GetIt setup
└── torc_app.dart               # Root MaterialApp, ScreenUtilInit, dark theme, and initial route resolution
```

Conventions followed across features:
- **Zero codegen in Dart 3:** Native `sealed` classes and exhaustive `switch` expressions power every Cubit state union, `Result<T>`, and `AppException` hierarchy, while Dart 3 Record `.wait` handles parallel futures (no `freezed`, `json_serializable`, or `build_runner`).
- **Feature boundaries & imports:** `home` acts as the composition shell (hosts `LibraryTab`/`SystemTab` and triggers `LibraryCubit.saveScan`); `library` and `system` never import each other, and shared entities, metadata, storage, and widgets live in `core/`. All `lib/` imports are relative, and UI files import `package:material_ui/material_ui.dart` instead of `flutter/material.dart`.
- **Single error boundary:** Data sources throw typed `AppException` subclasses; repositories funnel all caught errors through `AppErrorHandler.handle`, which exhaustively maps domain, SQLite, platform, filesystem, and `ParallelWaitError` exceptions into `AppErrorModel`.
- **Factory Cubits & guarded async state:** All 3 Cubits (`ScanCubit`, `LibraryCubit`, `SystemCubit`) are registered as `registerFactory` in `get_it` (data sources, repositories, and use cases as `lazySingleton`, with `dispose` hooks on `TorcDatabase` and `TFLiteDataSource`), guarding async emissions with `isClosed` and monotonic operation IDs.

## Decisions & Dead Ends

1. **Native Dart 3 (`sealed` classes, `switch`, Records) over `freezed` / `build_runner` (PRs [#5](https://github.com/BlueEye2077/torc/pull/5), [#6](https://github.com/BlueEye2077/torc/pull/6), [#11](https://github.com/BlueEye2077/torc/pull/11), [#12](https://github.com/BlueEye2077/torc/pull/12))**<br>
   After using `freezed` and `build_runner` extensively in a previous project, Torc deliberately relies on native Dart 3 `sealed` classes and exhaustive pattern matching for every Cubit state, `Result<T>`, and `AppException` hierarchy (with Record `.wait` for concurrent futures).
   - **Why:** Wanted a hands-on comparison against codegen-heavy setups. Dropping `build_runner` eliminated `.freezed.dart`/`.g.dart` noise and rebuild latency completely, trading a small amount of manual `copyWith` boilerplate for instant iteration and zero generated files.

2. **Raw `sqflite` over `drift`, with serialized writes, rollback cleanup, and filename-only image paths (PRs [#11](https://github.com/BlueEye2077/torc/pull/11), [#12](https://github.com/BlueEye2077/torc/pull/12))**<br>
   Local persistence uses `sqflite` directly for a single indexed `scan_history` table (7 columns + composite `(scanned_at DESC, id DESC)` index) instead of pulling in `drift`. `LibraryRepositoryImpl` chains every write through `_runSerialized` with file rollback on DB insert failure, while `ScanImageStorage` stores only filenames resolved dynamically under `<appDocs>/scans/`.
   - **Why:** `drift` and its code generator were overkill for one flat table, storing absolute file paths breaks across iOS sandbox container UUID rotations, and unserialized writes risked leaving orphaned image files on disk when background auto-save overlapped with Clear All.

3. **Isolate-offloaded `Float32List` preprocessing with TensorFlow-matched bilinear interpolation (PR [#5](https://github.com/BlueEye2077/torc/pull/5))**<br>
   `TFLiteDataSource` decodes images (`frame: 0` guard for GIFs), resizes to `224×224` with `interpolation: .linear`, and packs pixels into a flat `Float32List(1 * 224 * 224 * 3)` inside `Isolate.run`. Model loading also deduplicates concurrent calls via `_loadingFuture` and validates output tensor shape against `labels.txt`.
   - **Why:** Building nested 4D pixel lists on the main isolate would stall the scanning animation, and `package:image` defaults to nearest-neighbor resizing rather than the bilinear scaling Keras `image_dataset_from_directory` uses during training.

4. **60% confidence threshold with Top-3 candidate fallback & explicit manual save (PR [#16](https://github.com/BlueEye2077/torc/pull/16))**<br>
   `TFLiteDataSource` validates probability bounds and ranks up to 3 predictions (`>= 1%` floor on secondary candidates with deterministic tie-breaking), and `ScanCubit` routes `< 60%` results to `ScanLowConfidenceView` without auto-saving. Tapping a candidate opens `ScanResultView` with an explicit `SAVE TO LIBRARY` action and direct `BACK TO CANDIDATES` / `NEW SCAN` navigation.
   - **Why:** On-device testing showed everyday non-part objects (cups, bottles) and unfamiliar part variants capped near `~45%`, while occasional wrong guesses still reached `~77%` from softmax overconfidence; gating at `60%` catches uncertain scans without forcing valid garage-lit parts through manual selection, and explicit saving prevents speculative browsing from duplicating images in Library.

5. **Defensive concurrency guards across Cubits for low-probability race conditions (PRs [#5](https://github.com/BlueEye2077/torc/pull/5), [#11](https://github.com/BlueEye2077/torc/pull/11), [#12](https://github.com/BlueEye2077/torc/pull/12), [#16](https://github.com/BlueEye2077/torc/pull/16))**<br>
   Every Cubit tracks monotonic operation/generation counters (`_operationId`, `_loadOperationId`, `_clearGeneration`, `_toggleOperationId`), `SystemCubit` serializes optimistic Auto-Save writes via `_toggleQueue` while tracking `_pendingToggleCount` so `loadSystemInfo(silent: true)` preserves in-flight toggle changes, and `LibraryCubit` drops stale saves if Clear All ran mid-flight (with `ScanCubit` resetting saved-candidate state on library clear).
   - **Why:** Deliberately reasoned through rare timing races (e.g., resetting mid-scan, clearing Library while a save is in flight, double-tapping back on low-confidence results, or tapping Auto-Save while switching tabs) so asynchronous completions cannot corrupt newer UI state.

<details>
<summary><strong>Show 7 more architectural decisions &amp; fixes</strong></summary>

6. **Centralized `AppErrorHandler` with exhaustive `sealed AppException` & `ParallelWaitError` unwrapping (PRs [#6](https://github.com/BlueEye2077/torc/pull/6), [#11](https://github.com/BlueEye2077/torc/pull/11), [#12](https://github.com/BlueEye2077/torc/pull/12))**<br>
   Replaced ad-hoc `AppFailure` instantiation inside repositories with a single `AppErrorHandler.handle` boundary that exhaustively switches on `sealed AppException` subclasses, `DatabaseException`, `PlatformException`, `FileSystemException`, `FormatException`, and Dart 3 `ParallelWaitError` (from Record `.wait`).
   - **Why:** Constructing error models directly inside data/repo methods duplicated user-facing error copy and risked swallowing specific storage/SQLite failures wrapped inside `ParallelWaitError` when fetching System telemetry concurrently.

7. **Minimum 700 ms analyzing floor via parallel Record `.wait` for AOT release builds (PR [#15](https://github.com/BlueEye2077/torc/pull/15))**<br>
   `ScanCubit` runs `_classifyPartUseCase(imagePath)` concurrently with a configurable `700 ms` delay (`minAnalyzeDuration`, injectable as `Duration.zero` so future unit tests stay fast) via Dart 3 Record `.wait`.
   - **What broke:** In Android AOT `--release` builds on physical hardware, on-device TFLite inference finished so fast that `ScanAnalyzingView` vanished before rendering a full frame, making the transition from cropper to result feel like an abrupt jump.

8. **Custom Flutter animations built from first principles with `TickerMode` off-screen pausing (PRs [#4](https://github.com/BlueEye2077/torc/pull/4), [#8](https://github.com/BlueEye2077/torc/pull/8), [#9](https://github.com/BlueEye2077/torc/pull/9), [#11](https://github.com/BlueEye2077/torc/pull/11), [#12](https://github.com/BlueEye2077/torc/pull/12))**<br>
   Built the animated `ScannerReticleFrame` laser sweep (over static corner reticles), pulsing `ReadyStatusBadge`, `Hero` scan-detail transitions, and `AnimatedSwitcher` state handoffs using native Flutter implicit/explicit animation APIs instead of Lottie or Rive, wrapping every `IndexedStack` tab in `TickerMode(enabled: currentIndex == i)` driven by a `ValueNotifier<int>`.
   - **Why:** Deepened first-principles understanding of `AnimationController`, `TickerProvider`, and animation lifecycles while keeping APK size lean and pausing off-screen repeating animations so hidden tabs do not burn GPU/CPU cycles.

9. **Aligning third-party plugin Kotlin `jvmTarget` with each plugin's Java target in Gradle (PR [#4](https://github.com/BlueEye2077/torc/pull/4))**<br>
   Added a subproject Gradle hook in `android/build.gradle.kts` that inspects each third-party plugin's paired `JavaCompile.targetCompatibility` (normalizing `"8"` → `"1.8"`) and aligns its Kotlin `jvmTarget` automatically.
   - **What broke:** Plugins such as `tflite_flutter` declared Java 11 without setting a matching Kotlin `jvmTarget`, causing Kotlin to default to the host JDK and fail Android builds with *"Inconsistent JVM-target compatibility"*.

10. **Promoting shared entities, catalog, and storage into `core/` to keep `library` and `system` decoupled (PRs [#10](https://github.com/BlueEye2077/torc/pull/10), [#11](https://github.com/BlueEye2077/torc/pull/11), [#12](https://github.com/BlueEye2077/torc/pull/12))**<br>
    Promoted `AnalysisResultEntity`, `PartsMetadataDataSource`, `ScanImageStorage`, `ScanResultView`, `ReadyStatusBadge`, and the shared bottom-sheet frame into `core/` (and unified amber outlined buttons into `TorcOutlinedButton`), while `HomeScreen` injects `onClearLibrary` into `SystemTab` as a callback instead of letting `system` import `library`.
    - **Why:** Kept `library` and `system` independent of each other (and of `home` internals) as they grew alongside `home`.

11. **Pre-classification `image_cropper` isolation & onboarding asset downscaling (PRs [#7](https://github.com/BlueEye2077/torc/pull/7), [#15](https://github.com/BlueEye2077/torc/pull/15))**<br>
    Inserted a dark-themed free-form `image_cropper` step (`uCrop` on Android) before TFLite preprocessing and downscaled the 3 onboarding slides from `1600×3267` to `1080×2205` (JPEG quality 80).
    - **Why:** Cropping out cluttered engine-bay backgrounds before the `224×224` resize is meant to improve classification signal-to-noise ratio, while downscaling onboarding slides trimmed `~391 KB` on disk (`-27.6%`) and cut decoded GPU texture memory by `~54%` per slide (`~19.9 MiB` → `~9.1 MiB`) with no visible quality loss.

12. **Fixing Android Light-Mode splash flash and catching generator defects before merge (PRs [#13](https://github.com/BlueEye2077/torc/pull/13), [#14](https://github.com/BlueEye2077/torc/pull/14))**<br>
    Overrode all four Android `styles.xml` variants (`values`, `values-v31`, `values-night`, `values-night-v31`) to use dark `#0E0D0C` `NormalTheme` backgrounds, preserved the splash screen across async init via `FlutterNativeSplash.preserve/remove`, and configured Android adaptive icons with a `6%` foreground inset. Two generator side effects were caught during pre-commit review and discarded before merge: unintended web splash output (`~3.59 MB`) and a `flutter_launcher_icons 0.14.4` rewrite of `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS` in `ios/Runner.xcodeproj/project.pbxproj`.
    - **What broke:** The default Flutter template left `NormalTheme` on `Theme.Light.NoTitleBar`, causing a brief white flash between the dark splash screen and Flutter's first frame on light-mode Android devices, while `flutter_launcher_icons` corrupted an Xcode build setting on generation.

</details>

## AI-Assisted Workflow

- **Mentor Mode & deliberate skill-building:** Used AI to speed up routine scaffolding, atomic PR slicing, and codebase audits while deliberately keeping core architecture decisions and unfamiliar domains hands-on, including completing a 6-lesson deep-dive into Flutter animations before building the scanning reticle and choosing native Dart 3 + raw `sqflite` to compare them firsthand against `freezed` and ORMs.
- **Rules, subagents & MCP tooling:** Enforced layer boundaries and coding conventions through local untracked workspace rules (`GEMINI.md`, `flutter-feature`, `flutter-code-review`), specialized `code-reviewer` and `git-expert` subagents, **Figma MCP** for design tokens, **Dart MCP** (`analyze_files`) for static verification, and **Android ADB MCP** for physical-device release builds.
- **Adversarial edge-case hardening vs. over-engineering:** Used AI deliberately as a reasoning partner to think through low-probability concurrency races (which is why Cubits and repositories carry operation IDs, generation guards, and serialized write queues), while pushing back whenever the agent over-engineered straightforward code and gating every PR on two-pass code reviews.

## Tech Stack

| Category | Technology |
|---|---|
| **Framework & Language** | Flutter (`stable`), Dart (`^3.13.0`) |
| **UI & Design System** | `material_ui`, `flutter_screenutil`, `flutter_svg`, bundled offline fonts (`Inter`, `InterTight`, `JetBrainsMono`) |
| **Architecture** | Feature-First Clean Architecture (`presentation` → `domain` → `data`) |
| **State Management** | `flutter_bloc` (Cubit) + native Dart 3 `sealed` states |
| **Dependency Injection** | `get_it` service locator |
| **On-Device ML & Vision** | `tflite_flutter`, `image` (Isolate preprocessing), `image_picker`, `image_cropper` (`uCrop` on Android) |
| **Local Storage** | `sqflite` (indexed SQLite history), `path_provider` & `path` (sandboxed scan images), `shared_preferences` (onboarding & auto-save flags) |
| **Native Launch & Utilities** | `flutter_native_splash`, `flutter_launcher_icons`, `url_launcher` |
| **CI** | GitHub Actions (`dart format` check [non-blocking], `flutter analyze`, `flutter test` on `dev` & `main`) |

## On-Device ML Pipeline

Torc's classifier (`assets/ml/car_part_classifier.tflite`, **~2.5 MB** / 2,592,840 bytes) was trained via **two-phase transfer learning on MobileNetV2** (ImageNet-pretrained backbone, `224×224×3` input) with `mobilenet_v2.preprocess_input` baked into the Keras graph, followed by `GlobalAveragePooling2D → Dropout(0.3) → Dense(50, softmax)`. Phase 1 trained the classification head with the backbone frozen (`Adam`, `lr = 1e-3`), and Phase 2 unfroze the final 30 MobileNetV2 layers (`Adam`, `lr = 1e-5`); both phases (up to 15 epochs each, batch size 32) used in-graph spatial/color augmentation, `EarlyStopping` (`val_loss`, `patience = 4`), and best-`val_accuracy` checkpointing before exporting via `TFLiteConverter` with **post-training dynamic-range quantization (`tf.lite.Optimize.DEFAULT`)**.

At runtime, `TFLiteDataSource` validates the `[1, 50]` softmax output shape against `assets/ml/labels.txt` on load, feeds `224×224` raw 0-255 `float32` RGB tensors (no Dart-side normalization; `preprocess_input` runs inside the model graph), and ranks the top-3 probabilities (`>= 1%` secondary floor). `ScanRepositoryImpl` joins each candidate against the bundled offline catalog (`assets/ml/parts_metadata.json`, **50 automotive parts across 17 systems**) with zero network requests, skipping missing metadata on secondary candidates rather than aborting a valid top match.

## Known Limitations

- **UI-isolate CPU inference:** `interpreter.run` executes synchronously on the main isolate with default CPU options (only image decode, resize, and `Float32List` packing are offloaded to `Isolate.run`), with no GPU or NNAPI delegate configured.
- **Minimal automated test coverage:** `test/widget_test.dart` currently contains only a `TorcApp` smoke test; unit, Cubit, repository, and widget test suites have not been written yet.
- **No SQLite schema migration path yet:** `TorcDatabase` is pinned to `_databaseVersion = 1` with no `onUpgrade` handler implemented yet.
- **iOS is untested on hardware:** iOS launch assets, non-alpha `AppIcon` catalog, camera/photo usage descriptions, and HTTPS URL query schemes are configured, but builds have only been verified on Android due to developing without a Mac.
- **Debug release signing & placeholder application ID:** `android/app/build.gradle.kts` currently uses `com.example.torc` and signs `release` builds with the debug signing config, with no Play Store keystore or custom `proguard-rules.pro` file yet (though R8 `--release` builds have been verified end-to-end on physical Android hardware).
- **Closed-set 50-part classification & English-only UI:** Matches below 60% are routed to a Low Confidence top-3 candidate view, but raw softmax scores can still be overconfident on out-of-distribution objects (no dedicated background/unknown class or temperature scaling yet). User-facing copy is centralized in `AppStrings` without localization delegates or ARB files.

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

---

<div align="center">
  <p><strong>Built by Ahmed Badawy</strong></p>
  <p>
    <a href="https://ahmedbadawy.vercel.app" target="_blank" rel="noopener noreferrer">
      <img src="https://img.shields.io/badge/Portfolio-ahmedbadawy.vercel.app-D97B3F?style=for-the-badge&labelColor=0E0D0C&logo=vercel&logoColor=D97B3F" alt="Portfolio" height="30" />
    </a>
    &nbsp;
    <a href="https://www.linkedin.com/in/ahmedbadawyx77/" target="_blank" rel="noopener noreferrer">
      <img src="https://img.shields.io/badge/LinkedIn-Ahmed_Badawy-0A66C2?style=for-the-badge&labelColor=0E0D0C" alt="LinkedIn" height="30" />
    </a>
    &nbsp;
    <a href="https://github.com/BlueEye2077" target="_blank" rel="noopener noreferrer">
      <img src="https://img.shields.io/badge/GitHub-BlueEye2077-2A2724?style=for-the-badge&labelColor=0E0D0C&logo=github&logoColor=F2EDE7" alt="GitHub" height="30" />
    </a>
  </p>
</div>
