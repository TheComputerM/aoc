const std = @import("std");

fn solution(allocator: std.mem.Allocator, grid: *[][]u8) !void {
    var timelines = try std.ArrayList(u64).initCapacity(allocator, grid.*[0].len);
    timelines.expandToCapacity();
    defer timelines.deinit(allocator);
    @memset(timelines.items, 0);
    timelines.items[std.mem.indexOf(u8, grid.*[0], &[_]u8{'S'}).?] = 1;

    var part_one: u64 = 0;
    for (1..grid.*.len) |line| {
        for (grid.*[line], 0..) |c, i| {
            if (c == '^' and timelines.items[i] > 0) {
                part_one += 1;
                timelines.items[i - 1] += timelines.items[i];
                timelines.items[i + 1] += timelines.items[i];
                timelines.items[i] = 0;
            }
        }
    }

    var part_two: u64 = 0;
    for (timelines.items) |t| {
        part_two += t;
    }
    std.debug.print("Part 1: {}\n", .{part_one});
    std.debug.print("Part 2: {}\n", .{part_two});
}

pub fn main() !void {
    var stdin_buffer: [512]u8 = undefined;
    var stdin_reader = std.fs.File.stdin().reader(&stdin_buffer);
    const stdin = &stdin_reader.interface;

    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    var grid_list = std.ArrayList([]u8).empty;

    while (true) {
        const line = (try stdin.takeDelimiter('\n')) orelse break;
        if (line.len == 0) break;

        try grid_list.append(allocator, try allocator.dupe(u8, line));
    }

    var grid = try grid_list.toOwnedSlice(allocator);

    try solution(allocator, &grid);
}
