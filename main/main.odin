package main

import "core:flags"
import "core:fmt"
import "core:log"
import "core:mem"
import "core:os"
import "core:strings"

import "util"

import "day01"
import "day02"
import "day03"
import "day04"
import "day05"
import "day06"
import "day07"
import "day08"
import "day09"
import "day10"
import "day11"
import "day12"
import "day13"
import "day14"
import "day15"
import "day16"
import "day17"
import "day18"
import "day19"
import "day20"
import "day21"
import "day22"
import "day23"
import "day24"
import "day25"

days := [?]proc(part: util.Part, input: string) -> string {
	day01.run,
	day02.run,
	day03.run,
	day04.run,
	day05.run,
	day06.run,
	day07.run,
	day08.run,
	day09.run,
	day10.run,
	day11.run,
	day12.run,
	day13.run,
	day14.run,
	day15.run,
	day16.run,
	day17.run,
	day18.run,
	day19.run,
	day20.run,
	day21.run,
	day22.run,
	day23.run,
	day24.run,
	day25.run,
}

main :: proc() {
	defer free_all(context.temp_allocator)

	context.logger = log.create_console_logger()
	defer log.destroy_console_logger(context.logger)

	when ODIN_DEBUG {
		track: mem.Tracking_Allocator
		mem.tracking_allocator_init(&track, context.allocator)
		context.allocator = mem.tracking_allocator(&track)

		defer {
			if len(track.allocation_map) > 0 {
				log.errorf("=== %v allocations not freed: ===\n", len(track.allocation_map))
				for _, entry in track.allocation_map {
					log.errorf("- %v bytes @ %v\n", entry.size, entry.location)
				}
			}
			mem.tracking_allocator_destroy(&track)
		}
	}

	opts := parse_args()
	input_file := get_input_file(opts)
	input := read_input(input_file)

	day := days[opts.day - 1]
	part := util.Part(opts.part)
	res := day(util.Part(opts.part), input)
	fmt.println(res)
}

Opts :: struct {
	day:  int `args:"short=d,required" usage:"the day to run, 1..=25"`,
	part: int `args:"short=p" usage:"the part to run, 1 or 2"`,
	file: ^os.File `args:"pos=0,file=r" usage:"if set, the file to read input from, defaults to stdin or res/day{day}.txt"`,
}

flag_checker :: proc(
	model: rawptr,
	name: string,
	value: any,
	args_tag: string,
) -> (
	error: string,
) {
	if name == "day" {
		v := value.(int)
		if !(1 <= v && v <= 25) {
			error = "Day should be between 1 and 25."
		} else if v > len(days) {
			error = "Day not implemented."
		}
	} else if name == "part" {
		v := value.(int)
		if v != 1 && v != 2 {
			error = "Part should be 1 or 2."
		}
	}

	return
}

parse_args :: proc(args: []string = os.args) -> Opts {
	opts: Opts = {
		part = 1,
	}
	style: flags.Parsing_Style = .Unix
	flags.register_flag_checker(flag_checker)
	flags.parse_or_exit(&opts, os.args, style)
	return opts
}

read_input :: proc(input_file: ^os.File) -> string {
	input, err := os.read_entire_file(input_file, context.temp_allocator)
	if err != nil {
		log.error("Failed to read input file:", os.error_string(err))
		os.exit(1)
	}
	return strings.trim(string(input), "\r\n\t ")
}

get_input_file :: proc(opts: Opts) -> ^os.File {
	// if the user specified a file, use that
	if opts.file != nil {
		return opts.file
	}

	// try the default path of current_dir/res/dayXX.txt
	path_buf := [15]u8{}
	input_path := fmt.bprintf(path_buf[:], "./res/day%02d.txt", opts.day)
	f, err := os.open(input_path)
	if f != nil && err == nil {
		return f
	}

	// try use piped stdin
	if !os.is_tty(os.stdin) {
		return os.stdin
	}

	log.error("Failed to open input file:", os.error_string(err))
	os.exit(1)
}
