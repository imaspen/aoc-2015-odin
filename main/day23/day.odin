package day23

import "core:fmt"
import "core:strconv"
import "core:strings"
import "core:testing"

import "../util"

run :: proc(part: util.Part, input: string) -> string {
	switch part {
	case .One:
		return fmt.tprint(part_1(input))
	case .Two:
		return fmt.tprint(part_2(input))
	case:
		panic("unexpected part")
	}
}

part_1 :: proc(input: string) -> int {
	registers: [Register]int
	instructions: [dynamic]Instruction
	defer delete(instructions)

	line_it := input
	for line in strings.split_lines_iterator(&line_it) {
		append(&instructions, parse_line(line))
	}

	pc := 0
	for 0 <= pc && pc < len(instructions) {
		pc += execute_instr(&registers, instructions[pc])
	}

	return registers[.B]
}

part_2 :: proc(input: string) -> int {
	registers: [Register]int
	registers[.A] = 1
	instructions: [dynamic]Instruction
	defer delete(instructions)

	line_it := input
	for line in strings.split_lines_iterator(&line_it) {
		append(&instructions, parse_line(line))
	}

	pc := 0
	for 0 <= pc && pc < len(instructions) {
		pc += execute_instr(&registers, instructions[pc])
	}

	return registers[.B]
}

execute_instr :: proc(registers: ^[Register]int, instruction: Instruction) -> (pc_offset := 1) {
	switch instr in instruction {
	case Inc:
		registers[instr.reg] += 1
	case Hlf:
		registers[instr.reg] /= 2
	case Tpl:
		registers[instr.reg] *= 3
	case Jmp:
		return instr.offset
	case Jie:
		if registers[instr.reg] & 1 == 0 do return instr.offset
	case Jio:
		if registers[instr.reg] == 1 do return instr.offset
	case:
		panic("unexpected instruction")
	}
	return
}

parse_line :: proc(line: string) -> Instruction {
	field_it := line
	instr := strings.fields_iterator(&field_it) or_else panic("failed to parse instruction")
	op_1 := strings.fields_iterator(&field_it) or_else panic("failed to parse instruction")
	op_1 = strings.trim_right(op_1, ",")
	switch instr {
	case "inc":
		return Inc{parse_register(op_1)}
	case "hlf":
		return Hlf{parse_register(op_1)}
	case "tpl":
		return Tpl{parse_register(op_1)}
	case "jmp":
		jmp := strconv.parse_int(op_1) or_else panic("unexpected offset")
		return Jmp{jmp}
	case "jie":
		op_2 := strings.fields_iterator(&field_it) or_else panic("failed to parse instruction")
		jmp := strconv.parse_int(op_2) or_else panic("unexpected offset")
		return Jie{parse_register(op_1), jmp}
	case "jio":
		op_2 := strings.fields_iterator(&field_it) or_else panic("failed to parse instruction")
		jmp := strconv.parse_int(op_2) or_else panic("unexpected offset")
		return Jio{parse_register(op_1), jmp}
	case:
		panic("unexpected instruction")
	}
}

parse_register :: proc(str: string) -> Register {
	switch str {
	case "a":
		return .A
	case "b":
		return .B
	case:
		panic("failed to parse register")
	}
}

Register :: enum {
	A,
	B,
}
Inc :: struct {
	reg: Register,
}
Hlf :: struct {
	reg: Register,
}
Tpl :: struct {
	reg: Register,
}
Jmp :: struct {
	offset: int,
}
Jie :: struct {
	reg:    Register,
	offset: int,
}
Jio :: struct {
	reg:    Register,
	offset: int,
}
Instruction :: union {
	Inc,
	Hlf,
	Tpl,
	Jmp,
	Jie,
	Jio,
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	TEST_INPUT :: ```
		inc b
		jio b, +2
		tpl b
		inc b
		```

	testing.expect_value(t, part_1(TEST_INPUT), 2)
}
