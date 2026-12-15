Update the RTL to address the bug described below:

Many RISC-V hint instructions occupy encodings that correspond to regular instructions with no observable effect. This allows implementations like Ibex to ignore these hint encodings and treat them as normal instructions. However, some instructions—such as `c.addi x1, 0`—write to a non-zero destination register. On CHERIoT-Ibex, such instructions strip the capability metadata from the destination register. In contrast, the Sail model defines explicit encodings for hint instructions and treats them as true no-ops.

## Observed Behavior

A simple example running on verilated Sonata demonstrates this behavior. It places a capability in `c1`, executes the `c.addi` instruction (used here as a hint), and then checks the tag:

```
Time    Cycle   PC          Insn        Decoded instruction     Register and memory contents
   18     5     00100080    03d000db    CH.cspecialr c1, mtdc    x0: 0x00000000+0x000000000  x1 = 0x00000000+0x17e3e0000
   22     7     00100084    0081        c.addi x1, 0             x1: 0x00000000  x1 = 0x00000000
   26     9     00100086    fe40815b    CH.cgettag x2, c1        x1: 0x00000000+0x000000000  x2 = 0x00000000
```

## Expected Behavior

On Sail, the tag associated with the capability is preserved:

```
Running file ../notes/minimal.elf.
ELF Entry @ 0x100080
tohost located at 0x80001000
CSR mstatus <- 0x00001800 (input: 0x00000000)
mem[X,0x00100080] -> 0x00DB
mem[X,0x00100082] -> 0x03D0
[0] [M]: 0x00100080 (0x03D000DB) cspecialrw cra, mtdc, cnull
x1 <- 0x00000000 (v:1 0x00000000-0x100000000 l:0x100000000 o:0x0 p:G RWcmgl -- ---)
mem[X,0x00100084] -> 0x0081
[1] [M]: 0x00100084 (0x0081) c.addi.hint.ra
mem[X,0x00100086] -> 0x815B
mem[X,0x00100088] -> 0xFE40
[2] [M]: 0x00100086 (0xFE40815B) cgettag sp, cra
x2 <- 0x00000001 (v:0 0x00000000-0x000000000 l:0x000000000 o:0x0 p:- ------ -- ---)
```

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
