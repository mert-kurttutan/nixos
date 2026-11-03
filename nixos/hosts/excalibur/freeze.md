# Excalibur freeze investigation

## Boot parameter results

| Configuration | Boot kernel parameters | Prevented freezes? | Evidence / status |
| --- | --- | --- | --- |
| Normal boot (`boot.nix`) | `intel_idle.max_cstate=1`, `acpi_backlight=native`, `nvidia-drm.fbdev=1`, `i915.force_probe=a788` | **Yes** | Confirmed working; retain as the fallback. |
| `default-cstates` | `acpi_backlight=native`, `nvidia-drm.fbdev=1`, `i915.force_probe=a788` | **Unknown** | Tested for battery performance; freeze outcome is not recorded. |
| `default-cstates-no-igpu-dc` | `acpi_backlight=native`, `nvidia-drm.fbdev=1`, `i915.force_probe=a788`, `i915.enable_dc=0` | **No** | Operator reported that it still froze. |
| `acpi-cpu-idle` | `acpi_backlight=native`, `nvidia-drm.fbdev=1`, `i915.force_probe=a788`, `intel_idle.max_cstate=0` | Not tested | Available as a test specialization; intended to let `acpi_idle` provide idle states. |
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

Keep this as the fallback while testing alternatives.

## Failed test

`default-cstates-no-igpu-dc` removed `intel_idle.max_cstate=1` and added `i915.enable_dc=0`. The operator reported that it still froze. Disabling Intel iGPU display power states alone is not sufficient to replace the known-good CPU idle restriction.

## ACPI CPUIdle test

`boot.nix` now defines an `acpi-cpu-idle` specialization. It replaces only `intel_idle.max_cstate=1` with `intel_idle.max_cstate=0`, preserving the other active kernel parameters. The normal boot remains the fallback.

Linux kernel documentation says `intel_idle.max_cstate=0` disables the `intel_idle` driver and allows `acpi_idle` to be used. This tests a different CPUIdle driver while leaving its available states to ACPI, rather than imposing a `max_cstate=1` cap. Verify the active driver after boot under `/sys/devices/system/cpu/cpuidle/current_driver`, then test the conditions that previously caused the freeze. If it remains stable, compare battery performance. Revert to the normal boot immediately if it freezes.

After rebuilding the configuration, test `acpi-cpu-idle` by itself. Record whether it freezes, the active CPUIdle driver, power source, workload, and battery performance. Compare against normal boot under similar conditions. Do not combine this with a GPU-mode change during the test.

## Other candidate if ACPI idle also freezes

Two PCIe ASPM variants remain proposals; they are not currently configured as specializations:

- `pcie-aspm-off` disables PCIe link power management while retaining `intel_idle.max_cstate=1`. Use this first to see whether ASPM affects stability independently; it is not a candidate for restoring uncapped battery performance by itself.
- `default-cstates-pcie-aspm-off` also removes the C-state cap. This tests whether disabling ASPM lets the laptop run without the known freeze workaround.

If the ACPI CPUIdle test does not resolve the performance tradeoff, add and test one ASPM variant at a time. Disabling ASPM may increase power use, so measure battery life. Keep that test separate from the ACPI CPUIdle experiment so each result identifies one changed subsystem.

The kernel parameter references are [CPUIdle documentation](https://www.kernel.org/doc/html/latest/admin-guide/pm/cpuidle.html) and [kernel parameters](https://www.kernel.org/doc/html/latest/admin-guide/kernel-parameters.html).
