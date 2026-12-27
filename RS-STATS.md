# RS Stats JSONL exporter

This optional addon captures rendered statistics from the engine's existing overlay. It targets [OpenXRay Android f5d6b2b21](https://github.com/rolipayr15/OpenXray16-Android-Port/tree/f5d6b2b215e44dcbfa9d17fbb73e87fbd1828925), not the Monolith/GAMMA hybrid. No game files, APKs, or private logs are included.

## Apply the addon

Use a fresh, clean checkout of commit `f5d6b2b215e44dcbfa9d17fbb73e87fbd1828925`. Verify the four original files against [the SHA-256 manifest](rs-stats-base-files.sha256) before applying; hashes refer to the committed LF files, not a CRLF-converted checkout. To verify the working files as well, use `git -c core.autocrlf=false clone ...` before checkout and do not reuse a modified tree.

From the engine checkout, replacing the example path with the actual location:

```powershell
git rev-parse HEAD
git status --porcelain
git apply --unidiff-zero --check ../openxray-monolith-arm64/rs-stats-export-additions.patch
git apply --unidiff-zero ../openxray-monolith-arm64/rs-stats-export-additions.patch
```

The patch contains only additions, not unchanged upstream context or removed lines. Because its offsets are pinned, **do not use it on a different revision or modified engine files**, even if Git accepts it.

## Clean build and Mali startup notes

The clean Windows test required three repairs to the pinned base before the addon could be tested:

- **LuaJIT host tool:** the pinned tree references a missing `Externals/LuaJIT-proj/HostBuildTools/buildvm/CMakeLists.txt`. Add the following host target if that file is absent. It builds from the already-present LuaJIT submodule, not a binary download.

  ```cmake
  cmake_minimum_required(VERSION 3.22)
  project(buildvm C)
  separate_arguments(HOST_ACFLAGS)
  separate_arguments(HOST_ALDFLAGS)
  add_executable(buildvm
      "${LUAJIT_DIR}/host/buildvm.c"
      "${LUAJIT_DIR}/host/buildvm_asm.c"
      "${LUAJIT_DIR}/host/buildvm_fold.c"
      "${LUAJIT_DIR}/host/buildvm_lib.c"
      "${LUAJIT_DIR}/host/buildvm_peobj.c")
  get_filename_component(BUILDVM_ARCH_DIR "${BUILDVM_ARCH}" DIRECTORY)
  target_include_directories(buildvm PRIVATE "${LUAJIT_DIR}" "${BUILDVM_ARCH_DIR}")
  target_compile_options(buildvm PRIVATE ${HOST_ACFLAGS})
  target_link_options(buildvm PRIVATE ${HOST_ALDFLAGS})
  ```

- **Host compiler:** the MSVC fallback expects Visual Studio 2022. On the VS2026 test machine the fallback in `Externals/LuaJIT-proj/CMakeLists.txt` was changed to use VS2026's bundled CMake and the `Visual Studio 18 2026` generator for both host tools. Use a fresh build directory after changing the generator. VS2022 itself was not tested here.
- **Renderer call sites:** the pinned `SubmitWorldMesh` signature takes `worldRotation` immediately before the texture. Update the three calls in `AndroidVulkanRenderDevice.cpp`: pass the row-major upper-left 3x3 of the static transform, use `nullptr` for grass (identity), and populate and pass the dynamic draw's existing 9-float rotation field from its transform. Do not shift the texture/material arguments.
- **UI pipeline on Mali:** the render subpass has a depth attachment even though the UI does not test or write depth. Before creating the UI graphics pipeline in `AndroidVulkanBootstrap.cpp`, provide a valid disabled depth/stencil state:

  ```cpp
  VkPipelineDepthStencilStateCreateInfo uiDepth{
      VK_STRUCTURE_TYPE_PIPELINE_DEPTH_STENCIL_STATE_CREATE_INFO};
  pipelineInfo.pDepthStencilState = &uiDepth;
  ```

Then use the [repository build helper](Build-Android.ps1) with the pinned Android toolchain. Treat these notes as required integration steps, not an automated patch for every renderer revision.

## Use and verify

- Engine console: `rs_stats_capture on` starts sampling once per second; `rs_stats_capture off` stops and exports. `rs_stats_export` saves available samples. With the overlay enabled, it can also request one snapshot when no samples are buffered.
- The exporter writes JSONL under the engine's `$logs$` alias. Ending a capture does not hide the overlay; use `rs_stats off` for that. On touch-only Android without a console input method, this addon does not provide a launcher button or automatic capture.
- [Formatter test](rs-stats-formatter-test.cpp): compile as C++17 with the patched checkout's `src/xrEngine` on the include path. Nine assertions passed on Windows; ARM64/API 26 syntax also passed.
- A separate instrumented test APK triggered the same exporter automatically on Poco X8 Pro. SoC startup and output were verified; the final JSONL contained 48 valid samples. Automatic capture code, the test APK, and the reports are not included. This is not a gameplay FPS benchmark.
