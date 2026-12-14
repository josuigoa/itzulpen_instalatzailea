const std = @import("std");
const installer_content = @embedFile("./installer");

pub fn main() !void {

    const distro_argv = [_][]const u8{
        "lsb_release",
        "-is",
    };

    const distro_result = try std.process.Child.run(.{
        .allocator = std.heap.page_allocator, 
        .argv = &distro_argv,}
    );

    std.debug.print("output: {s}", .{distro_result.stdout});

    if (std.mem.eql(u8, distro_result.stdout, "Ubuntu\n")) {
        std.debug.print("ubuntu da!\n", .{});
    }

    defer std.heap.page_allocator.free(distro_result.stdout);
    defer std.heap.page_allocator.free(distro_result.stderr);

    const isArchBased = false;
    
    const extract_path = if (isArchBased) "./test_linux_installer.sh" else "./linux_installer";
    const installer_file = try std.fs.cwd().createFile(extract_path, .{});
    _ = try installer_file.write(installer_content);
    _ = try installer_file.chmod(0x777);
    installer_file.close();

    const args = try std.process.argsAlloc(std.heap.page_allocator);
    const exec_installer_argv = [_][]const u8{
        extract_path,
        try std.mem.join(std.heap.page_allocator, " ", args[1..])
    };
    _ = try std.process.Child.run(.{
        .allocator = std.heap.page_allocator, 
        .argv = &exec_installer_argv,}
    );
    const rm_installer_argv = [_][]const u8{
        "rm",
        extract_path,
    };
    _ = try std.process.Child.run(.{
        .allocator = std.heap.page_allocator, 
        .argv = &rm_installer_argv,}
    );

}
