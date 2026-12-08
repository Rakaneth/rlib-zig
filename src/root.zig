const std = @import("std");
pub const point = @import("point.zig");
pub const grid = @import("grid.zig");

test {
    std.testing.refAllDecls(point);
    std.testing.refAllDecls(grid);
}
