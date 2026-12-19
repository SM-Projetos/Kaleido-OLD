These are workload reductions intended to preserve the visual concept and audio response while lowering per-frame CPU/Canvas cost. No FPS benchmark or visual equivalence claim has been made; build, automated tests, and manual playback validation remain necessary.


## Third pass — make motion visibly active

The user reported that the three effects still looked nearly static after workload reductions. Code inspection found low phase increments and very slow particle travel, independently of render throughput. This pass increases animation phase rates for Organic Flow (0.035 to 0.11 per 33 ms tick), Liquid Pulse (0.025 to 0.085), and Particle Ribbons (0.012 to 0.06), and raises particle travel speed from 0.055 + energy × 0.10 to 0.12 + energy × 0.25. This targets perceived motion without increasing geometry or particle counts. Actual frame rate, audio responsiveness, and visual quality still require local testing; this is not an FPS benchmark or proof of a rendering bottleneck.
