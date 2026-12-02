# FPGA implementation (Part III): Melissa Pereira, 2025112001

Board: Real Digital Boolean, Spartan-7 XC7S50, part `xc7s50csga324-1`, 100 MHz clock.

| File / folder | Content |
|---|---|
| `CLA4_Boolean.zip` | Vivado sources of Part I (top `cla4_top`): `src/` (9 files) and `constr/cla4_boolean.xdc` |
| `SIMD_Boolean.zip` | Vivado sources of Part II (top `simd_top`): `src/` (9 files) and `constr/simd_boolean.xdc` |
| `bitstreams/cla4_top.bit`, `bitstreams/simd_top.bit` | the bitstreams generated in Vivado and programmed onto the board |
| `vivado_results/` | implementation summaries (DRC, timing, utilisation, power), implemented schematics and device views |
| `board_photos/` | photos of the board (switch tests on the displays) and of the oscilloscope captures (IMG_9277 to IMG_9300) |

Rebuild: new RTL project, add the 9 files of `src/` as design sources and the `.xdc` as constraints, set the top (`cla4_top` or `simd_top`), generate the bitstream and program it over the PROG UART port.

Controls: SW = A and B, BTN1 held = Cin, BTN2 toggles SIMD_MODE (`simd_top`), BTN3 = demo mode (counter steps through input combinations, on-chip checker, RGB LED green = all correct), BTN0 = reset. Test points on the servo headers: S0 strobe, S1 A[0], S2 SUM[0], S3 carry out.

Results (Vivado, post-implementation): `cla4_top` WNS 6.107 ns, 0.109 W, LUT 1 %, FF 1 %, IO 28 %; `simd_top` WNS 5.116 ns, 0.14 W, LUT 1 %, FF 1 %, IO 32 %. No DRC violations.
