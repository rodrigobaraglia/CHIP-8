package main

import "base:runtime"
import "core:fmt"
import vmem "core:mem/virtual"
import "core:os"
import "vendor:raylib"

Cpu :: struct {
	ram:         [4096]u8,
	v:           [16]u8, // registers V0 to VF
	i:           u16, // index register
	pc:          u16, // program Counter
	stack:       [16]u16,
	sp:          u8, // stack Pointer
	delay_timer: u8,
	sound_timer: u8,
	display:     [64 * 32]bool,
	p_len:       u16,
}

OP :: enum {
	JumpToAddress           = 0x1, // unconditional jump to NNN
	CallAddress             = 0x2, // Call subroutine at NNN
	SkipIfEqual             = 0x3, // skip if equal
	SkipIfNotEqual          = 0x4, // skip if not equal
	SkipIfEqualRegisterVals = 0x5, // skip if equal register values
	LoadValToRegister       = 0x6, // load to vx
	AddValToRegister        = 0x7, // add to vx
	LoadAddressToIndex      = 0xA, // load address to index register
}

Instruction :: struct {
	op:  OP,
	x:   u16,
	y:   u16,
	n:   u8,
	nn:  u8,
	nnn: u16,
}


new_cpu :: proc() -> Cpu {
	return Cpu{pc = 0x200}
}

load_rom :: proc(cpu: ^Cpu, path: string) -> vmem.Arena {
	arena: vmem.Arena
	arena_err := vmem.arena_init_growing(&arena)
	ensure(arena_err == nil)
	arena_alloc := vmem.arena_allocator(&arena)

	rom, err := os.read_entire_file_from_path(path, arena_alloc)
	ensure(err == nil)

	start := 0x200
	for _byte, i in rom {
		cpu.ram[start + i] = _byte
	}
	cpu.p_len = u16(len(rom))
	return arena

}

// consume two bytes and combine into a single 16 bits instruction
fetch :: proc(cpu: ^Cpu) -> (u16, bool) {
	if cpu.pc >= len(cpu.ram) {
		return 0, false
	}
	high := u16(cpu.ram[cpu.pc])
	low := u16(cpu.ram[cpu.pc + 1])
	high = high << 8
	opcode := high | low
	cpu.pc += 2
	return opcode, true
}

decode :: proc(input: u16) -> Instruction {
	op := (input & 0xF000) >> 12
	x := (input & 0x0F00) >> 8
	y := (input & 0x00F0) >> 4
	n := u8(input & 0x000F)
	nn := u8(input & 0x00FF)
	nnn := input & 0x0FFF

	return Instruction{OP(op), x, y, n, nn, nnn}
}


execute :: proc(cpu: ^Cpu, i: Instruction) {
	#partial switch i.op { 	// partial until full implementation is complete
	case OP.JumpToAddress:
		cpu.pc = i.nnn
	case OP.CallAddress:
		cpu.stack[cpu.sp] = cpu.pc
		cpu.sp += 1
		cpu.pc = i.nnn
	case OP.SkipIfEqual:
		if cpu.v[i.x] == i.nn {
			cpu.pc += 2
		}
	case OP.SkipIfNotEqual:
		if cpu.v[i.x] != i.nn {
			cpu.pc += 2
		}
	case OP.SkipIfEqualRegisterVals:
		if cpu.v[i.x] != cpu.v[i.y] {
			cpu.pc += 2
		}
	case OP.LoadValToRegister:
		cpu.v[i.x] = i.nn

	case OP.AddValToRegister:
		cpu.v[i.x] += i.nn

	case OP.LoadAddressToIndex:
		cpu.i = i.nnn

	case:
		fmt.printfln("unknown opcode %v", i.op)

	}

}

main :: proc() {
	cpu := new_cpu()

	raylib.InitWindow(640, 320, "Chip-8 Emulator")
	defer raylib.CloseWindow()

	raylib.SetTargetFPS(60)

	arena := load_rom(&cpu, "test_opcode.ch8")
	defer vmem.arena_destroy(&arena)

	posY: i32 = 0
	for !raylib.WindowShouldClose() {

		opcode, ok := fetch(&cpu)
		if !ok {
			mapping := raylib.TextFormat("fetch error, CHIP-8 is out of memory")
			fmt.printfln("fetch error, CHIP-8 is out of memory")
		}
		instruction := decode(opcode)
		execute(&cpu, instruction)
		mapping := raylib.TextFormat("Instruction: %v, pc:%#X,", instruction.op, cpu.pc)
		fmt.printfln("Instruction: %v, pc:%#X", instruction.op, cpu.pc)
		raylib.BeginDrawing()
		raylib.DrawText(
			text = mapping,
			posX = 10,
			posY = posY,
			fontSize = 12,
			color = raylib.GREEN,
		)

		raylib.EndDrawing()
		posY += 10
	}
}
