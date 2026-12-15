#!/usr/bin/env bash
# Rebuild ArmCpu with the existing SMP/SPI patches, MSI CPU affinity, and flexible 1..8 core SMP.
set -euo pipefail
cd "$(dirname "$0")/.."
platform=out/x12377/un/build/platform-12377-arm64e/ArmCpu
cp out/x12377/un/drivers/ArmCpu/ArmCpu.cpp "$platform/ArmCpu.cpp"
for patch in ArmCpu-arm64-assembly ArmCpu-12377-boot-interrupt ArmCpu-idle-wfi ArmCpu-park-wfi-latency ArmCpu-spi-controller ArmCpu-msi-affinity ArmCpu-spi-attach-startup ArmCpu-flexible-smp; do
    git apply --directory="$platform" "patches/drivers/$patch.patch"
done
assym=out/x12377/build/xnu/k27-obj/DEVELOPMENT_ARM64_BCM2837/osfmk/DEVELOPMENT/assym.s
bs_size=0x10000
if [ -r "$assym" ]; then
    val=$(awk '$1 == "#define" && $2 == "BOOTSTRAP_TABLE_BYTES" { print $3; exit }' "$assym")
    if [ -n "${val:-}" ]; then
        bs_size=$val
    fi
fi
python3 scripts/build-native-kext.py ArmCpu "$platform/ArmCpu.cpp" --obj k27-obj -D "ARMCPU_BOOTSTRAP_TABLE_SIZE=$bs_size"
/usr/lib/llvm-21/bin/llvm-ar rcs "$platform/libArmCpu.a" out/x12377/native-kexts/ArmCpu/ArmCpu.o
