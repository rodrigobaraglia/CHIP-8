# CHIP-8 Instruction Set Reference

This document provides a technical breakdown of the 16-bit opcodes used by the CHIP-8 interpreter.

## Naming Conventions

- **X**: The second nibble of the opcode. Used to look up one of the 16 registers (V0 to VF).
- **Y**: The third nibble of the opcode. Also used to look up a register (V0 to VF).
- **N**: The fourth nibble. A 4-bit constant value.
- **NN**: The second byte (8 bits). An immediate 8-bit constant value.
- **NNN**: The last 12 bits. A 12-bit memory address.

---

## 1. Control Flow (Jumps and Subroutines)

| Opcode | Mnemonic        | Description                                                 |
| :----- | :-------------- | :---------------------------------------------------------- |
| `00EE` | **RET**         | Return from a subroutine. Pops the PC from the stack.       |
| `1NNN` | **JP addr**     | Unconditional jump to address `NNN`.                        |
| `2NNN` | **CALL addr**   | Call subroutine at `NNN`. Pushes current PC onto the stack. |
| `BNNN` | **JP V0, addr** | Jump to address `NNN + V0`.                                 |

## 2. Conditional Branching (Skips)

_Note: If the condition is met, the PC is incremented by 2 (skipping the next instruction)._

| Opcode | Mnemonic         | Condition           |
| :----- | :--------------- | :------------------ |
| `3XNN` | **SE Vx, byte**  | Skip if `VX == NN`. |
| `4XNN` | **SNE Vx, byte** | Skip if `VX != NN`. |
| `5XY0` | **SE Vx, Vy**    | Skip if `VX == VY`. |
| `9XY0` | **SNE Vx, Vy**   | Skip if `VX != VY`. |

## 3. Data Movement and Basic Arithmetic

| Opcode | Mnemonic         | Operation                                        |
| :----- | :--------------- | :----------------------------------------------- |
| `6XNN` | **LD Vx, byte**  | `VX = NN`                                        |
| `7XNN` | **ADD Vx, byte** | `VX = VX + NN` (Does NOT affect the carry flag). |
| `8XY0` | **LD Vx, Vy**    | `VX = VY`                                        |
| `ANNN` | **LD I, addr**   | `I = NNN` (Set index register).                  |

## 4. Logical and Mathematical Operations (Family 8)

_Note: These instructions affect the `VF` register (Carry/Borrow/Flag)._

| Opcode | Mnemonic        | Operation                                            |
| :----- | :-------------- | :--------------------------------------------------- |
| `8XY1` | **OR Vx, Vy**   | `VX = VX OR VY` (Bitwise OR).                        |
| `8XY2` | **AND Vx, Vy**  | `VX = VX AND VY` (Bitwise AND).                      |
| `8XY3` | **XOR Vx, Vy**  | `VX = VX XOR VY` (Bitwise XOR).                      |
| `8XY4` | **ADD Vx, Vy**  | `VX = VX + VY`. `VF = 1` if carry (> 255), else 0.   |
| `8XY5` | **SUB Vx, Vy**  | `VX = VX - VY`. `VF = 1` if NO borrow, else 0.       |
| `8XY6` | **SHR Vx**      | Shift `VX` right 1 bit. `VF` stores the dropped bit. |
| `8XY7` | **SUBN Vx, Vy** | `VX = VY - VX`. `VF = 1` if NO borrow, else 0.       |
| `8XYE` | **SHL Vx**      | Shift `VX` left 1 bit. `VF` stores the dropped bit.  |

## 5. Graphics and Input

| Opcode | Mnemonic          | Description                                                       |
| :----- | :---------------- | :---------------------------------------------------------------- |
| `00E0` | **CLS**           | Clear the display.                                                |
| `DXYN` | **DRW Vx, Vy, n** | Draw sprite at `(VX, VY)` with height `N`. `VF = 1` on collision. |
| `EX9E` | **SKP Vx**        | Skip if key in `VX` is pressed.                                   |
| `EXA1` | **SKNP Vx**       | Skip if key in `VX` is NOT pressed.                               |

## 6. System Functions (Family F)

| Opcode | Mnemonic       | Operation                                                     |
| :----- | :------------- | :------------------------------------------------------------ |
| `FX07` | **LD Vx, DT**  | `VX = Delay Timer`                                            |
| `FX0A` | **LD Vx, K**   | Wait for key press and store key value in `VX`.               |
| `FX15` | **LD DT, Vx**  | `Delay Timer = VX`                                            |
| `FX18` | **LD ST, Vx**  | `Sound Timer = VX`                                            |
| `FX1E` | **ADD I, Vx**  | `I = I + VX`                                                  |
| `FX29` | **LD F, Vx**   | `I` points to the font character in `VX`.                     |
| `FX33` | **LD B, Vx**   | Store BCD representation of `VX` at `I, I+1, I+2`.            |
| `FX55` | **LD [I], Vx** | Store registers `V0` through `VX` in memory starting at `I`.  |
| `FX65` | **LD Vx, [I]** | Fill registers `V0` through `VX` from memory starting at `I`. |
