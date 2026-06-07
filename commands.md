# Build kernel and run the kernel in QEMU
zig build
qemu-system-aarch64 \
  -M virt \
  -m 128M \
  -cpu cortex-a57 \
  -nographic \
  -serial mon:stdio \
  -kernel zig-out/bin/octa.elf

