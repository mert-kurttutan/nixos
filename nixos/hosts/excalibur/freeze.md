# Excalibur freeze investigation

## Boot parameter results

| Configuration | Boot kernel parameters | Prevented freezes? | Evidence / status |
| --- | --- | --- | --- |
| Normal boot (`boot.nix`) | `intel_idle.max_cstate=1`, `acpi_backlight=native`, `nvidia-drm.fbdev=1` | **Yes** | Confirmed working; retain as the fallback. |
| `default-cstates` | `acpi_backlight=native`, `nvidia-drm.fbdev=1`, `i915.force_probe=a788` | **Unknown** | Tested for battery performance; freeze outcome is not recorded. |
| `default-cstates-no-igpu-dc` | `acpi_backlight=native`, `nvidia-drm.fbdev=1`, `i915.force_probe=a788`, `i915.enable_dc=0` | **No** | Operator reported that it still froze. |
| `acpi-cpu-idle` | `acpi_backlight=native`, `nvidia-drm.fbdev=1`, `i915.force_probe=a788`, `intel_idle.max_cstate=0` | Not tested | Proposed test; intended to use `acpi_idle` without a C-state cap. |
| `discrete-acpi-cpu-idle` | Same as `acpi-cpu-idle` | Not tested | Proposed test with `nvidia-discrete.nix` imported. |
| `pcie-aspm-off` | `intel_idle.max_cstate=1`, `acpi_backlight=native`, `nvidia-drm.fbdev=1`, `i915.force_probe=a788`, `pcie_aspm=off` | Not tested | Isolates ASPM while retaining the known-good C-state cap. |
| `default-cstates-pcie-aspm-off` | `acpi_backlight=native`, `nvidia-drm.fbdev=1`, `i915.force_probe=a788`, `pcie_aspm=off` | Not tested | Tests whether disabling ASPM permits uncapped CPU idle states. |

## Confirmed working configuration

The normal boot configuration in `boot.nix` is the only configuration so far confirmed to prevent the laptop from freezing. Its relevant kernel parameters are:

```nix
"intel_idle.max_cstate=1"
"acpi_backlight=native"
# "nvidia-drm.modeset=0"
"nvidia-drm.fbdev=1"
```

Keep this as the fallback while testing alternatives.

## Failed test

`default-cstates-no-igpu-dc` removed `intel_idle.max_cstate=1` and added `i915.enable_dc=0`. The operator reported that it still froze. Disabling Intel iGPU display power states alone is not sufficient to replace the known-good CPU idle restriction.

## Proposed next test

Two new specializations in `default.nix` test `acpi_idle` in place of `intel_idle`:

- `acpi-cpu-idle`: default graphics configuration, with `intel_idle.max_cstate=0`.
- `discrete-acpi-cpu-idle`: same CPU idle change with `nvidia-discrete.nix` imported.

Linux kernel documentation says `intel_idle.max_cstate=0` disables the `intel_idle` driver and allows `acpi_idle` to be used. This tests a different CPUIdle driver while leaving its available states to ACPI, rather than imposing a `max_cstate=1` cap. Verify the active driver after boot under `/sys/devices/system/cpu/cpuidle/current_driver`, then test the conditions that previously caused the freeze. If it remains stable, compare battery performance. Revert to the normal boot immediately if it freezes.

Test one specialization at a time and record whether it freezes, power source, workload, and battery performance. The `discrete-acpi-cpu-idle` variant helps check whether the GPU mode changes the result; it does not independently isolate the CPU idle driver.

## Other candidate if ACPI idle also freezes

The host now has two PCIe ASPM specializations:

- `pcie-aspm-off` disables PCIe link power management while retaining `intel_idle.max_cstate=1`. Use this first to see whether ASPM affects stability independently; it is not a candidate for restoring uncapped battery performance by itself.
- `default-cstates-pcie-aspm-off` also removes the C-state cap. This tests whether disabling ASPM lets the laptop run without the known freeze workaround.

Try `pcie-aspm-off` first, then test `default-cstates-pcie-aspm-off` under the known freeze-triggering conditions. Disabling ASPM may increase power use, so measure battery life. Keep the ACPI CPUIdle experiment separate so each result identifies one changed subsystem.

The kernel parameter references are [CPUIdle documentation](https://www.kernel.org/doc/html/latest/admin-guide/pm/cpuidle.html) and [kernel parameters](https://www.kernel.org/doc/html/latest/admin-guide/kernel-parameters.html).
