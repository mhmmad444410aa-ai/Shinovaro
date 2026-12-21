# 0.4.0 · The mill at night

The new Play route is a short, fixed-camera third-person mission. The character uses articulated meshes driven by joint directions. The title screen uses an illustration. The playable scene is less detailed than the concept art. The distant mountain landscape is a backdrop. The mill approach, ladder, raised path, actors and bridge use game geometry.

## Local debug packages

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| Shinovaro-0.4.0.apk | 66724559 | 9b59096ff0cab0624fc991ecb64615bfdcb1df641d456e7740f41162e6591514 |
| Shinovaro-0.4.0.aab | 66615256 | 888a563428f6b73d8cc2f826bb4fe34c756d9872eeb584ef2d9124fbe27e1069 |

Both manifests report com.mhmmad.shinovaro, version 0.4.0 (4), minimum API 24 and target API 36. Neither reports uses-permission. Both have the same local self-signed debug certificate as 0.3.0. Its SHA-256 fingerprint is 0062f4c48d531e473f42cb6bb0cd6d091b1d2b6a87eb73f15e8ac7c4b9f31314. CI uses a separate temporary key.

The APK passed signature v2/v3 verification, zipalign and checks for both ARM ABIs and 16 KiB arm64 ELF alignment. Gradle completed the AAB build and Godot reported an editor settings error on ADB shutdown. bundletool 1.18.3 validated the resulting file. jarsigner verified it with the expected self-signed key warning.

## Gameplay coverage

The desktop Godot 4.8 executable ran the two GDScript drivers against the extracted Android resource packs. Each pack has 55 asset paths. The serialized scenes and pack indexes differ between exports. Scripted inputs at 60 Hz reproduced both courier outcomes. The first path uses the left reeds to bypass the sentry. The second path triggers detection and deliberately waits to let the courier escape. This measures repeatable gameplay logic and resource loading.

```
PASS translation en_GB
PASS translation ar
PASS translation pt_BR
PASS translation ru
PASS translation tr
PASS translation zh_CN
PASS multi-touch walk jump cut
PASS pause releases touch
PASS leaving range during wind-up evades the strike
PASS bridge stays closed while lowering
PASS bridge becomes traversable on landing
PASS wind-up causes no instant damage
PASS charged hit
PASS ordinary guard
PASS parry
PASS perfect dodge
PASS punish heavy repetition stage 1
PASS punish heavy repetition stage 3
PASS focus burst
PASS stage 1 won (28.05994, -0.039184, 0.0) hp=100
PASS stage 2 won (25.07847, -0.039184, 0.0) hp=100
PASS stage 3 won (4.896666, -0.039349, 0.0) hp=58
PASS once-only rewards
PASS backup recovery
PASS v1 import and negative clamp
PASS push stick up to advance
PASS drag stick left into reeds
PASS suspend clears 3D stick
PASS return to menu from pass
PASS sentry detection
PASS scaled the mill
PASS courier outcome
PASS bridge duel 933 won (38.43179, -0.019251, -0.127648)
PASS sentry detection
PASS scaled the mill
PASS courier outcome
PASS bridge duel 1241 won (39.01767, -0.022046, -0.108693)
```

## Open checks

No physical device or Android emulator test, installation, system upgrade, tactile response, battery, frame pacing or memory pressure measurements. The tests simulate input. Recordings use a software renderer and offline capture. The artwork target, menu animation, camera occlusion, edge cases in automatic traversal and precision of strike contacts still need review. The UI has no live advertising or production credentials. No release or store submission.

[Hosted Android validation](https://github.com/mhmmad444410aa-ai/Shinovaro/actions/runs/50859726775) passed on ccc40d3. All 37 local checks passed separately on both packs. The review movie combines two routes recorded at 30 and 20 fps and cuts the wait for the messenger in the second run. The four stills in store_assets/pass use scripted camera positions.

# 0.3.0 · Moon pass

Godot 4.8 stable Linux, 60 Hz fixed simulation. The results from source and from the Android resource pack matched. The external test driver loaded assets.sparsepck from the local APK using the desktop binary. The stage driver reads enemy positions and inputs movement, jumps and attacks. It does not replace player trials. Tests using specially arranged positions are separate from the full completions.

```
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org

PASS translation en_GB
PASS translation ar
PASS translation pt_BR
PASS translation ru
PASS translation tr
PASS translation zh_CN
PASS multi-touch walk jump cut
PASS pause releases touch
PASS leaving range during wind-up evades the strike
PASS bridge stays closed while lowering
PASS bridge becomes traversable on landing
PASS wind-up causes no instant damage
PASS charged hit
PASS ordinary guard
PASS parry
PASS perfect dodge
PASS punish heavy repetition stage 1
PASS punish heavy repetition stage 3
PASS focus burst
PASS stage 1 won (28.05994, -0.039184, 0.0) hp=100
PASS stage 2 won (25.07847, -0.039184, 0.0) hp=100
PASS stage 3 won (4.896666, -0.039349, 0.0) hp=58
PASS once-only rewards
PASS backup recovery
PASS v1 import and negative clamp

Signer #1 certificate SHA-256 digest: 0062f4c48d531e473f42cb6bb0cd6d091b1d2b6a87eb73f15e8ac7c4b9f31314
package: name='com.mhmmad.shinovaro' versionCode='3' versionName='0.3.0' platformBuildVersionName='16' platformBuildVersionCode='36' compileSdkVersion='36' compileSdkVersionCodename='16'
sdkVersion:'24'
targetSdkVersion:'36'
3f649c261f9ccc4606a5598dbac9deda7a85fcf5ceeb360f8e691021921bd3e3  /workspace/shared/downloads/Shinovaro-0.3.0.apk
64950275 bytes
```

APK v2/v3, zipalign, both ARM libraries and 16 KiB ELF alignment of arm64 LOAD segments passed. Gradle debug AAB passed bundletool 1.18.3 validation and jarsigner with self-signed debug credentials. AAB size 64838897 bytes, SHA-256 0c2e71e9fe8782fa8eae1d508391f994f8b587fdfaf5e52dac7faaf96bfef673. No permissions reported in either manifest. Both local signatures match the earlier local debug certificate. Godot logged an EditorSettings error on ADB shutdown after Gradle reported build completion.

The attack uses an authored contact time per clip and a directional range and height test at contact. The sword-tip trail follows the skeleton. Further work includes per-bone collision checks, retargeting refinements, environmental detail, balance, responsive layout trials, native language review, hardware installation and sustained frame rate measurement. No device or emulator result is available. The Android debug credentials are unsuitable for store publication.

[GitHub Actions run 50813336077](https://github.com/mhmmad444410aa-ai/Shinovaro/actions/runs/50813336077) passed on c89c791. The review film opens with 2.5 seconds of title artwork followed by 850 frames of in-engine recording at 1280×720. The seven 1920×1080 stills use scripted positions. Neither media set measures device performance.

## Historical tests from previous versions

# 0.2.0 · Dusk gameplay revision

The 21 checks below ran locally in Godot 4.8 headless at a fixed 60 Hz. All three stages were completed by the input driver, which now alternates heavy and light strikes. Separate regression cases check for guard retaliation against repeated uncharged heavy attacks. These checks do not measure enjoyment, real-world latency or mobile frame rate.

```
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org

PASS translation en_GB
PASS translation ar
PASS translation pt_BR
PASS translation ru
PASS translation tr
PASS translation zh_CN
PASS multi-touch walk jump cut
PASS pause releases touch
PASS charged hit
PASS ordinary guard
PASS parry
PASS perfect dodge
PASS punish heavy repetition stage 1
PASS punish heavy repetition stage 3
PASS focus burst
PASS stage 1 won (22.06835, -0.039175, 0.0) hp=100
PASS stage 2 won (25.07012, -0.039188, 0.0) hp=100
PASS stage 3 won (4.493337, -0.040262, 0.0) hp=58
PASS once-only rewards
PASS backup recovery
PASS v1 import and negative clamp

Signer #1 certificate SHA-256 digest: 0062f4c48d531e473f42cb6bb0cd6d091b1d2b6a87eb73f15e8ac7c4b9f31314
package: name='com.mhmmad.shinovaro' versionCode='2' versionName='0.2.0' platformBuildVersionName='16' platformBuildVersionCode='36' compileSdkVersion='36' compileSdkVersionCodename='16'
sdkVersion:'24'
targetSdkVersion:'36'
62e42fd60f45ccc8dcbc0ffabb2b68ef5b380cfb7f1cb471e5c89401a8019fb6  ../shared/downloads/Shinovaro-0.2.0.apk
62130716 bytes
```

The Android debug APK passed signature verification, APK alignment, ARM ABI presence and arm64 segment alignment checks. The local debug certificate matches the previous local build. Installation and upgrade on a real phone remain untested. Store screenshots are scripted positions in the Linux Godot renderer. Art uses procedural joint transforms, pending a full skinning and animation pass. Static structures are batched, while character and wheel draw calls still need profiling on mobile.

[Hosted Android checks](https://github.com/mhmmad444410aa-ai/Shinovaro/actions/runs/50787663155) passed for the 0.2.0 gameplay commit. The local Gradle debug AAB passed bundletool 1.18.3 validation and jarsigner verification with the same debug certificate. Godot logged a shutdown_adb_on_exit settings error after build completion. The AAB is 62057299 bytes with SHA-256 dc9bb04f922382dfdc6aee99066203478c449c29f254c0591e470846e8960f15. The 30.8 second review film contains four seconds of title artwork and 804 frames of scripted Godot gameplay recorded offline at 1280×720.

## Historical evidence for 0.1.0

All results and issues below refer to the previous build.

# Internal review · 2026-12-21 UTC

## Results

Godot 4.8 stable Linux x86_64, headless at fixed 60 Hz. The stage driver uses normal movement and attack inputs and inspects nearby enemies. It runs each encounter from the spawn point without changing health, damage or enemy positions. Separate unit cases set controlled conditions. The simulated multi-touch events are delivered across successive physics frames and held together.

```
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org

PASS translation en_GB
PASS translation ar
PASS translation pt_BR
PASS translation ru
PASS translation tr
PASS translation zh_CN
PASS multi-touch walk jump cut
PASS pause releases touch
PASS charged hit
PASS ordinary guard
PASS parry
PASS perfect dodge
PASS focus burst
PASS stage 1 won (22.01167, 0.000799, 0.0) hp=90
PASS stage 2 won (25.04347, 0.00082, 0.0) hp=100
PASS stage 3 won (3.701664, 0.000838, 0.0) hp=58
PASS once-only rewards
PASS backup recovery
PASS v1 import and negative clamp
```

First runs exposed JSON numeric type mismatches during recovery and lost heavy inputs after a change to buffering. Both were corrected and the suite rerun. The automated player can win with repeated heavy attacks. Combat balance needs human trials and a stronger incentive to vary moves.

## Android template export

Official 4.8 stable prebuilt template. APK v2 and v3 verification passed, zipalign -c -P 16 4 passed. Both ARM ABIs include libc++_shared and libgodot_android. All checked arm64 LOAD segments have 0x4000 alignment. No uses-permission line reported by aapt. No ad, analytics or Google Services plugin added. These static checks do not establish installation, memory page behaviour or runtime performance.

```
Signer #1 certificate SHA-256 digest: 0062f4c48d531e473f42cb6bb0cd6d091b1d2b6a87eb73f15e8ac7c4b9f31314
package: name='com.mhmmad.shinovaro' versionCode='1' versionName='0.1.0' platformBuildVersionName='16' platformBuildVersionCode='36' compileSdkVersion='36' compileSdkVersionCodename='16'
sdkVersion:'24'
targetSdkVersion:'36'
3651ac492bbdb918cb78a35beca2a38cb7bfc84d0d6a719c417f927a5134d2f5  ../shared/downloads/Shinovaro-debug.apk
60217694 bytes
```

## Rendering and exclusions

Six 1920×1080 Godot desktop captures in store_assets include menu views in English, Arabic and Chinese plus three scripted gameplay positions. Rendered using Mesa llvmpipe, OpenGL Compatibility. The review movie uses a two-second title card followed by the 874 frames recorded in Godot at 1280×720, 30 fps with effects. Recording took 104 s on the software renderer. This is offline capture, not a device benchmark.

ADB reported no attached device. No preinstalled emulator or /dev/kvm. Installation, in-place upgrade, hardware touch, system interruption handling, audio latency, thermal load, ANR, RAM and sustained 30/60 fps remain unverified. Text checks establish resource presence. Native-speaker QA, RTL layout, glyph availability across devices, safe areas, unusual aspect ratios and long text require review.

## Open review gates

* Early procedural art and joint transforms. No production skeletal rig, AnimationTree, full cinematics, environmental audio or asset optimisation pass.
* Directional distance and height checks approximate hits. No complete hurtbox authoring, wall moves, stealth finishers, arsenal, skill tree, modes or final AI coordination. Input timings are provisional.
* Three stages, four enemy profiles and one two-phase captain. Expansion to 15 and 60 awaits review. Missing features are omitted from menus.
* No live ads, account credentials, release signing, published privacy notice or store release. The proposed Pages URL returned HTTP 404. docs/index.html is an unpublished draft awaiting verified contact and effective date. No production privacy link is displayed.
* A production build needs a new asset and permission audit, verified SDK notices, content rating and store policy review.

## Gradle follow-up

The local Gradle build succeeded with Temurin 17.0.21.1 after supplying a full JDK, Build Tools 35.0.0 for dataLib, proxy settings and the system Java trust store. Godot logged an EditorSettings lookup error for shutdown_adb_on_exit after reporting build completion. Both outputs were independently inspected. Neither was installed.

| Debug file | Bytes | SHA-256 |
| --- | ---: | --- |
| Shinovaro-gradle-debug.apk | 153142268 | d6b282581a03a9afe025e58d86cea6824c42cd92acdb83fdcb3eaa8d7ade7aff |
| Shinovaro-debug.aab | 60144429 | 9b92a8a1264eada7f2009ff3e03346636c45565840276367127cc03c2df461f9 |

Both use the same AndroidDebug certificate as the prebuilt template APK. The Gradle APK passed tools/verify.sh. bundletool 1.18.3 validate passed. Manifest dump confirmed com.mhmmad.shinovaro, 0.1.0 (1), API 24–36 and no uses-permission declarations. jarsigner verified the AAB with expected warnings about the self-signed, untimestamped debug certificate.

The first GitHub runs revealed missing sdkmanager, a retired tools package and a missing template directory. The workflow now provisions each explicitly or skips the retired package. Check the latest Actions run for hosted results.

[Hosted Android validation 50786044267](https://github.com/mhmmad444410aa-ai/Shinovaro/actions/runs/50786044267) passed at commit 1229e50 including import, headless checks, debug template export, APK inspection and artifact upload. Hosted debug signing is ephemeral. File hashes in this report refer to the local downloads.
