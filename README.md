# libwebrtc-builder

[![libwebrtc](https://img.shields.io/github/v/release/mazupo/libwebrtc-builder?label=libwebrtc%20branch)](https://github.com/mazupo/libwebrtc-builder/releases)

This repository provides an automated way to build the native WebRTC library for ARM64 Linux and x86-64 Windows using GitHub Actions. The primary purpose of this build is to support the [pi-webrtc](https://github.com/mazupo/pi-webrtc) project.

## Release Artifacts

A release contains one archive per platform. Windows archives are built on demand, so not every release has one.

- **libwebrtc-arm64.tar.gz**
  - WebRTC header files (`include/*.h`)
  - WebRTC static library (`lib/libwebrtc.a`)
  - License of this repository (`LICENSE`)
  - Third-party notices (`NOTICE`)
- **libwebrtc-windows-x64.tar.gz**
  - The same contents, with the static library as `lib/webrtc.lib`

You can download the latest release from the [Releases](https://github.com/mazupo/libwebrtc-builder/releases) page.

## Usage

To use the compiled WebRTC library in your ARM64 project, download the `libwebrtc-arm64.tar.gz` file and extract it:

```sh
tar -xzf libwebrtc-arm64.tar.gz -C /your/destination/path
```

Include the extracted headers and link the static library in your project.

### Windows

Windows 10 and later include `tar`, so the same command works for `libwebrtc-windows-x64.tar.gz`. Projects that link `webrtc.lib` need:

- Visual Studio 2022 or newer. The library is built with the VS 2022 toolset and the MSVC standard library.
- The static release runtime (`/MT`), e.g. `CMAKE_MSVC_RUNTIME_LIBRARY=MultiThreaded` in CMake. This also applies to the other libraries you link, e.g. the `x64-windows-static` triplet in vcpkg.
- The defines `WEBRTC_WIN`, `NOMINMAX` and `WIN32_LEAN_AND_MEAN`.
- FFmpeg (`avcodec`, `avutil`) for the H.264 decoder, as on Linux. Its major version must match the one in `third_party/ffmpeg` of the WebRTC branch.
- These system libraries: `advapi32 amstrmid bcrypt crypt32 d3d11 dmoguids dwmapi dxgi iphlpapi msdmo ole32 oleaut32 secur32 shcore strmiids user32 winmm wmcodecdspuuid ws2_32`

## Build Process

The build process leverages a custom GitHub Actions workflow to compile WebRTC from the official source: [WebRTC Source](https://webrtc.googlesource.com/src).

### Build Configuration

The ARM64 build is configured with the following parameters:

```sh
gn gen out/Release --args="
    target_os=\"linux\"
    target_cpu=\"arm64\"
    is_debug=false
    rtc_include_tests=false
    rtc_use_x11=false
    rtc_use_h264=true
    rtc_use_pipewire=false
    use_rtti=true
    use_glib=false
    use_custom_libcxx=false
    rtc_build_tools=false
    rtc_build_examples=false
    is_component_build=false
    is_component_ffmpeg=true
    clang_use_chrome_plugins=false
"
```

`rtc_use_h264` brings in OpenH264 and the FFmpeg-based H.264 decoder. `is_component_ffmpeg` builds FFmpeg as a separate shared library, so it is not part of `libwebrtc.a`.

The Windows build uses the same parameters with `target_os="win"`, `target_cpu="x64"` and `symbol_level=0`, without the Linux-only ones.

### Patches

Before the build, every script in [`patches/`](patches) runs in the WebRTC checkout (`webrtc/src`), in alphabetical order. To drop a patch once it is no longer needed, delete its script; the workflow does not need to change.

## Version Management

WebRTC versions follow the branches listed on [Chromium Dash](https://chromiumdash.appspot.com/branches).

The build workflow runs automatically. It reads the branched milestones from Chromium Dash and picks the **second newest** WebRTC branch (the newest one is usually being stabilized).

Scheduled and tag builds produce the ARM64 archive only. To build for Windows, run the workflow manually with `platform` set to `windows-x64` and `webrtc_branch` set to the branch, e.g. `7727`. Runs on `main` add the archive to that branch's release; runs on any other branch only upload it as a workflow artifact, which is kept for one day.

## License

The build scripts in this repository are licensed under the [Apache License 2.0](LICENSE).

The release packages contain WebRTC and the third-party libraries compiled into the library, each under its own license. See [NOTICE](NOTICE).

