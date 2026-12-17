.set ITEM_MNEMONIC, 0
.set ITEM_SUMMARY, 8
.set ITEM_SYMBOL, 16
.set ITEM_EXAMPLE, 24
.set ITEM_EXPLANATION, 32
.set ITEM_RED, 40
.set ITEM_GREEN, 48
.set ITEM_BLUE, 56
.set ITEM_SIZE_SHIFT, 6
.set CATALOG_ITEM_COUNT, 0

.macro CATALOG_ITEM mnemonic, summary, symbol, example, explanation, red, green, blue
    STRING catalog_mnemonic_\mnemonic, "\mnemonic"
    STRING catalog_summary_\mnemonic, "\summary"
    STRING catalog_symbol_\mnemonic, "\symbol"
    STRING catalog_example_\mnemonic, "\example"
    STRING catalog_explanation_\mnemonic, "\explanation"
    .section __DATA,__const
    .quad catalog_mnemonic_\mnemonic
    .quad catalog_summary_\mnemonic
    .quad catalog_symbol_\mnemonic
    .quad catalog_example_\mnemonic
    .quad catalog_explanation_\mnemonic
    .double \red
    .double \green
    .double \blue
    .set CATALOG_ITEM_COUNT, CATALOG_ITEM_COUNT + 1
.endm

    .section __DATA,__const
    .p2align 3
catalog_items:

CATALOG_ITEM mov, "Copy a value into a register", "arrow.right.square.fill", "mov x0, x1", "The workhorse. Copies a register or a small constant into another register. Most forms are aliases that the assembler quietly turns into orr, movz or movn.", 0.20, 0.52, 0.96

CATALOG_ITEM add, "Add two operands", "plus.square.fill", "add x0, x1, #16", "Adds a register or a 12-bit immediate. The adds form also updates the condition flags, which is how most comparisons really happen.", 0.18, 0.72, 0.45

CATALOG_ITEM sub, "Subtract, or grow the stack", "minus.square.fill", "sub sp, sp, #32", "Subtracts a register or an immediate. Subtracting from sp is how a function reserves room for its locals, because the stack grows downward.", 0.95, 0.45, 0.20

CATALOG_ITEM ldr, "Load from memory", "tray.and.arrow.down.fill", "ldr x0, [x1, #8]", "Reads a value from memory into a register. The address is a base register plus an offset, with optional pre- or post-increment for walking arrays.", 0.56, 0.36, 0.93

CATALOG_ITEM str, "Store to memory", "tray.and.arrow.up.fill", "str x0, [sp, #16]", "Writes a register to memory using the same addressing modes as ldr. Together they are the only way data moves between registers and RAM.", 0.93, 0.30, 0.52

CATALOG_ITEM stp, "Store a pair of registers", "square.stack.3d.up.fill", "stp x29, x30, [sp, #-16]!", "Stores two registers side by side in one instruction. Nearly every function opens with it to save the frame pointer and the return address.", 0.10, 0.66, 0.75

CATALOG_ITEM adrp, "Address of a 4 KB page", "map.fill", "adrp x0, label@PAGE", "Computes the page address of a symbol relative to the program counter. Pair it with an add or ldr for the low 12 bits to reach anything within 4 GB.", 0.85, 0.62, 0.10

CATALOG_ITEM bl, "Branch with link", "arrow.turn.up.right", "bl _objc_msgSend", "Calls a function: jumps to the target and leaves the return address in x30. Every Objective-C message in this app is one bl to objc_msgSend.", 0.94, 0.26, 0.26

CATALOG_ITEM ret, "Return to the caller", "arrow.uturn.backward.circle.fill", "ret", "Jumps to the address in x30, the link register. It behaves like br but tells the branch predictor that this is a function return.", 0.40, 0.45, 0.95

CATALOG_ITEM cbz, "Branch if zero", "arrow.triangle.branch", "cbz x0, done", "Compares a register with zero and branches in a single instruction, without touching the condition flags. Perfect for nil checks.", 0.20, 0.70, 0.60

CATALOG_ITEM cmp, "Compare and set flags", "scalemass.fill", "cmp x0, #2", "An alias for subs that throws the result away and keeps only the N, Z, C and V flags. A conditional branch such as b.eq reads them next.", 0.80, 0.40, 0.85

CATALOG_ITEM fmov, "Move a floating-point value", "function", "fmov d0, #1.0", "Moves bits between floating-point registers, or between them and general registers, without converting. CGFloat arguments travel in d0 through d7.", 0.98, 0.55, 0.15

CATALOG_ITEM svc, "Call into the kernel", "bolt.fill", "svc #0x80", "Raises a supervisor call exception, handing control to the kernel. Every system call bottoms out in one of these.", 0.90, 0.20, 0.40

CATALOG_ITEM nop, "Do nothing, precisely", "moon.zzz.fill", "nop", "Occupies four bytes and one cycle, and changes nothing. Useful for alignment, patching, and feeling calm.", 0.45, 0.50, 0.58

    .zerofill __DATA,__bss,selected_item_index,8,3

FUNCTION selected_catalog_item
    LOAD_VALUE x9, selected_item_index
    LOAD_ADDRESS x0, catalog_items
    add x0, x0, x9, lsl #ITEM_SIZE_SHIFT
    ret

FUNCTION catalog_item_color
    fmov d3, d0
    ldp d0, d1, [x0, #ITEM_RED]
    ldr d2, [x0, #ITEM_BLUE]
    LOAD_CLASS x0, UIColor
    TAIL_SEND colorWithRed_green_blue_alpha_
