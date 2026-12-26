# Terminus — experimental iPhone16,2 / 24A446 port

Upstream: https://github.com/Revealer-team/Terminus (GPL-3.0), public 2026-12-26.
This tree adds a **candidate** `iphone16,2-24A446` target profile in
`sources/krw/target_profile.m` and bundles `kernelcache.iphone16,2-24A446`.

## Status: UNTESTED / experimental

- No runtime validation. `device_profiles/iphone16,2-24a446.json` does not exist upstream.
- Derived fields: see `../TERMINUS-DEEP-DIVE.md` and `term_iphone16,2_24A446.candidate.json`.
- ANE geometry copied from iPad16,1-24B156 (A17 Pro), capabilities modelled on
  non-socket 24A446 profiles. Scratch = zero run 0xfffffff00b4a3000.
- **Risk**: unknown profile can panic/crash the device. Only try on a device you can
  restore, after backup. Not for a daily driver without accepting that risk.

## Build

GitHub Actions `build-terminus-a17pro` (macos-26-intel), artifact
`terminus-a17pro-unsigned-ipa`. Needs Xcode with iOS 27 SDK.

App: `com.0xjohnny.Terminus` (same bundle id as upstream). Tap **RUN TESTS**; logs appear
on screen. Kernelcache is bundled, so KASLR does not need network download.
