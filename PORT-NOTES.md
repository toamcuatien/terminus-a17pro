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

## Built candidate (26/12/2026)

- Release: https://github.com/toamcuatien/terminus-a17pro/releases/tag/v0.1-candidate-iphone16,2-24A446
- Local: Terminus-a17pro-unsigned.ipa (25,105,041 B)
- SHA-256: e4ce4dd08e4b7f1a566e1612b044ed3543d832104a5b8f37628b7234aa2e58a3
- arm64e, bundle com.0xjohnny.Terminus, minOS 27.0; includes kernelcache.iphone16,2-24A446 + 7 .hwx templates.
- Build patch for Xcode 26.5 SDK: raw vm_statistics64 buffer 0x1a0 / count 0x68 (27.x kernel) instead of old SDK struct 0xf8/62.


## v0.2 — full + KASLR-only (26/12/2026)

- Release: https://github.com/toamcuatien/terminus-a17pro/releases/tag/v0.2-candidate-iphone16,2-24A446
- Terminus-KASLRonly-unsigned.ipa — SHA-256 `1cff58f29d363c307aab2817de2e13b4444fd3f68f36e3f7c142f222b78db4a4` (25.104.927 B). Biến thể này bật sẵn `kaslrOnly=YES`: chỉ chạy freed-page KASLR resolver rồi dừng (`KASLR ONLY PASS`), **không chạm ANE** → test an toàn hơn cho profile địa chỉ.
- Terminus-a17pro-unsigned.ipa — SHA-256 `df621de3ef52ff36d78f430e1505ee42fe984129fbecd479f209895a5be63ec8` (25.105.041 B) — full (KASLR + ANE KRW), rủi ro hơn.
- Cả hai đều arm64e, bundle com.0xjohnny.Terminus, minOS 27.0, có kernelcache.iphone16,2-24A446.
- Gợi ý: chạy KASLR-only trước; nếu PASS (log `KASLR ONLY PASS slide=… base=…`) mới cân nhắc full.


## v0.3 — geometry theo iPhone19,2-24A446 (26/12/2026)

- Release: https://github.com/toamcuatien/terminus-a17pro/releases/tag/v0.3-candidate-iphone16,2-24A446
- Terminus-full-v0.3.ipa — SHA-256 `18cc0e7baf52c9d429329df5389d4e708f4440217b9fbd20199d8ba643bffe52` (25.105.047 B)
- Terminus-KASLRonly-v0.3.ipa — SHA-256 `ad4f9a1d38548c5dec6fa53d3db8842dec6655914492449afd2e2ed880deb191` (25.104.936 B)
- Thay đổi geometry: readSink 237/238, write 93/94, hwxCPUSubtype 11, zeroTemplate zero_h18, zeroMapCount 2, readPostObjectLinkOffset 0x2710.
- Căn cứ: read consumer iPhone16,2 giống iPhone19,2 99.2% (256 insn, frame 0xf0, đọc [x19,#0x2710]/[x19,#0x2718]); write consumer giống hệt (frame 0x1f0, mov x24,x1).


## v0.4 — hwxCPUSubtype=7 (A17 Pro/H16) (26/12/2026)

- Release: https://github.com/toamcuatien/terminus-a17pro/releases/tag/v0.4-candidate-iphone16,2-24A446
- Terminus-full-v0.4.ipa — SHA-256 `51bd29c8d4f0b27d864d7b22cdc012f69b203b5769d4ef9c025aec7d485887f9`
- Terminus-KASLRonly-v0.4.ipa — SHA-256 `ea398f0566b13d68e686b23bcdd6b808afd17f3c5378bb740657824b5cd73531`
- Căn cứ: bảng HWX generation (coreml_to_ane_hwx): H16=7 (A17 Pro), H18=10 (A19), H18g/H19=11 (A20 Pro) → iPhone16,2 phải dùng 7. Giữ geometry H18 (read 237/238, write 93/94, zero_h18/2, readPost 0x2710) và cho phép retarget zero_h18 subtype 11→7 trong templateNamed.
- v0.3 (hwx 11) và v0.4 (hwx 7) là hai biến thể để thử nếu model-load lỗi.

