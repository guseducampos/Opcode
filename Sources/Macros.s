.macro FUNCTION name
    .text
    .p2align 2
\name:
.endm

.macro ENTER local_bytes=0
    stp x29, x30, [sp, #-144]!
    mov x29, sp
    stp x19, x20, [sp, #16]
    stp x21, x22, [sp, #32]
    stp x23, x24, [sp, #48]
    stp x25, x26, [sp, #64]
    stp d8, d9, [sp, #80]
    stp d10, d11, [sp, #96]
    stp d12, d13, [sp, #112]
    stp d14, d15, [sp, #128]
    .if \local_bytes
    sub sp, sp, #\local_bytes
    .endif
.endm

.macro LEAVE
    mov sp, x29
    ldp d14, d15, [sp, #128]
    ldp d12, d13, [sp, #112]
    ldp d10, d11, [sp, #96]
    ldp d8, d9, [sp, #80]
    ldp x25, x26, [sp, #64]
    ldp x23, x24, [sp, #48]
    ldp x21, x22, [sp, #32]
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #144
    ret
.endm

.macro LOAD_ADDRESS register, symbol
    adrp \register, \symbol@PAGE
    add \register, \register, \symbol@PAGEOFF
.endm

.macro LOAD_VALUE register, symbol
    adrp \register, \symbol@PAGE
    ldr \register, [\register, \symbol@PAGEOFF]
.endm

.macro STORE_GLOBAL register, symbol
    adrp x16, \symbol@PAGE
    str \register, [x16, \symbol@PAGEOFF]
.endm

.macro LOAD_DOUBLE_AT register, symbol
    adrp x16, \symbol@PAGE
    ldr \register, [x16, \symbol@PAGEOFF]
.endm

.macro LOAD_DOUBLE register, value
    .section __TEXT,__literal8,8byte_literals
    .p2align 3
1:
    .double \value
    .text
    adrp x16, 1b@PAGE
    ldr \register, [x16, 1b@PAGEOFF]
.endm

.macro LOAD_EXTERNAL_ADDRESS register, symbol
    adrp \register, \symbol@GOTPAGE
    ldr \register, [\register, \symbol@GOTPAGEOFF]
.endm

.macro LOAD_EXTERNAL_OBJECT register, symbol
    LOAD_EXTERNAL_ADDRESS \register, \symbol
    ldr \register, [\register]
.endm

.macro LOAD_EXTERNAL_DOUBLE register, symbol
    LOAD_EXTERNAL_ADDRESS x16, \symbol
    ldr \register, [x16]
.endm

.macro SELECTOR label, name
    .section __TEXT,__objc_methname,cstring_literals
L_method_name_\label:
    .asciz "\name"
    .section __DATA,__objc_selrefs,literal_pointers,no_dead_strip
    .p2align 3
L_selector_\label:
    .quad L_method_name_\label
.endm

.macro IMPORT_CLASS name
    .section __DATA,__objc_classrefs,regular,no_dead_strip
    .p2align 3
L_class_\name:
    .quad _OBJC_CLASS_$_\name
.endm

.macro LOAD_CLASS register, name
    LOAD_VALUE \register, L_class_\name
.endm

.macro SEND selector
    LOAD_VALUE x1, L_selector_\selector
    bl _objc_msgSend
.endm

.macro SEND_TO receiver, selector
    mov x0, \receiver
    SEND \selector
.endm

.macro TAIL_SEND selector
    LOAD_VALUE x1, L_selector_\selector
    b _objc_msgSend
.endm

.macro SEND_SUPER receiver, class, selector
    LOAD_CLASS x16, \class
    stp \receiver, x16, [sp]
    mov x0, sp
    LOAD_VALUE x1, L_selector_\selector
    bl _objc_msgSendSuper2
.endm

.macro STRING label, text
    .section __TEXT,__cstring,cstring_literals
L_characters_\label:
    .asciz "\text"
L_characters_end_\label:
    .section __DATA,__cfstring
    .p2align 3
\label:
    .quad ___CFConstantStringClassReference
    .long 0x7c8
    .long 0
    .quad L_characters_\label
    .quad L_characters_end_\label - L_characters_\label - 1
.endm

.macro DEFINE_PROTOCOL name, inherited_protocols=0
    .section __TEXT,__objc_classname,cstring_literals
L_protocol_name_\name:
    .asciz "\name"

    .section __DATA,__data
    .private_extern __OBJC_PROTOCOL_$_\name
    .globl __OBJC_PROTOCOL_$_\name
    .weak_definition __OBJC_PROTOCOL_$_\name
    .p2align 3
__OBJC_PROTOCOL_$_\name:
    .quad 0
    .quad L_protocol_name_\name
    .quad \inherited_protocols
    .quad 0
    .quad 0
    .quad 0
    .quad 0
    .quad 0
    .long 96
    .long 0
    .quad 0
    .quad 0
    .quad 0

    .section __DATA,__objc_protolist,coalesced,no_dead_strip
    .private_extern __OBJC_LABEL_PROTOCOL_$_\name
    .globl __OBJC_LABEL_PROTOCOL_$_\name
    .weak_definition __OBJC_LABEL_PROTOCOL_$_\name
    .p2align 3
__OBJC_LABEL_PROTOCOL_$_\name:
    .quad __OBJC_PROTOCOL_$_\name
.endm

.macro PROTOCOL_LIST label, protocol
    .section __DATA,__objc_const
    .p2align 3
\label:
    .quad 1
    .quad __OBJC_PROTOCOL_$_\protocol
    .quad 0
.endm

.macro DEFINE_CLASS name, superclass, adopted_protocols=0
    .section __TEXT,__objc_classname,cstring_literals
L_class_name_\name:
    .asciz "\name"

    .section __DATA,__objc_const
    .p2align 3
__OBJC_METACLASS_RO_$_\name:
    .long 1
    .long 40
    .long 40
    .long 0
    .quad 0
    .quad L_class_name_\name
    .quad 0
    .quad 0
    .quad 0
    .quad 0
    .quad 0

    .p2align 3
__OBJC_CLASS_RO_$_\name:
    .long 0
    .long 8
    .long 8
    .long 0
    .quad 0
    .quad L_class_name_\name
    .quad __OBJC_$_INSTANCE_METHODS_\name
    .quad \adopted_protocols
    .quad 0
    .quad 0
    .quad 0

    .section __DATA,__objc_data
    .globl _OBJC_METACLASS_$_\name
    .p2align 3
_OBJC_METACLASS_$_\name:
    .quad _OBJC_METACLASS_$_NSObject
    .quad _OBJC_METACLASS_$_\superclass
    .quad __objc_empty_cache
    .quad 0
    .quad __OBJC_METACLASS_RO_$_\name

    .globl _OBJC_CLASS_$_\name
    .p2align 3
_OBJC_CLASS_$_\name:
    .quad _OBJC_METACLASS_$_\name
    .quad _OBJC_CLASS_$_\superclass
    .quad __objc_empty_cache
    .quad 0
    .quad __OBJC_CLASS_RO_$_\name

    .section __DATA,__objc_classlist,regular,no_dead_strip
    .p2align 3
    .quad _OBJC_CLASS_$_\name

    IMPORT_CLASS \name
.endm

.macro BEGIN_METHODS class
    .section __DATA,__objc_const
    .p2align 3
__OBJC_$_INSTANCE_METHODS_\class:
    .long 24
    .long (L_methods_end_\class - L_methods_start_\class) / 24
L_methods_start_\class:
.endm

.macro METHOD selector, types, implementation
    .section __TEXT,__objc_methtype,cstring_literals
1:
    .asciz "\types"
    .section __DATA,__objc_const
    .quad L_method_name_\selector
    .quad 1b
    .quad \implementation
.endm

.macro END_METHODS class
    .section __DATA,__objc_const
L_methods_end_\class:
.endm

.macro PROPERTY selector, value
    .quad L_selector_\selector
    .double \value
.endm
