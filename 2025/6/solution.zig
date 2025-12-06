// need to use -lc -lgmp flags to run/compile

const std = @import("std");
const gmp = @cImport({
    @cInclude("gmp.h");
});

fn part_one(sheet: *std.ArrayList([][]u8), operators: *std.ArrayList(u8)) !void {
    var output: gmp.mpz_t = undefined;
    gmp.mpz_init_set_ui(&output, 0);

    for (operators.items, 0..) |op, column_index| {
        var column_result: gmp.mpz_t = undefined;
        gmp.mpz_init_set_ui(&column_result, if (op == '*') 1 else 0);
        for (sheet.items) |row| {
            const cell = std.mem.trim(u8, row[column_index], &[_]u8{' '});
            const value = try std.fmt.parseInt(u64, cell, 10);
            switch (op) {
                '*' => gmp.mpz_mul_ui(&column_result, &column_result, value),
                '+' => gmp.mpz_add_ui(&column_result, &column_result, value),
                else => unreachable,
            }
        }
        gmp.mpz_add(&output, &output, &column_result);
        gmp.mpz_clear(&column_result);
    }

    _ = gmp.gmp_printf("Part 1: %Zd\n", &output);
}

fn part_two(sheet: *std.ArrayList([][]u8), operators: *std.ArrayList(u8)) !void {
    var output: gmp.mpz_t = undefined;
    gmp.mpz_init_set_ui(&output, 0);

    for (operators.items, 0..) |op, column_index| {
        var column_result: gmp.mpz_t = undefined;
        gmp.mpz_init_set_ui(&column_result, if (op == '*') 1 else 0);

        for (0..sheet.items[0][column_index].len) |number_column_index| {
            var value: u64 = 0;
            for (sheet.items) |row| {
                const cell_digit = row[column_index][number_column_index];
                if (cell_digit != ' ') {
                    value = value * 10 + @as(u64, cell_digit - '0');
                }
            }
            switch (op) {
                '*' => gmp.mpz_mul_ui(&column_result, &column_result, value),
                '+' => gmp.mpz_add_ui(&column_result, &column_result, value),
                else => unreachable,
            }
        }

        gmp.mpz_add(&output, &output, &column_result);
        gmp.mpz_clear(&column_result);
    }

    _ = gmp.gmp_printf("Part 2: %Zd\n", &output);
}

pub fn main() !void {
    var stdin_buffer: [1024 * 1024]u8 = undefined;
    var stdin_reader = std.fs.File.stdin().reader(&stdin_buffer);
    const stdin = &stdin_reader.interface;

    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    var lines = std.ArrayList([]u8).empty;
    var sheet = std.ArrayList([][]u8).empty;
    var operators = std.ArrayList(u8).empty;

    while (true) {
        const line = (try stdin.takeDelimiter('\n')) orelse break;
        if (line.len == 0) break;
        try lines.append(allocator, line);
    }

    for (0..lines.items.len - 1) |i| {
        var number_list = std.ArrayList([]u8).empty;

        var last_index: usize = 0;
        for (1..lines.getLast().len) |j| {
            if (lines.getLast()[j] != ' ') {
                try number_list.append(allocator, lines.items[i][last_index .. j - 1]);
                last_index = j;
            }
        }
        try number_list.append(allocator, lines.items[i][last_index..]);

        try sheet.append(allocator, try number_list.toOwnedSlice(allocator));
    }

    for (lines.getLast()) |op| {
        if (op != ' ') {
            try operators.append(allocator, op);
        }
    }

    for (sheet.items) |row| {
        std.debug.assert(row.len == operators.items.len);
    }

    try part_one(&sheet, &operators);
    try part_two(&sheet, &operators);
}
