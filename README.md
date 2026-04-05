# Parameterizable Arithmetic Logic Unit (ALU) in Verilog

A parameterizable, synthesizable RTL implementation of a 16-bit Arithmetic Logic Unit written in Verilog. Supports 16 operations across arithmetic, logical, shift, and comparison categories, with a 4-bit status register for overflow, carry-out, sign, and divide-by-zero flags. Width is configurable via a parameter, making it adaptable for integration into larger datapath designs.

---

## Module Overview

**Module:** `arithmetic_logic_unit`  
**Default Width:** 16-bit (configurable via `WIDTH` parameter)  
**File:** `16_bit_ALU.v`

### Ports

| Port | Direction | Width | Description |
|------|-----------|-------|-------------|
| `a` | Input | `WIDTH` | Operand A |
| `b` | Input | `WIDTH` | Operand B |
| `opcode` | Input | 4 | Operation select |
| `out_num` | Output | `WIDTH` | Result |
| `status` | Output | 4 | `{overflow, carryout, sign, dividebyzero}` |

### Status Flags

| Bit | Flag | Set When |
|-----|------|----------|
| `[3]` | Overflow | MUL result exceeds `WIDTH` bits |
| `[2]` | Carry-out | ADD produces a carry |
| `[1]` | Sign | SUB result is negative (MSB = 1) |
| `[0]` | Divide-by-zero | DIV attempted with `b == 0` |

---

## Opcode Table

| Opcode | Mnemonic | Operation | Description |
|--------|----------|-----------|-------------|
| `4'd0` | `PASS` | `out = a` | Pass A through |
| `4'd1` | `ADD` | `out = a + b` | Unsigned addition; sets carry-out flag |
| `4'd2` | `SUB` | `out = a - b` | Unsigned subtraction; sets sign flag |
| `4'd3` | `DIV` | `out = a / b` | Integer division; sets divide-by-zero flag, returns `0xFFFF` on `b=0` |
| `4'd4` | `MUL` | `out = (a * b)[WIDTH-1:0]` | Multiplication (lower half); sets overflow if upper half is non-zero |
| `4'd5` | `REM` | `out = a % b` | Remainder |
| `4'd6` | `COM` | `1/2/3` | Compare: `1` if equal, `2` if `a > b`, `3` if `a < b` |
| `4'd7` | `RS_B` | `out = a >> b` | Logical right shift |
| `4'd8` | `LS_B` | `out = a << b` | Logical left shift |
| `4'd9` | `NOT` | `out = ~a` | Bitwise NOT |
| `4'd10` | `OR` | `out = a \| b` | Bitwise OR |
| `4'd11` | `AND` | `out = a & b` | Bitwise AND |
| `4'd12` | `XOR` | `out = a ^ b` | Bitwise XOR |
| `4'd13` | `XNOR` | `out = a ~^ b` | Bitwise XNOR |
| `4'd14` | `ARS` | `out = a >>> b` | Arithmetic right shift (sign-extending) |
| `4'd15` | `CLR` | `out = 0` | Clear output |

---

## Simulation

Requires [Icarus Verilog](https://github.com/steveicarus/iverilog) and [GTKWave](https://gtkwave.sourceforge.net/).

```bash
# Compile
iverilog -o sim.out 16_bit_ALU.v testbench.v

# Simulate
vvp sim.out

# View waveforms
gtkwave sim.vcd
```

### Testbench Strategy

The testbench (`testbench.v`) runs **100 randomized iterations**, cycling through all 16 opcodes on each pass — 1,600 operation checks total. Operands `a` and `b` are driven by `$urandom_range(0, 65535)` every 32 ns. Each result is verified inline against a reference expression, with the console printing `output correct` on a pass or a full diagnostic line (time, operands, opcode, status, output) on a mismatch.

---

## Design Notes

- Fully combinational (`always @(*)`) — no clock, no flip-flops.
- `default_nettype none` enforced to catch implicit wire declarations at elaboration time.
- Latch inference prevented via default assignments at the top of the `always` block.
- `mul_temp` is `2*WIDTH` bits wide to capture the full product before truncation.
- `/* verilator lint_off DECLFILENAME */` included for multi-module files in Verilator lint flows.
- Width is parameterized; instantiate at a different width with `#(.WIDTH(8))` or `#(.WIDTH(32))`.

---

## What I Learnt

- **Parameterized design:** Using `parameter` to make the datapath width configurable at instantiation, so the same module works as an 8-bit, 16-bit, or 32-bit ALU without touching the RTL.
- **Latch prevention:** Assigning defaults to all outputs at the top of a combinational `always` block ensures every branch drives every signal, preventing unintended latch inference in synthesis.
- **Overflow detection in multiplication:** A single-width register silently truncates a product. Widening `mul_temp` to `2*WIDTH` bits makes the upper half explicitly visible, so overflow can be flagged correctly via a reduction OR.
- **Status flag encoding:** Packing multiple condition flags into a single bus (`{overflow, carryout, sign, dividebyzero}`) and documenting the bit positions is a small but important discipline — ambiguous flag ordering is a common source of integration bugs.
- **Arithmetic vs. logical shift:** `>>` zero-fills from the MSB; `>>>` sign-extends. The distinction only matters in a signed context, but encoding both as separate opcodes makes the ALU explicit about intent.
- **Self-checking testbench structure:** Driving inputs from `$urandom_range` and verifying against a parallel reference expression in the testbench (rather than hand-checking waveforms) scales to hundreds of test vectors and catches regressions automatically.
- **`default_nettype none`:** Declaring this at the top of every file turns undeclared net references into elaboration errors instead of silent `wire` inferences — a disciplined habit that pays off in larger designs.

---

## Repository Structure

```
.
├── src/                        # RTL source
    ├── 16_bit_ALU.v            # Verilog source code for this arithmetic logic unit
    └── netlist.v               # Gate-Level netlist generated using yosys
└── test/                       # Self-checking testbench with randomized stimulus
    └── testbench.v            
└── Images/                     # Pdf schematic generated my amd vivado software post elaboration
    ├── schematic.pdf
    └── schematic_netlist.v
```
