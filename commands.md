# Run the kernel in QEMU
qemu-system-aarch64 \
  -M virt \
  -cpu cortex-a57 \
  -nographic \
  -serial mon:stdio \
  -kernel zig-out/bin/octa.elf

