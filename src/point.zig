const std = @import("std");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;

pub const Point = struct {
    x: i32,
    y: i32,

    pub fn init(pair: anytype) Point {
        return .{ .x = pair[0], .y = pair[1] };
    }

    pub fn add(self: Point, other: Point) Point {
        return .{ .x = self.x + other.x, .y = self.y + other.y };
    }

    pub fn sub(self: Point, other: Point) Point {
        return .{ .x = self.x - other.x, .y = self.y - other.y };
    }

    pub fn scale(self: Point, scalar: i32) Point {
        return .{ .x = self.x * scalar, .y = self.y * scalar };
    }

    //Manhattan distance.
    pub fn mdist(self: Point, other: Point) usize {
        return @intCast(@abs(self.x - other.x) + @abs(self.y - other.y));
    }

    //Chebyshev distance.
    pub fn cdist(self: Point, other: Point) usize {
        return @intCast(@max(@abs(self.x - other.x), @abs(self.y - other.y)));
    }

    //Euclid distance.
    pub fn edist(self: Point, other: Point) f32 {
        const dx = self.x - other.x;
        const dy = self.y - other.y;
        const ssq = dx * dx + dy * dy;
        return std.math.sqrt(@as(f32, @floatFromInt(ssq)));
    }

    pub fn opposite(self: Point) Point {
        return .{ .x = -self.x, .y = -self.y };
    }

    pub fn eql(self: Point, other: Point) bool {
        return self.x == other.x and self.y == other.y;
    }

    pub fn format(self: Point, writer: *std.Io.Writer) !void {
        try writer.print("({d},{d})", .{ self.x, self.y });
    }

    pub const up: Point = .{ .x = 0, .y = -1 };
    pub const down: Point = .{ .x = 0, .y = 1 };
    pub const left: Point = .{ .x = -1, .y = 0 };
    pub const right: Point = .{ .x = 1, .y = 0 };
    pub const zero: Point = .{ .x = 0, .y = 0 };
};

test "point arithmetic" {
    const a = Point{ .x = 1, .y = 2 };
    const b = Point{ .x = 3, .y = 4 };
    const c = a.add(b);
    const d = a.sub(b);
    const e = a.scale(5);

    try expect(c.eql(.{ .x = 4, .y = 6 }));
    try expect(d.eql(.{ .x = -2, .y = -2 }));
    try expect(e.eql(.{ .x = 5, .y = 10 }));
}

test "point distances" {
    const a = Point.zero;
    const b = Point{ .x = 3, .y = 4 };
    try expectEqual(7, a.mdist(b));
    try expectEqual(4, a.cdist(b));
    try expectEqual(5, a.edist(b));
}

test "point opposites" {
    const ne = Point{ .x = 1, .y = -1 };
    const sw = Point{ .x = -1, .y = 1 };

    try expect(Point.up.opposite().eql(Point.down));
    try expect(Point.left.opposite().eql(Point.right));
    try expect(ne.opposite().eql(sw));
}
