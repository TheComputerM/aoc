const std = @import("std");

const State = struct {
    output: u64 = 0,
    solution: *const fn (*State, []u8) void,

    fn run(self: *State, batteries: []u8) void {
        self.solution(self, batteries);
    }
};

fn solution_one(state: *State, batteries: []u8) void {
    var first_digit: u8 = 0;
    var second_digit: u8 = 0;
    for (batteries, 0..) |digit, i| {
        if (digit > first_digit and i < batteries.len - 1) {
            first_digit = digit;
            second_digit = batteries[i + 1];
        } else if (digit > second_digit) {
            second_digit = digit;
        }
    }
    state.output += first_digit * 10 + second_digit;
}

fn solution_two(state: *State, batteries: []u8) void {
    var selected: [12]u8 = undefined;
    @memcpy(&selected, batteries[0..12]);
    for (12..batteries.len) |i| {
        var shifted = false;
        for (0..selected.len - 1) |j| {
            if (selected[j] < selected[j + 1]) {
                // shift left
                for (j..selected.len - 1) |k| {
                    selected[k] = selected[k + 1];
                }
                shifted = true;
                break;
            }
        }
        if (shifted or selected[selected.len - 1] < batteries[i]) {
            selected[selected.len - 1] = batteries[i];
        }
    }
    var num: u64 = 0;
    for (selected) |digit| {
        num = num * 10 + digit;
    }
    state.output += num;
}

pub fn main() !void {
    var stdin_buffer: [512]u8 = undefined;
    var stdin_reader = std.fs.File.stdin().reader(&stdin_buffer);
    const stdin = &stdin_reader.interface;

    var part_one = State{ .solution = solution_one };
    var part_two = State{ .solution = solution_two };

    while (true) {
        const line = (try stdin.takeDelimiter('\n')) orelse break;
        if (line.len == 0) break;
        for (0..line.len) |i| {
            line[i] -= '0';
        }
        part_one.run(line);
        part_two.run(line);
    }
    std.debug.print("Part 1: {d}\n", .{part_one.output});
    std.debug.print("Part 2: {d}\n", .{part_two.output});
}
