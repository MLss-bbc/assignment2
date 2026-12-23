# Assignment 2: Registers, Addressing Modes, Processor Flags, and Bitwise Operations

## A. Project Overview
This project is a NASM x86-64 assembly program (`src/register_analyzer.asm`) developed and debugged in **SASM**. The purpose of the **Register and Memory Operations Analyzer** is to demonstrate how the x86-64 processor organizes registers, accesses memory through different addressing modes, updates status flags in `RFLAGS` after arithmetic operations, and performs bitwise logic operations.

**Implemented functionality:**
- Assignment and inspection of 64-bit, 32-bit, 16-bit, and 8-bit general-purpose registers (`RAX`, `RBX`, `RCX`, `RDX` and their sub-registers).
- Observation of special-purpose registers (`RIP`, `RSP`, `RFLAGS`) during step-by-step debugging.
- Register, immediate, direct, register-indirect, based-indexed, and displacement-based memory addressing on a 64-bit integer array.
- Verification of processor flags (`ZF`, `CF`, `SF`, `OF`) using breakpoints immediately after arithmetic instructions.
- Implementation of `AND`, `OR`, `XOR`, and `NOT` bitwise operations on 8-bit values with results stored in memory.

---

## B. Register Organization

### General-Purpose Registers and Relationships
In x86-64, general-purpose registers (`RAX`, `RBX`, `RCX`, `RDX`) are 64 bits wide, and smaller legacy registers map directly to their lower bits:
- `RAX` (64-bit) → `EAX` (lower 32 bits) → `AX` (lower 16 bits) → `AH` (bits 8–15) and `AL` (bits 0–7).
- The same hierarchy applies to `RBX` (`EBX/BX/BH/BL`), `RCX` (`ECX/CX/CH/CL`), and `RDX` (`EDX/DX/DH/DL`).

**Experiment (`RAX` modifications):**
1. Loading `0x123456789ABCDEF0` into `RAX` sets all 64 bits.
2. Modifying `AL` to `0x55` replaces only the lowest byte (`0x123456789ABCDE55`).
3. Modifying `AX` to `0x1122` replaces only the lowest 16 bits (`0x123456789ABC1122`).
4. Modifying `EAX` to `0xAABBCCDD` sets the lower 32 bits and **automatically clears the upper 32 bits of `RAX`** (`0x00000000AABBCCDD`). In x86-64 architecture, writing to any 32-bit general-purpose register zero-extends into its corresponding 64-bit register to prevent false dependencies on old upper bits and simplify out-of-order CPU execution.

### Special-Purpose and Segment Registers
| Register | Purpose | Category |
| --- | --- | --- |
| `RIP` | Instruction Pointer — holds the memory address of the next instruction to execute. | Special-Purpose |
| `RFLAGS` | Processor Flags — stores status flags (`ZF`, `CF`, `SF`, `OF`, etc.) and control flags. | Special-Purpose |
| `RSP` | Stack Pointer — points to the top of the current call stack. | Special-Purpose |
| `RBP` | Base Pointer — typically used as a reference for the current stack frame. | Special-Purpose |
| `CS` | Code Segment — defines the segment containing executable code. | Segment |
| `DS` | Data Segment — defines the default segment for data access. | Segment |
| `SS` | Stack Segment — defines the segment used by the stack. | Segment |
| `ES` | Extra Segment — auxiliary data segment register. | Segment |

While general-purpose registers (`RAX`, `RBX`, `RCX`, `RDX`) are used for arithmetic and data manipulation, special-purpose registers manage execution flow, stack state, and processor status. Segment registers are kept conceptually in x86-64 flat memory mode and are not modified directly by the program.

**How `RIP` changes during execution:**
In the SASM debugger, `RIP` automatically advances after each instruction by the byte length of the executed instruction. Therefore, consecutive instructions increase `RIP` sequentially (unless a jump, call, or return alters control flow).

### Screenshots
- Register values before and after `AL`, `AX`, `EAX` modifications:
  ![Registers Before and After](docs/screenshots/registers_before_after.png)
- Observation of `RIP`, `RSP`, and `RFLAGS` in SASM:
  ![RIP RSP RFLAGS](docs/screenshots/rip_rsp_rflags.png)

---

## C. Addressing Modes

### Register and Immediate Addressing
- `mov rax, rbx` — **Register addressing**: copies the value from source register `rbx` to destination register `rax`.
- `mov rcx, 100` — **Immediate addressing**: loads the constant `100` (source) into destination register `rcx`.
- `mov rdx, 0x1234` — **Immediate addressing**: loads the hexadecimal constant `0x1234` (source) into destination register `rdx`.

Register operands read data directly from CPU registers, whereas immediate operands embed a constant value directly inside the instruction itself.

### Memory Addressing Modes (`numbers dq 10, 20, 30, 40, 50`)
Because each element is a 64-bit integer (`dq`), each element occupies **8 bytes**.

1. **Direct Memory Addressing:**
   `mov rax, [numbers]` reads the first element (`10`) directly from the memory address represented by the label `numbers`.
2. **Register Indirect Addressing:**
   `lea rbx, [numbers]` loads the starting address of the array into `rbx`. `mov rax, [rbx]` then dereferences `rbx` to read `numbers[0]` (`10`), and the result is stored in `res_indirect`.
3. **Based-Indexed Addressing:**
   `mov rax, [rbx + rcx*8]` combines a base register (`rbx` holding the array start address), an index register (`rcx = 2`), and a scale factor (`8` bytes per element) to access `numbers[2]` (`30`), storing it in `res_indexed`.
4. **Displacement and Indexed Addressing:**
   `mov rax, [numbers + rcx*8]` adds a constant displacement (`numbers`) to the scaled index (`rcx * 8`):
   - `rcx = 1` → `numbers[1]` (`20`), stored in `res_elem_1`
   - `rcx = 2` → `numbers[2]` (`30`), stored in `res_elem_2`
   - `rcx = 4` → `numbers[4]` (`50`), stored in `res_elem_4`

**Effective Address Formula:**
$$\text{Effective Address} = \text{Base} + (\text{Index} \times \text{Scale}) + \text{Displacement}$$

### Screenshots
- Memory array `numbers` and stored results in SASM:
  ![Memory Addressing](docs/screenshots/memory_array.png)

---

## D. Processor Flags

Breakpoints were placed immediately after each arithmetic instruction so subsequent instructions could not overwrite `RFLAGS`.

| Operation | Result | ZF | CF | SF | OF |
| --- | --- | --- | --- | --- | --- |
| `25 - 25` | `0` | `1` | `0` | `0` | `0` |
| `3 - 5` (16-bit) | `0xFFFE` | `0` | `1` | `1` | `0` |
| `127 + 1` (8-bit) | `0x80` | `0` | `0` | `1` | `1` |

### Flag Explanations
- **Zero Flag (`ZF`):** After `25 - 25`, the result in `RAX` is `0`, so `ZF` becomes `1`.
- **Carry Flag (`CF`):** In unsigned 16-bit subtraction `3 - 5`, the minuend is smaller than the subtrahend, causing a borrow and wrapping around to `0xFFFE`. Therefore `CF` becomes `1`.
- **Sign Flag (`SF`):** `SF` copies the most significant bit (MSB) of the result. For `0xFFFE` (bit 15 = `1`) and `0x80` (bit 7 = `1`), `SF` is `1`.
- **Overflow Flag (`OF`):** In signed 8-bit arithmetic, the maximum positive integer is `+127` (`0x7F`). Adding `1` produces `0x80` (`-128` in two's complement), flipping the sign bit unexpectedly. Thus `OF` becomes `1`.

**Difference between `CF` and `OF`:**
- `CF` tracks **unsigned** arithmetic overflow (carry out of or borrow into the MSB).
- `OF` tracks **signed** two's-complement overflow (when the mathematical result exceeds the representable signed range).

### Screenshots
- After `25 - 25` (`ZF = 1`):
  ![Flags ZF](docs/screenshots/flags_sub_zf.png)
- After `3 - 5` (`CF = 1`, `SF = 1`):
  ![Flags CF SF](docs/screenshots/flags_sub_cf.png)
- After `127 + 1` (`OF = 1`, `SF = 1`):
  ![Flags OF](docs/screenshots/flags_add_of.png)

---

## E. Bitwise Operations

Operands declared as 8-bit values: `bit_a = 0x3C`, `bit_b = 0x0F`.

| Operation | Operand A (Hex / Bin) | Operand B (Hex / Bin) | Result (Hex / Bin) |
| --- | --- | --- | --- |
| `AND` | `0x3C` / `00111100` | `0x0F` / `00001111` | `0x0C` / `00001100` |
| `OR` | `0x3C` / `00111100` | `0x0F` / `00001111` | `0x3F` / `00111111` |
| `XOR` | `0x3C` / `00111100` | `0x0F` / `00001111` | `0x33` / `00110011` |
| `NOT` | `0x3C` / `00111100` | — | `0xC3` / `11000011` |

### Explanation
- **`AND`:** Outputs `1` only where both corresponding bits are `1`. Bits `2` and `3` remain set, producing `0x0C` (useful for masking/clearing bits).
- **`OR`:** Outputs `1` if at least one corresponding bit is `1`. Bits `0–5` are set, producing `0x3F` (useful for setting bits).
- **`XOR`:** Outputs `1` only where the two corresponding bits differ. Bits `0, 1, 4, 5` differ, producing `0x33` (useful for toggling bits or clearing a register via `xor rax, rax`).
- **`NOT`:** Inverts every bit of the operand (`0` → `1`, `1` → `0`), producing `0xC3`. Unlike `AND`, `OR`, and `XOR`, the x86-64 `NOT` instruction **does not modify any processor flags** in `RFLAGS`.

### Screenshots
- Bitwise operation results in SASM:
  ![Bitwise Operations](docs/screenshots/bitwise_results.png)

---

## F. Instructions to Compile and Run

1. **Environment:** Install **SASM** (SimpleASM) configured for **NASM** and **x64** mode.
2. **Open Project:** Launch SASM and open `src/register_analyzer.asm`.
3. **Build:** Click **Build** (`Ctrl+F9` / `F9`) to assemble and link the program.
4. **Run & Debug:** Start the debugger (`F5`), place breakpoints after the register experiments, arithmetic flag instructions, and bitwise instructions, and step through with `F10`/`F8` while observing registers, `RFLAGS`, and memory values.

---

## G. Reflection

Working through this assignment gave me a much clearer understanding of how x86-64 processors actually manage data at the hardware level. Seeing the relationship between `RAX`, `EAX`, `AX`, `AH`, and `AL` in the SASM debugger made the concept of zero-extension on 32-bit writes concrete instead of purely theoretical. Using different addressing modes on a 64-bit array also showed why scaling the index by 8 bytes is essential when navigating structured data in memory.

Inspecting `RFLAGS` right after each arithmetic operation demonstrated why processor flags are critical for conditional branching, loops, and detecting unsigned borrows versus signed overflows. Bitwise operations (`AND`, `OR`, `XOR`, `NOT`) showed how individual bits can be masked, set, toggled, and inverted directly. The main challenge during implementation was remembering to place breakpoints immediately after arithmetic instructions so that later operations would not overwrite the flags before inspecting them, as well as checking memory values in the debugger using the proper operand size.