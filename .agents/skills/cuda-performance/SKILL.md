---
name: cuda-performance
description: Diagnose CUDA kernel bottlenecks, evaluate inline PTX and SASS optimizations, or explain GPU performance results with evidence. Use for CUDA profiling, FFT or GEMM optimization, DeepSeek-style scheduling and data movement, and interactive HTML explanations of GPU tradeoffs.
---

# CUDA performance analysis

Match the requested deliverable. For an explanation, use existing evidence and identify what still needs measurement. For an implementation, preserve the workload contract and follow the target project's build, GPU access, and benchmark instructions.

## Establish the comparison

- Identify GPU and compute capability, compiler and flags, source revision, precision, shape, batch, layout, normalization, and the work inside the timed interval. Label missing information.
- Preserve the selected precision throughout the computation, including twiddles, intermediate storage and accumulation. Treat any lower-precision experiment as a separate comparison requiring user agreement.
- Compare like workloads. For FFT convolution, compare the entire forward transform, spectral product and normalized inverse. To isolate fusion, hold the algorithm and implementation constant across split and fused versions. Changing libraries at the same time measures the combined effect.
- Check finite outputs, maximum absolute error and relative L2 against an independent reference before ranking candidates. For a zero reference norm, report absolute error. Recheck rounding when contracting multiply-adds.
- For measurements, warm up, use CUDA events on the execution stream and synchronize the stop event. Account for other streams with explicit dependencies. Separate setup and JIT unless measuring end-to-end latency. Keep raw samples, compare medians and repeat close results with varied run order.
- Compute speedup as baseline time divided by candidate time. Latency reduction is one minus candidate time divided by baseline time. Keep kernel, pipeline and end-to-end claims separate.

## Diagnose before changing assembly

Use timings to identify a gap. Use Nsight Compute counters and controlled variants to test its cause. Profile representative shapes separately from timing runs.

| Evidence to check | Experiment |
| --- | --- |
| High DRAM throughput or excess sectors per request | Check alignment and coalescing. Compare vectorized accesses or a fused pass. Distinguish logical payload from measured DRAM bytes. |
| Shared-memory conflicts or barrier stalls | Compare linear, padded and swizzled layouts with identical arithmetic. Test warp shuffles for warp-local exchanges. |
| Long dependency stalls and few eligible warps | Interleave independent butterflies or accumulators. Check the register and spill cost. |
| High arithmetic pipe utilization | Count instructions and inspect redundant work. Compare precomputed twiddles and compiler-generated FMA. |
| Low active warps or spills | Sweep elements per thread and blocks per SM. Distinguish theoretical occupancy from achieved occupancy. |
| Gaps between kernels or transfers | Inspect a system timeline. Separate launch latency, synchronization, network transfers and GPU memory traffic. |

For a roofline estimate, use a consistent precision and memory level. Bound throughput by the smaller of peak FLOP/s and bandwidth times FLOPs per byte. A low achieved FLOP rate alone cannot identify the bottleneck.

## Evaluate low-level changes

1. Compare ordinary CUDA C++, explicit intrinsics and inline PTX under identical optimization and architecture flags. Check operands, constraints, alignment, synchronization and memory ordering.
2. Inspect the actual machine code with `cuobjdump --dump-sass <binary>` or `nvdisasm <cubin>`. PTX is a virtual instruction set. Different source forms can lower to identical SASS. Check register and local memory use as well as instruction count.
3. Change one factor per experiment. Report regressions and uncertainty alongside wins. Prefer the simpler implementation when generated code and results agree.

When explaining DeepSeek, distinguish [DeepSeek-V3 §3.2.2](https://arxiv.org/html/2412.19437v1#S3.SS2.SSS2) communication kernels and cache interference from [DeepGEMM](https://github.com/deepseek-ai/DeepGEMM) FFMA scheduling in compiled SASS. Verify the applicable release and compiler behavior. An SM allocation is a resource fraction. A shape-specific FP8 GEMM gain cannot establish an FP32 FFT speedup. Use [NVIDIA's inline PTX guide](https://docs.nvidia.com/cuda/inline-ptx-assembly/index.html) for operand rules.

## When a browser explanation is requested

Create a self-contained HTML file at the requested location or a fresh path under `/tmp`. Inline styles, scripts and SVG diagrams. Escape inserted labels, avoid remote runtime dependencies and keep the page usable at phone width. Include a concrete comparison, the supporting evidence and a next experiment. A keyboard-accessible toggle can illustrate sequential versus overlapping work. Label conceptual timelines clearly and keep measured values traceable to a source or local report.

Verify links, units, ratios and interactive states where possible. State any untested browser behavior. Return the absolute path and a copyable `file://` URL.
