# Excalibur freeze investigation

## Hardware

Excalibur has a 13th Gen Intel Core i9-13900HX with 24 cores: 8 Performance
cores (P-cores) and 16 Efficient cores (E-cores), for 32 logical CPUs total.
The `intel_idle.max_cstate=1` workaround limits CPU idle states; it does not
disable the E-cores.

## Boot parameter results

| Configuration | Boot kernel parameters | Prevented freezes? | Evidence / status |
| --- | --- | --- | --- |
| Normal boot (`boot.nix`) | `intel_idle.max_cstate=1`, `acpi_backlight=native`, `nvidia-drm.fbdev=1`, `i915.force_probe=a788` | **Yes** | Confirmed working; retain as the fallback. |
| `default-cstates` | `acpi_backlight=native`, `nvidia-drm.fbdev=1`, `i915.force_probe=a788` | **Unknown** | Tested for battery performance; freeze outcome is not recorded. |
| `default-cstates-no-igpu-dc` | `acpi_backlight=native`, `nvidia-drm.fbdev=1`, `i915.force_probe=a788`, `i915.enable_dc=0` | **No** | Operator reported that it still froze. |
| `pcie-aspm-off` | `intel_idle.max_cstate=1`, `acpi_backlight=native`, `nvidia-drm.fbdev=1`, `i915.force_probe=a788`, `pcie_aspm=off` | Not tested | Proposed only; would isolate ASPM while retaining the known-good C-state cap. |
| `default-cstates-pcie-aspm-off` | `acpi_backlight=native`, `nvidia-drm.fbdev=1`, `i915.force_probe=a788`, `pcie_aspm=off` | Not tested | Proposed only; would test whether disabling ASPM permits uncapped CPU idle states. |

## Confirmed working configuration

The normal boot configuration in `boot.nix` is the only configuration so far confirmed to prevent the laptop from freezing. Its relevant kernel parameters are:

```nix
"intel_idle.max_cstate=1"
"acpi_backlight=native"
# "nvidia-drm.modeset=0"
"nvidia-drm.fbdev=1"
"i915.force_probe=a788"
```

The Excalibur machine freezes when `intel_idle.max_cstate=1` is absent from the
boot kernel parameters. Keep this parameter enabled as the current workaround.
When the laptop is unplugged, this workaround also reduces laptop and GPU
performance. A future fix should prevent the CPU freezes without reducing
performance on battery.

## Failed test

`default-cstates-no-igpu-dc` removed `intel_idle.max_cstate=1` and added `i915.enable_dc=0`. The operator reported that it still froze. Disabling Intel iGPU display power states alone is not sufficient to replace the known-good CPU idle restriction.

## Follow-up

Investigate a fix for the CPU freeze that allows the laptop and GPU to retain
their normal performance while running on battery. Until a stable fix is found
and tested, keep `intel_idle.max_cstate=1` enabled. Record freeze behavior,
power source, workload, and laptop/GPU performance for each future experiment.

## Other candidate if ACPI idle also freezes

Two PCIe ASPM variants remain proposals; they are not currently configured as specializations:

- `pcie-aspm-off` disables PCIe link power management while retaining `intel_idle.max_cstate=1`. Use this first to see whether ASPM affects stability independently; it is not a candidate for restoring uncapped battery performance by itself.
- `default-cstates-pcie-aspm-off` also removes the C-state cap. This tests whether disabling ASPM lets the laptop run without the known freeze workaround.

If the ACPI CPUIdle test does not resolve the performance tradeoff, add and test one ASPM variant at a time. Disabling ASPM may increase power use, so measure battery life. Keep that test separate from the ACPI CPUIdle experiment so each result identifies one changed subsystem.

The kernel parameter references are [CPUIdle documentation](https://www.kernel.org/doc/html/latest/admin-guide/pm/cpuidle.html) and [kernel parameters](https://www.kernel.org/doc/html/latest/admin-guide/kernel-parameters.html).
