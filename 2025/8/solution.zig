const std = @import("std");

inline fn absdiff(a: u64, b: u64) u64 {
    return @max(a, b) - @min(a, b);
}

const Box = struct {
    x: u64,
    y: u64,
    z: u64,

    fn distance(a: Box, b: Box) u64 {
        return std.math.pow(u64, absdiff(a.x, b.x), 2) +
            std.math.pow(u64, absdiff(a.y, b.y), 2) +
            std.math.pow(u64, absdiff(a.z, b.z), 2);
    }
};

const BoxPair = struct {
    i: usize,
    j: usize,
    distance: u64,

    fn compare(_: void, a: BoxPair, b: BoxPair) bool {
        return a.distance < b.distance;
    }
};

const UnionFind = struct {
    parents: std.ArrayList(usize),

    fn init(allocator: std.mem.Allocator, size: usize) !UnionFind {
        var dsu = UnionFind{
            .parents = try std.ArrayList(usize).initCapacity(allocator, size),
        };
        for (0..size) |i| {
            dsu.parents.appendAssumeCapacity(i);
        }
        return dsu;
    }

    fn deinit(self: *UnionFind, allocator: std.mem.Allocator) void {
        self.parents.deinit(allocator);
    }

    /// Find the root of the set containing `index`.
    fn find(self: *UnionFind, index: usize) usize {
        if (self.parents.items[index] == index) {
            return index;
        }
        return find(self, self.parents.items[index]);
    }

    /// Join the sets containing `a` and `b`.
    fn join(self: *UnionFind, a: usize, b: usize) void {
        self.parents.items[find(self, a)] = find(self, b);
    }
};

fn solution(allocator: std.mem.Allocator, boxes: *std.ArrayList(Box)) !void {
    var dsu = try UnionFind.init(allocator, boxes.items.len);
    defer dsu.deinit(allocator);

    var closest_pairs = std.ArrayList(BoxPair).empty;
    defer closest_pairs.deinit(allocator);

    for (0..boxes.items.len) |i| {
        for (i + 1..boxes.items.len) |j| {
            try closest_pairs.append(allocator, BoxPair{ .distance = Box.distance(boxes.items[i], boxes.items[j]), .i = i, .j = j });
        }
    }

    std.mem.sort(BoxPair, closest_pairs.items, {}, BoxPair.compare);

    for (closest_pairs.items[0..1000]) |pair| {
        dsu.join(pair.i, pair.j);
    }

    var group_count = try std.ArrayList(u64).initCapacity(allocator, boxes.items.len);
    defer group_count.deinit(allocator);
    group_count.expandToCapacity();
    @memset(group_count.items, 0);
    for (0..boxes.items.len) |i| {
        group_count.items[dsu.find(i)] += 1;
    }
    std.mem.sort(u64, group_count.items, {}, comptime std.sort.desc(u64));

    std.debug.print("Part 1: {d}\n", .{group_count.items[0] * group_count.items[1] * group_count.items[2]});

    var part_two: u64 = 0;
    for (closest_pairs.items[1000..]) |pair| {
        if (dsu.find(pair.i) != dsu.find(pair.j)) {
            dsu.join(pair.i, pair.j);
            part_two = boxes.items[pair.i].x * boxes.items[pair.j].x;
        }
    }
    std.debug.print("Part 2: {d}\n", .{part_two});
}

pub fn main() !void {
    var stdin_buffer: [512]u8 = undefined;
    var stdin_reader = std.fs.File.stdin().reader(&stdin_buffer);
    const stdin = &stdin_reader.interface;

    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    var boxes = std.ArrayList(Box).empty;

    while (true) {
        const line = (try stdin.takeDelimiter('\n')) orelse break;
        if (line.len == 0) break;
        var it = std.mem.splitScalar(u8, line, ',');
        const box = Box{
            .x = try std.fmt.parseInt(u64, it.next().?, 10),
            .y = try std.fmt.parseInt(u64, it.next().?, 10),
            .z = try std.fmt.parseInt(u64, it.next().?, 10),
        };
        try boxes.append(allocator, box);
    }

    try solution(allocator, &boxes);
}
