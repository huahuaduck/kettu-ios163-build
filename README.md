# Kettu for iOS 16.3

Unofficial compatibility patch for the native [Kettu iOS app](https://github.com/KettuAI/ios), based on [uzxz's iOS 16.4 port at 8203cf6](https://github.com/uzxz/Kettu_ios/tree/8203cf6ec892fd2a60e7694a78fe0b835e23414d). Original software copyright 2026 Amigoer. See LICENSE and LICENSE-EXCEPTION.

Changes on 2026-12-18 lower the iOS deployment target to 16.3, use default sheet and scrolling behavior on 16.3, and conditionally configure WKWebView inspection on 16.4 and later. On iOS 16.3 video uses default safe areas, menus dismiss after selection and the sign-in window uses ASWebAuthenticationSession with the original callback validation. If iOS 16.3 cannot open the authentication sheet, build 2 opens the default browser and accepts the matching authorization callback in Kettu. This build is unsigned. Device behavior on 16.3.1 is unverified.

SwiftTreeSitter uses the original locked revision 08ef81e because the upstream 0.25.0 tag was removed.

## Reproduce on macOS with Xcode 26

Run these commands from this repository. The pinned source and the patch together provide the corresponding modified source. Swift dependencies are specified by the upstream package and lockfiles.

```sh
git clone https://github.com/uzxz/Kettu_ios.git source
cd source
git checkout --detach 8203cf6ec892fd2a60e7694a78fe0b835e23414d
git apply ../ios163.patch
bash ../package.sh
```

The full IPA includes extensions. The sideload variant excludes extensions for signing with a personal team. Push notifications, shared containers and widgets may require matching provisioning and entitlements.
