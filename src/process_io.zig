const std = @import("std");
const builtin = @import("builtin");

/// Creates the I/O implementation used for every child process.
///
/// `std.Io.Threaded` starts children with an empty environment unless one is
/// passed in. A Zig executable gets it from its entry point, but the addon is
/// loaded by Node and has to look it up. Git hooks depend on it: `git commit -a`
/// and `git commit <path>` name the index being committed in `GIT_INDEX_FILE`.
pub fn init(allocator: std.mem.Allocator) std.Io.Threaded {
    return .init(allocator, .{ .environ = currentEnviron() });
}

pub fn currentEnviron() std.process.Environ {
    if (comptime builtin.os.tag == .windows) return .{ .block = .global };

    // Dynamic libraries on macOS cannot rely on the `environ` symbol.
    const vars = if (comptime builtin.os.tag.isDarwin()) _NSGetEnviron().* else std.c.environ;

    var len: usize = 0;
    while (vars[len] != null) len += 1;
    return .{ .block = .{ .slice = vars[0..len :null] } };
}

extern "c" fn _NSGetEnviron() *[*:null]?[*:0]u8;
