const std = @import("std");

const process_io = @import("lib").process_io;

extern "c" fn setenv(name: [*:0]const u8, value: [*:0]const u8, overwrite: c_int) c_int;
extern "c" fn unsetenv(name: [*:0]const u8) c_int;

test "child processes inherit the environment" {
    if (@import("builtin").os.tag == .windows) return error.SkipZigTest;

    try std.testing.expectEqual(@as(c_int, 0), setenv("NEOSTAGED_TEST_ENV", "inherited", 1));
    defer _ = unsetenv("NEOSTAGED_TEST_ENV");

    var threaded = process_io.init(std.testing.allocator);
    defer threaded.deinit();

    const result = try std.process.run(std.testing.allocator, threaded.io(), .{
        .argv = &.{ "sh", "-c", "printf %s \"$NEOSTAGED_TEST_ENV\"" },
    });
    defer std.testing.allocator.free(result.stdout);
    defer std.testing.allocator.free(result.stderr);

    try std.testing.expectEqualStrings("inherited", result.stdout);
}
