package day04

import "core:crypto/legacy/md5"
import "core:fmt"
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
	input_len := len(input)

	buf := [32]u8{}
	copy_from_string(buf[:], input)

	hash := [16]byte{}

	ctx := &md5.Context{}

	for i in 0 ..< 10_000_000 {
		md5.init(ctx)
		i_str := fmt.bprint(buf[len(input):], i)
		inp := buf[:input_len + len(i_str)]
		md5.update(ctx, transmute([]u8)inp)
		md5.final(ctx, hash[:])
		if hash[0] == 0 && hash[1] == 0 && hash[2] <= 0xF {
			return i
		}
	}

	panic("failed to find hash")
}

part_2 :: proc(input: string) -> int {
	input_len := len(input)

	buf := [32]u8{}
	copy_from_string(buf[:], input)

	hash := [16]byte{}

	ctx := &md5.Context{}

	for i in 0 ..< 10_000_000 {
		md5.init(ctx)
		i_str := fmt.bprint(buf[len(input):], i)
		inp := buf[:input_len + len(i_str)]
		md5.update(ctx, transmute([]u8)inp)
		md5.final(ctx, hash[:])
		if hash[0] == 0 && hash[1] == 0 && hash[2] == 0 {
			return i
		}
	}

	panic("failed to find hash")
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	testing.expect_value(t, part_1("abcdef"), 609_043)
	testing.expect_value(t, part_1("pqrstuv"), 1_048_970)
}
