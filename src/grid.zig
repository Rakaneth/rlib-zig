const std = @import("std");
const point = @import("point.zig");
const Point = point.Point;
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;

pub fn Grid(comptime T: type) type {
    return struct {
        data: []T,
        width: usize,
        height: usize,

        const Self = @This();

        pub fn init(w: usize, h: usize, gpa: std.mem.Allocator) !Self {
            const data = try gpa.alloc(T, w * h);
            return .{
                .data = data,
                .width = w,
                .height = h,
            };
        }

        pub fn deinit(self: *Self, gpa: std.mem.Allocator) void {
            gpa.free(self.data);
        }

        pub fn inBounds(self: *const Self, p: Point) bool {
            if (p.x < 0 or p.y < 0) return false;
            if (@as(usize, @intCast(p.x)) >= self.width) return false;
            if (@as(usize, @intCast(p.y)) >= self.height) return false;
            return true;
        }

        fn idx(self: *const Self, p: Point) usize {
            return @intCast(p.y * @as(i32, @intCast(self.width)) + p.x);
        }

        pub fn get(self: *const Self, p: Point) ?T {
            if (!self.inBounds(p)) return null;
            return self.data[self.idx(p)];
        }

        pub fn getPtr(self: *const Self, p: Point) ?*T {
            if (!self.inBounds(p)) return null;
            return &self.data[self.idx(p)];
        }

        pub fn set(self: *Self, p: Point, v: T) bool {
            if (!self.inBounds(p)) return false;
            self.data[self.idx(p)] = v;
            return true;
        }

        pub fn fill(self: *Self, v: T) void {
            for (self.data) |*datum| {
                datum.* = v;
            }
        }
    };
}

test "basic grid operations" {
    var gg = try Grid(u8).init(7, 5, std.testing.allocator);
    defer gg.deinit(std.testing.allocator);

    try expectEqual(7, gg.width);
    try expectEqual(5, gg.height);
    try expectEqual(35, gg.data.len);
}

test "grid get, set, and fill" {
    var gg = try Grid(u8).init(7, 5, std.testing.allocator);
    defer gg.deinit(std.testing.allocator);

    gg.fill(0);
    for (gg.data) |datum| {
        try expectEqual(0, datum);
    }

    try expect(gg.set(.{ .x = 3, .y = 3 }, 3));
    try expectEqual(3, gg.get(.{ .x = 3, .y = 3 }).?);
    try expectEqual(null, gg.get(.{ .x = -1, .y = 4 }));
    try expectEqual(null, gg.get(.{ .x = 4, .y = -1 }));
    try expectEqual(null, gg.get(.{ .x = 10, .y = 4 }));
    try expectEqual(null, gg.get(.{ .x = 4, .y = 10 }));
}

test "grid pointer" {
    var gg = try Grid(Point).init(7, 5, std.testing.allocator);
    defer gg.deinit(std.testing.allocator);

    gg.fill(.zero);
    _ = gg.set(.{ .x = 3, .y = 3 }, .left);
    const pp = gg.getPtr(.{ .x = 3, .y = 3 });

    if (pp) |pptr| {
        pptr.y = 5;
    } else {
        std.debug.print("pointer should not be null", .{});
        try expect(false);
    }

    const at33 = gg.get(.{ .x = 3, .y = 3 }).?;
    expect(at33.eql(.{ .x = -1, .y = 5 })) catch |err| {
        std.debug.print("Expected value at (3, 3) to be (-1, 5), got {f}\n", .{at33});
        return err;
    };
}
