# Build notes — Mi5G Score (Flutter)

Recorded 2026-12-03, after the build broke and took four layers to fix.
Keep this short and factual; update it when a version floor moves.

## What actually works here

| Piece | Version | Note |
|---|---|---|
| Flutter | 3.50.1 (`/home/user/sdk/flutter350`) | The installed Flutter refused: its Gradle floor is above the wrapper's. |
| JDK | 21 | JDK 17 builds the app but `lint` crashes inside the plugin classloader. JDK 21 fixes it. |
| Gradle | 9.5 (`android/gradle/wrapper`) | The Flutter 3.50 floor is 9.3.1. |
| AGP | 9.3.1 (`android/settings.gradle.kts`) | 8.11.1 is below the floor. |
| compileSdk | 36 | `platforms;android-36` must be installed; 35 and 37 alone are not enough. |
| Gradle heap | 1500m (`android/gradle.properties`) | 2g gets the daemon OOM-killed on an 8 GB box. |

## AGP 9 breaks two things from AGP 8

1. The legacy `kotlin-android` plugin and `kotlinOptions {}` are gone. AGP 9 has
   Kotlin built in; use `kotlin { compilerOptions { jvmTarget = JVM_11 } }`.
2. The migrator writes `android.builtInKotlin=false` and `android.newDsl=false`
   into `gradle.properties`. Both must be removed, or the old DSL paths return.

## Signing

`android/app/build.gradle.kts` creates the release signing config only when
`android/key.properties` exists, and otherwise signs with the debug key. Before
2.4.0 the missing file crashed the build on a null cast.

2.3.0 was published unsigned-for-release (debug key), so 2.4.0 cannot install
over it: uninstall the old app once, then updates work normally.

## Traps

- Golden tests write failures to `test/golden/failures/` (gitignored). After a
  deliberate UI change, regenerate goldens; otherwise `flutter test` fails on
  every run and the real failures hide among them.
- `flutter analyze` reports deprecation *infos* from Flutter 3.50 itself
  (`material.dart` → `material_ui`). Zero errors and zero warnings is the bar.
- Release builds are obfuscated; keep `build/app/outputs/symbols` to read a
  crash stack later.
