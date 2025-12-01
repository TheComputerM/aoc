const std = @import("std");

const State = struct {
    current: i32 = 50,
    output: u32 = 0,

    solution: *const fn (*State, i32) void,

    fn run(self: *State, change: i32) void {
        self.solution(self, change);
    }
};

fn solution_one(state: *State, change: i32) void {
    state.current = @mod(state.current + change, 100);
    if (state.current == 0) state.output += 1;
}

fn solution_two(state: *State, change: i32) void {
    const full_turns = @abs(@divTrunc(change, 100));
    state.output += full_turns;
    const remaining = @rem(change, 100);
    if (state.current + remaining >= 100 or (state.current > 0 and state.current + remaining <= 0)) {
        state.output += 1;
    }
    state.current = @mod(state.current + change, 100);
}

pub fn main() !void {
    var stdin_buffer: [512]u8 = undefined;
    var stdin_reader = std.fs.File.stdin().reader(&stdin_buffer);
    const stdin = &stdin_reader.interface;

    var part_one = State{ .solution = solution_one };
    var part_two = State{ .solution = solution_two };

    while (true) {
        const raw = try stdin.takeDelimiter('\n');
        if (raw == null or raw.?.len == 0) break; // EOF
        const line = raw.?;

        const mag = try std.fmt.parseInt(i32, line[1..], 10);
        const change = if (line[0] == 'R') mag else -mag;

        part_one.run(change);
        part_two.run(change);
    }

    std.debug.print("Part 1: {}\n", .{part_one.output});
    std.debug.print("Part 2: {}\n", .{part_two.output});
}
