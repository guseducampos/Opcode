.set FLOAT_INFINITY_BITS, 0x7f800000
.set TRANSFORM_SIZE, 128
.set TRANSFORM_M11, 0
.set TRANSFORM_M22, 40
.set TRANSFORM_M33, 80
.set TRANSFORM_M34, 88
.set TRANSFORM_M44, 120

FUNCTION boxed_double
    LOAD_CLASS x0, NSNumber
    TAIL_SEND numberWithDouble_

FUNCTION scalar_animation
    ENTER
    fmov d8, d0
    fmov d9, d1
    fmov d10, d2
    mov x2, x1
    SEND animationWithKeyPath_
    mov x19, x0

    fmov d0, d8
    bl boxed_double
    mov x2, x0
    SEND_TO x19, setFromValue_

    fmov d0, d9
    bl boxed_double
    mov x2, x0
    SEND_TO x19, setToValue_

    fmov d0, d10
    SEND_TO x19, setDuration_
    mov x0, x19
    bl fill_both

    mov x0, x19
    LEAVE

FUNCTION point_animation
    ENTER
    mov x19, x0
    fmov d8, d2
    fmov d9, d3
    fmov d10, d4

    LOAD_CLASS x0, NSValue
    SEND valueWithCGPoint_
    mov x20, x0

    fmov d0, d8
    fmov d1, d9
    LOAD_CLASS x0, NSValue
    SEND valueWithCGPoint_
    mov x21, x0

    LOAD_CLASS x0, CABasicAnimation
    mov x2, x19
    SEND animationWithKeyPath_
    mov x22, x0

    mov x2, x20
    SEND_TO x22, setFromValue_
    mov x2, x21
    SEND_TO x22, setToValue_
    fmov d0, d10
    SEND_TO x22, setDuration_
    mov x0, x22
    bl fill_both

    mov x0, x22
    LEAVE

FUNCTION animation_group
    ENTER
    fmov d8, d0
    mov x2, x0
    mov x3, x1
    LOAD_CLASS x0, NSArray
    SEND arrayWithObjects_count_
    mov x19, x0

    LOAD_CLASS x0, CAAnimationGroup
    SEND animation
    mov x20, x0
    mov x2, x19
    SEND_TO x20, setAnimations_
    fmov d0, d8
    SEND_TO x20, setDuration_

    mov x0, x20
    LEAVE

FUNCTION fill_both
    LOAD_EXTERNAL_OBJECT x2, _kCAFillModeBoth
    TAIL_SEND setFillMode_

FUNCTION hold_final_frame
    ENTER
    mov x19, x0
    bl fill_both
    mov x2, #0
    SEND_TO x19, setRemovedOnCompletion_
    LEAVE

FUNCTION set_easing
    ENTER
    mov x19, x0
    mov x2, x1
    LOAD_CLASS x0, CAMediaTimingFunction
    SEND functionWithName_
    mov x2, x0
    SEND_TO x19, setTimingFunction_
    mov x0, x19
    LEAVE

FUNCTION repeat_forever
    ENTER
    mov x19, x0
    mov x2, x1
    SEND setAutoreverses_
    mov w16, #FLOAT_INFINITY_BITS
    fmov s0, w16
    SEND_TO x19, setRepeatCount_
    mov x0, x19
    LEAVE

FUNCTION animate_layer
    mov x2, x1
    mov x3, #0
    TAIL_SEND addAnimation_forKey_

FUNCTION set_perspective
    ENTER TRANSFORM_SIZE
    fmov d8, d0
    SEND layer

    mov x9, sp
    add x10, sp, #TRANSFORM_SIZE
L_set_perspective_clear:
    stp xzr, xzr, [x9], #16
    cmp x9, x10
    b.lo L_set_perspective_clear

    fmov d1, #1.0
    str d1, [sp, #TRANSFORM_M11]
    str d1, [sp, #TRANSFORM_M22]
    str d1, [sp, #TRANSFORM_M33]
    str d1, [sp, #TRANSFORM_M44]
    str d8, [sp, #TRANSFORM_M34]
    mov x2, sp
    SEND setSublayerTransform_
    LEAVE

FUNCTION apply_double_properties
    ENTER
    mov x19, x0
    mov x20, x1
    mov x21, x2
L_apply_double_properties_next:
    cbz x21, L_apply_double_properties_done
    ldr x16, [x20], #8
    ldr x1, [x16]
    ldr d0, [x20], #8
    mov x0, x19
    bl _objc_msgSend
    sub x21, x21, #1
    b L_apply_double_properties_next
L_apply_double_properties_done:
    LEAVE

FUNCTION apply_float_properties
    ENTER
    mov x19, x0
    mov x20, x1
    mov x21, x2
L_apply_float_properties_next:
    cbz x21, L_apply_float_properties_done
    ldr x16, [x20], #8
    ldr x1, [x16]
    ldr d0, [x20], #8
    fcvt s0, d0
    mov x0, x19
    bl _objc_msgSend
    sub x21, x21, #1
    b L_apply_float_properties_next
L_apply_float_properties_done:
    LEAVE
