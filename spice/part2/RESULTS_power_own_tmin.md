# Part II power at each circuit's own Tmin (full chips, post-layout)

The brief asks for power at each circuit's own f_max. The original runs
(`p2full_pwr_base0.cir`, `p2full_pwr_simd0.cir`) used one common period, 2.3 ns.
The `*_ownTmin.cir` files use each circuit's own Tmin at 50 % duty:
baseline 2291 ps, SIMD mode 0 2178 ps.

Stimulus (same in both): A = FF, B = 00, C0 toggles every cycle (brief's vector).
Average over 10 cycles. Power = 1.8 V x (I(Vdd) core + I(Vfork) clock fork).

| Run | Period | Core (mW) | Fork (mW) | Total (mW) |
|---|---|---|---|---|
| Baseline, common period | 2300 ps | 3.45 | 3.25 | 6.70 |
| SIMD mode 0, common period | 2300 ps | 2.80 | 3.01 | 5.81 (report: 5.82, unrounded) |
| Baseline, own Tmin | 2291 ps | 3.46 | 3.26 | 6.72 |
| SIMD mode 0, own Tmin | 2178 ps | 2.95 | 3.18 | 6.13 |

Penalty of SIMD mode 0 against the baseline:

- common period: power -13.1 %, EDP +2.1 %
- own Tmin (brief's definition): power -8.9 %, EDP +7.0 % (tpd to S7: 886 ps vs 960 ps)

Note: the EDP uses tpd to S7 from the delay runs (`p2full_dly_*`). Those runs were not repeated.
The own-Tmin power runs were not separately checked for output values; Tmin was established with the check netlists (`p2full_chk_*`).
