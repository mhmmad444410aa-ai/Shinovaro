# Reproducing the review build

Use [Godot 4.8 stable](https://github.com/godotengine/godot/releases/tag/4.8-stable), build 6b1d9928d, and the 4.8.stable Android templates. The workflow checks the two release SHA-256 values before extraction. On Linux put templates under ~/.local/share/godot/export_templates/4.8.stable.

Follow [Godot Android export](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html). Configure the Android SDK, Java and a debug-only key in editor settings. CI uses JDK 17. Local template signing used OpenJDK 21.0.13. Install platform 36 revision 2, platform-tools 37.0.3, command-line tools 13114758, build-tools 36.0.0 and 36.1.0. The matching Gradle template specifies Gradle 8.14.5, AGP 8.13.2, Kotlin 2.1.21, NDK 29.0.14206865 and Java 17. Godot sets minimum API 24.

Run from this directory with ANDROID_HOME set.

    godot --headless --import
    godot --headless --fixed-fps 60 --script tests/run.gd
    godot --headless --export-debug Android ../Shinovaro-debug.apk
    bash tools/verify.sh ../Shinovaro-debug.apk
    adb install -r ../Shinovaro-debug.apk

A clean import generates translation files. Repeat the import after CSV generation if initial resource warnings appear. The test save is isolated. tests/capture.gd writes /tmp/shot0.png through shot6.png using the real viewport. Use --resolution 1920x1080 with a display. For scripted footage run godot --fixed-fps 30 --write-movie /tmp/play.avi --script tests/record.gd.

The default export uses official prebuilt templates. For Gradle, enable Gradle Build on a separate preset and run --install-android-build-template with the export command. Do not commit generated Android build directories. The debug workflow has no production signing access. A replacement debug certificate may prevent an in-place update. Keep test data isolated. Never replace the approved release key.

Release gates include device QA, approved branding, asset credits, store compliance, consent and privacy review, secure signing configuration and explicit approval. Provision the existing signing keystore, alias and credentials in protected CI secrets. Do not send credentials in chat.

## Verified Gradle path

Use full Temurin 17.0.21.1 with javac, Android Build Tools 35.0.0 (also required by dataLib) and both 36 versions above. Ensure the JDK trusts the network's approved CA chain. Do not turn off certificate validation. The Gradle APK and Gradle AAB presets mirror the tested standalone configuration.

    godot --headless --install-android-build-template --export-debug "Gradle APK" ../Shinovaro-gradle-debug.apk
    godot --headless --export-debug "Gradle AAB" ../Shinovaro-debug.aab
    bash tools/verify.sh ../Shinovaro-gradle-debug.apk
    jarsigner -verify ../Shinovaro-debug.aab
    java -jar bundletool-all-1.18.3.jar validate --bundle=../Shinovaro-debug.aab

Do not upload these debug builds to stores. CI creates a separate disposable debug key on each run. APK upgrades between different keys are unsupported.

## Resource smoke test

Run `bash tools/check_pack.sh ../Shinovaro-0.3.0.apk` on a trusted local export. The desktop Godot executable reads the actual Android resource pack and the external regression driver. This does not exercise Android framework code, GPU drivers, APK installation or touch hardware.

The three GLBs in assets/rigs are already prepared. To reproduce them from the pinned KayKit revision in ASSET_LICENSES.md, pass its Characters/gltf directory to `python3 tools/rigs.py`. Keep the original licence alongside the derived assets.

## Third-person encounter tests

Run both scripts at fixed simulation rate. The pack checker runs both scripts against the extracted APK resources.

    godot --headless --fixed-fps 60 --script tests/run.gd
    godot --headless --fixed-fps 60 --script tests/pass.gd
    bash tools/check_pack.sh ../Shinovaro-0.4.0.apk

For desktop captures use a display with the Compatibility renderer. The views script places the actors for inspection. Movie runs use scripted input through the level.

    godot --resolution 1920x1080 --fixed-fps 30 -s tests/views.gd
    godot --fixed-fps 30 --write-movie /tmp/pass.avi -s tests/pass.gd -- movie
    godot --fixed-fps 20 --write-movie /tmp/alarm.avi -s tests/pass.gd -- movie alarm
