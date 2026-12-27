package day07

import "core:fmt"
import "core:strconv"
import "core:strings"
import "core:testing"
import "core:text/regex"

import "../util"

Instructions :: map[string]Instr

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

part_1 :: proc(input: string) -> u16 {
	instrs := parse_input(input)
	defer delete(instrs)
	return simplify_a(&instrs)
}

part_2 :: proc(input: string) -> u16 {
	new_b: Operand = part_1(input)

	instrs := parse_input(input)
	defer delete(instrs)

	instrs["b"] = new_b

	return simplify_a(&instrs)
}

simplify_a :: proc(instrs: ^Instructions) -> u16 {
	for try_simplify(instrs) {
		op := instrs["a"].(Operand) or_continue
		val := op.(u16) or_continue
		return val
	}

	panic("failed to resolve 'a'")
}

try_simplify :: proc(instrs: ^map[string]Instr) -> bool {
	for target in instrs {
		if try_simplify_instr(instrs, target) {
			if target != "a" do delete_key(instrs, target)
			return true
		}
	}
	return false
}

try_simplify_instr :: proc(instrs: ^map[string]Instr, target: string) -> bool {
	val: u16 = 0
	switch v in instrs[target] {
	case Operand:
		val = v.(u16) or_return
	case Not_Instr:
		curr := v.op.(u16) or_return
		val = ~curr
	case Binary_Instr:
		lhs := v.lhs.(u16) or_return
		rhs := v.rhs.(u16) or_return
		val = apply_operation(v.op, lhs, rhs)
	}

	for _, &instr in instrs {
		replace_operands(&instr, target, val)
	}
	op: Operand = val
	instrs[target] = op
	return true
}

apply_operation :: proc(operation: Operation, lhs, rhs: u16) -> u16 {
	switch operation {
	case .And:
		return lhs & rhs
	case .Or:
		return lhs | rhs
	case .Shl:
		return lhs << rhs
	case .Shr:
		return lhs >> rhs
	case:
		panic("unrecognized operation")
	}
}

replace_operands :: proc(instr: ^Instr, target: string, val: u16) {
	switch &v in instr {
	case Operand:
		replace_operand(&v, target, val)
	case Not_Instr:
		replace_operand(&v.op, target, val)
	case Binary_Instr:
		replace_operand(&v.lhs, target, val)
		replace_operand(&v.rhs, target, val)
	}
}

replace_operand :: proc(op: ^Operand, target: string, val: u16) {
	if id, ok := op.(string); ok && id == target {
		op^ = val
	}
}

parse_input :: proc(input: string) -> Instructions {
	it := input
	instrs := make(map[string]Instr)
	parser := create_parser()
	defer destroy_parser(&parser)

	for line in strings.split_lines_iterator(&it) {
		target, instr := parse_line(&parser, line)
		instrs[target] = instr
	}

	return instrs
}

Parser :: struct {
	pattern: regex.Regular_Expression,
	capture: regex.Capture,
}

create_parser :: proc() -> Parser {
	return Parser {
		pattern = regex.create(
			`^(?:([a-z]{1,2}|\d+) )?(?:(AND|OR|LSHIFT|RSHIFT|NOT) )?(\w{1,2}|\d+) -> ([a-z]{1,2})$`,
		) or_else panic("failed to create pattern"),
		capture = regex.preallocate_capture(),
	}
}

destroy_parser :: proc(p: ^Parser) {
	regex.destroy(p.capture)
	regex.destroy(p.pattern)
}

parse_line :: proc(p: ^Parser, line: string) -> (target: string, instr: Instr) {
	num := regex.match(p.pattern, line, &p.capture) or_else panic("failed to match instruction")

	switch num {
	case 3:
		target = p.capture.groups[2]
		instr = parse_operand(p.capture.groups[1])
	case 4:
		assert(p.capture.groups[1] == "NOT")
		target = p.capture.groups[3]
		instr = Not_Instr{parse_operand(p.capture.groups[2])}
	case 5:
		target = p.capture.groups[4]
		instr = parse_binary_instr(p.capture.groups[1:4])
	case:
		panic("failed to parse instruction")
	}

	return
}

parse_binary_instr :: proc(parts: []string) -> Binary_Instr {
	return Binary_Instr {
		op = parse_operation(parts[1]),
		lhs = parse_operand(parts[0]),
		rhs = parse_operand(parts[2]),
	}
}

parse_operation :: proc(str: string) -> Operation {
	switch str {
	case "AND":
		return .And
	case "OR":
		return .Or
	case "LSHIFT":
		return .Shl
	case "RSHIFT":
		return .Shr
	case:
		panic("failed to parse operation")
	}
}

parse_operand :: proc(input: string) -> Operand {
	if v, ok := strconv.parse_uint(input); ok {
		return u16(v)
	}
	return input
}

Operand :: union {
	u16,
	string,
}

Not_Instr :: struct {
	op: Operand,
}

Operation :: enum {
	And,
	Or,
	Shl,
	Shr,
}

Binary_Instr :: struct {
	op:       Operation,
	lhs, rhs: Operand,
}

Instr :: union {
	Operand,
	Not_Instr,
	Binary_Instr,
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	input := """
		123 -> x
		456 -> y
		x AND y -> d
		x OR y -> e
		x LSHIFT 2 -> f
		y RSHIFT 2 -> g
		NOT x -> h
		NOT y -> a
		"""


	testing.expect_value(t, part_1(input), 65079)
}
