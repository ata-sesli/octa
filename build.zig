const std = @import("std");

pub fn build(b: *std.Build) void {
    const optimize = b.standardOptimizeOption(.{});

    const target = b.resolveTargetQuery(.{
        .cpu_arch = .aarch64,
        .os_tag = .freestanding,
        .abi = .none,
    });

    const kernel = b.addExecutable(.{
        .name = "octa.elf",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });

    kernel.root_module.addAssemblyFile(b.path("boot.S"));
    kernel.root_module.addAssemblyFile(b.path("exception.S"));
    kernel.setLinkerScript(b.path("linker.ld"));

    b.installArtifact(kernel);
}