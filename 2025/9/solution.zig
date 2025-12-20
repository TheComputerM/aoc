const std = @import("std");

const Point = struct {
    x: u32,
    y: u32,
};

fn part_one(red_tiles: []const Point) u64 {
    var output: u64 = 0;
    for (0..red_tiles.len) |i| {
        const ti = red_tiles[i];
        for (i + 1..red_tiles.len) |j| {
            const tj = red_tiles[j];
            const dx: u64 = @max(ti.x, tj.x) - @min(ti.x, tj.x) + 1;
            const dy: u64 = @max(ti.y, tj.y) - @min(ti.y, tj.y) + 1;
            output = @max(output, dx * dy);
        }
    }
    return output;
}

fn part_two(allocator: std.mem.Allocator, red_tiles: []const Point) !u64 {
    var cx = try std.ArrayList(u32).initCapacity(allocator, red_tiles.len);
    defer cx.deinit(allocator);
    var cy = try std.ArrayList(u32).initCapacity(allocator, red_tiles.len);
    defer cy.deinit(allocator);
    for (red_tiles) |tile| {
        cx.appendAssumeCapacity(tile.x);
        cy.appendAssumeCapacity(tile.y);
    }
    std.mem.sort(u32, cx.items, {}, comptime std.sort.asc(u32));
    std.mem.sort(u32, cy.items, {}, comptime std.sort.asc(u32));
    {
        var to_remove = try std.ArrayList(usize).initCapacity(allocator, red_tiles.len / 2);
        for (1..cx.items.len) |i| {
            if (cx.items[i] == cx.items[i - 1]) {
                try to_remove.append(allocator, i);
            }
        }
        cx.orderedRemoveMany(try to_remove.toOwnedSlice(allocator));
    }
    {
        var to_remove = try std.ArrayList(usize).initCapacity(allocator, red_tiles.len / 2);
        for (1..cy.items.len) |i| {
            if (cy.items[i] == cy.items[i - 1]) {
                try to_remove.append(allocator, i);
            }
        }
        cy.orderedRemoveMany(try to_remove.toOwnedSlice(allocator));
    }

    const Funcs = struct {
        const Self = @This();

        fn orderU32(a: u32, b: u32) std.math.Order {
            return std.math.order(a, b);
        }

        // Convert real point to compressed grid point
        fn getCompressedPoint(comp_x: []u32, comp_y: []u32, tile: Point) Point {
            const x: u32 = @intCast(std.sort.binarySearch(u32, comp_x, tile.x, Self.orderU32).?);
            const y: u32 = @intCast(std.sort.binarySearch(u32, comp_y, tile.y, Self.orderU32).?);
            return Point{
                .x = 2 * x + 1,
                .y = 2 * y + 1,
            };
        }

        // Join two points by a line in the grid
        fn join(grid: [][]u32, a: Point, b: Point) !void {
            if (a.x == b.x) {
                for (@min(a.y, b.y)..@max(a.y, b.y) + 1) |y| {
                    grid[y][a.x] = 1;
                }
            } else if (a.y == b.y) {
                for (@min(a.x, b.x)..@max(a.x, b.x) + 1) |x| {
                    grid[a.y][x] = 1;
                }
            } else {
                return error.PointsNotAligned;
            }
        }

        fn flood(_allocator: std.mem.Allocator, grid: [][]u32) !void {
            var queue = std.ArrayList(Point).empty;
            try queue.append(_allocator, Point{ .x = 0, .y = 0 });
            defer queue.deinit(_allocator);
            grid[0][0] = 2;

            while (queue.items.len > 0) {
                const current = queue.swapRemove(0);
                const directions = [_]i32{ 1, 0, -1, 0, 1 };
                for (0..4) |i| {
                    const x: i32 = directions[i] + @as(i32, @intCast(current.x));
                    const y: i32 = directions[i + 1] + @as(i32, @intCast(current.y));
                    if (x >= 0 and y >= 0 and x < grid[0].len and y < grid.len) {
                        const ny: u32 = @intCast(y);
                        const nx: u32 = @intCast(x);
                        if (grid[ny][nx] == 0) {
                            grid[ny][nx] = 2;
                            try queue.append(_allocator, Point{ .x = nx, .y = ny });
                        }
                    }
                }
            }

            for (grid) |row| {
                for (row) |*cell| {
                    switch (cell.*) {
                        0 => {
                            cell.* = 1;
                        },
                        2 => {
                            cell.* = 0;
                        },
                        else => continue,
                    }
                }
            }
        }

        fn toAreaGrid(grid: [][]u32) void {
            // https://en.wikipedia.org/wiki/Summed-area_table
            for (1..grid.len) |y| {
                for (1..grid[0].len) |x| {
                    grid[y][x] += grid[y - 1][x] + grid[y][x - 1] - grid[y - 1][x - 1];
                }
            }
        }
    };

    var compressed_tiles = try allocator.alloc(Point, red_tiles.len);
    defer allocator.free(compressed_tiles);
    for (red_tiles, 0..) |tile, i| {
        compressed_tiles[i] = Funcs.getCompressedPoint(cx.items, cy.items, tile);
    }

    var grid = try allocator.alloc([]u32, 2 * cy.items.len + 1);
    for (0..grid.len) |i| {
        grid[i] = try allocator.alloc(u32, 2 * cx.items.len + 1);
        @memset(grid[i], 0);
    }

    {
        // join red tiles
        for (1..compressed_tiles.len) |i| {
            try Funcs.join(grid, compressed_tiles[i], compressed_tiles[i - 1]);
        }
        try Funcs.join(grid, compressed_tiles[0], compressed_tiles[compressed_tiles.len - 1]);
    }

    try Funcs.flood(allocator, grid);
    Funcs.toAreaGrid(grid);

    var output: u64 = 0;
    for (0..compressed_tiles.len) |i| {
        for (i + 1..compressed_tiles.len) |j| {
            const ci = compressed_tiles[i];
            const cj = compressed_tiles[j];
            if (ci.x == cj.x or ci.y == cj.y) continue;
            const tl = Point{
                .x = @min(ci.x, cj.x),
                .y = @min(ci.y, cj.y),
            };
            const br = Point{
                .x = @max(ci.x, cj.x),
                .y = @max(ci.y, cj.y),
            };
            const sum = grid[br.y][br.x] + grid[tl.y - 1][tl.x - 1] - grid[tl.y - 1][br.x] - grid[br.y][tl.x - 1];
            const area = (br.x - tl.x + 1) * (br.y - tl.y + 1);

            if (sum == area) {
                // if rectange is filled
                const dx: u64 = cx.items[(br.x - 1) / 2] - cx.items[(tl.x - 1) / 2] + 1;
                const dy: u64 = cy.items[(br.y - 1) / 2] - cy.items[(tl.y - 1) / 2] + 1;
                output = @max(output, dx * dy);
            }
        }
    }

    return output;
}

pub fn main() !void {
    var stdin_buffer: [512]u8 = undefined;
    var stdin_reader = std.fs.File.stdin().reader(&stdin_buffer);
    const stdin = &stdin_reader.interface;

    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    var tiles_list = std.ArrayList(Point).empty;
    defer tiles_list.deinit(allocator);

    while (true) {
        const line = (try stdin.takeDelimiter('\n')) orelse break;
        if (line.len == 0) break;
        var it = std.mem.splitScalar(u8, line, ',');
        const box = Point{
            .x = try std.fmt.parseInt(u32, it.next().?, 10),
            .y = try std.fmt.parseInt(u32, it.next().?, 10),
        };
        try tiles_list.append(allocator, box);
    }

    const tiles = try tiles_list.toOwnedSlice(allocator);
    // std.debug.print("Part 1: {d}\n", .{part_one(tiles)});
    std.debug.print("\nPart 2: {d}\n", .{try part_two(allocator, tiles)});
}
