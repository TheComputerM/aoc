const std = @import("std");

const State = struct {
    output: u64 = 0,
    grid: *[][]u8,
    solution: *const fn (*State) void,

    fn run(self: *State) void {
        self.solution(self);
    }
};

fn solution_one(state: *State) void {
    const grid = state.grid.*;
    const max_rows = grid.len;
    const max_cols = grid[0].len;
    for (0..max_rows) |i| {
        for (0..max_cols) |j| {
            if (grid[i][j] == '.') continue;
            var count: u8 = 0;

            const dirs = [_]i32{ -1, 0, 1 };
            for (dirs) |di| {
                for (dirs) |dj| {
                    if (di == 0 and dj == 0) continue;
                    const ni = @as(i32, @intCast(i)) + di;
                    const nj = @as(i32, @intCast(j)) + dj;

                    if (ni >= 0 and ni < max_rows and nj >= 0 and nj < max_cols) {
                        if (grid[@intCast(ni)][@intCast(nj)] == '@') {
                            count += 1;
                        }
                    }
                }
            }
            if (count < 4) {
                state.output += 1;
            }
        }
    }
}

fn solution_two(state: *State) void {
    const grid = state.grid.*;

    var flag = true;

    while (flag) {
        flag = false;
        const max_rows = grid.len;
        const max_cols = grid[0].len;

        for (0..max_rows) |i| {
            for (0..max_cols) |j| {
                if (grid[i][j] == '.') continue;
                var count: u8 = 0;

                const dirs = [_]i32{ -1, 0, 1 };
                for (dirs) |di| {
                    for (dirs) |dj| {
                        if (di == 0 and dj == 0) continue;
                        const ni = @as(i32, @intCast(i)) + di;
                        const nj = @as(i32, @intCast(j)) + dj;

                        if (ni >= 0 and ni < max_rows and nj >= 0 and nj < max_cols) {
                            if (grid[@intCast(ni)][@intCast(nj)] == '@') {
                                count += 1;
                            }
                        }
                    }
                }
                if (count < 4) {
                    grid[i][j] = '.';
                    state.output += 1;
                    flag = true;
                }
            }
        }
    }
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
        const line_copy = try allocator.dupe(u8, line);
        try grid_list.append(allocator, line_copy);
    }

    var grid = try grid_list.toOwnedSlice(allocator);

    var part_one = State{
        .solution = solution_one,
        .grid = &grid,
    };
    part_one.run();

    var part_two = State{
        .solution = solution_two,
        .grid = &grid,
    };
    part_two.run();

    std.debug.print("Part 1: {d}\n", .{part_one.output});
    std.debug.print("Part 2: {d}\n", .{part_two.output});
}
