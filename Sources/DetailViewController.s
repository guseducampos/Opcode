.set NEVER_LARGE_TITLE, 2
.set CONTENT_MODE_CENTER, 4
.set SYMBOL_WEIGHT_BOLD, 7
.set TEXT_ALIGNMENT_CENTER, 1
.set AXIS_VERTICAL, 1
.set STACK_ALIGNMENT_CENTER, 3
.set BITMAP_ALPHA_PREMULTIPLIED_LAST, 1
.set BLOCK_HAS_SIGNATURE, 0x40000000
.set BLOCK_CAPTURED_VIEW, 32
.set SPRING_IN_BLOCK, 0
.set SPRING_IN_TRANSFORM, 48
.set CONTENT_VIEW_COUNT, 5

    .zerofill __DATA,__bss,detail_gradient,8,3
    .zerofill __DATA,__bss,detail_bubbles,8,3

    .section __TEXT,__const
    .p2align 3
gradient_tint_alpha:
    .double 0.6
gradient_drift_duration:
    .double 4.0
bubble_tint_alpha:
    .double 0.55
bubble_image_size:
    .double 32.0
bubble_ring_inset:
    .double 3.0
bubble_ring_diameter:
    .double 26.0
bubble_ring_width:
    .double 2.5
bubble_fill_alpha:
    .double 0.3
bubble_emitter_drop:
    .double 30.0
tile_side:
    .double 150.0
tile_corner_radius:
    .double 40.0
tile_symbol_size:
    .double 68.0
tile_spin_duration:
    .double 3.2
tile_full_turn:
    .double 6.283185307179586
tile_bob_height:
    .double 10.0
tile_bob_duration:
    .double 1.1
tile_pop_start_scale:
    .double 0.01
tile_pop_duration:
    .double 1.0
content_perspective:
    .double -0.002
content_spacing:
    .double 18.0
mnemonic_font_size:
    .double 54.0
example_font_size:
    .double 17.0
spring_in_duration:
    .double 0.9
spring_in_damping:
    .double 0.55
spring_in_first_delay:
    .double 0.3
spring_in_stagger:
    .double 0.09
spring_in_start_scale:
    .double 0.6
spring_in_start_drop:
    .double 90.0

    .section __DATA,__const
    .p2align 3
bubble_float_properties:
    PROPERTY setBirthRate_, 7.0
    PROPERTY setLifetime_, 9.0
    PROPERTY setLifetimeRange_, 2.0
    PROPERTY setAlphaSpeed_, -0.09
bubble_double_properties:
    PROPERTY setVelocity_, 120.0
    PROPERTY setVelocityRange_, 60.0
    PROPERTY setEmissionLongitude_, -1.5707963267948966
    PROPERTY setEmissionRange_, 0.6
    PROPERTY setScale_, 0.55
    PROPERTY setScaleRange_, 0.35
tile_pop_spring_properties:
    PROPERTY setMass_, 1.0
    PROPERTY setStiffness_, 140.0
    PROPERTY setDamping_, 9.0

    .section __TEXT,__cstring,cstring_literals
L_spring_in_block_signature:
    .asciz "v8@?0"

    .section __DATA,__const
    .p2align 3
spring_in_block_descriptor:
    .quad 0
    .quad 40
    .quad L_spring_in_block_signature
    .quad 0

DEFINE_CLASS DetailViewController, UIViewController
BEGIN_METHODS DetailViewController
METHOD viewDidLoad, "v16@0:8", DetailViewController_viewDidLoad
METHOD viewDidLayoutSubviews, "v16@0:8", DetailViewController_viewDidLayoutSubviews
END_METHODS DetailViewController

FUNCTION DetailViewController_viewDidLoad
    ENTER 16
    mov x19, x0
    SEND_SUPER x19, DetailViewController, viewDidLoad

    bl selected_catalog_item
    mov x20, x0

    ldr x2, [x20, #ITEM_MNEMONIC]
    SEND_TO x19, setTitle_
    SEND_TO x19, navigationItem
    mov x2, #NEVER_LARGE_TITLE
    SEND setLargeTitleDisplayMode_

    SEND_TO x19, view
    mov x21, x0
    LOAD_CLASS x0, UIColor
    SEND systemBackgroundColor
    mov x2, x0
    SEND_TO x21, setBackgroundColor_
    mov x2, #1
    SEND_TO x21, setClipsToBounds_
    SEND_TO x21, layer
    mov x22, x0

    mov x0, x20
    bl make_drifting_gradient
    STORE_GLOBAL x0, detail_gradient
    mov x2, x0
    SEND_TO x22, addSublayer_

    mov x0, x20
    bl make_bubble_emitter
    STORE_GLOBAL x0, detail_bubbles
    mov x2, x0
    SEND_TO x22, addSublayer_

    mov x0, x20
    bl make_content_stack
    mov x23, x0
    mov x2, x23
    SEND_TO x21, addSubview_
    mov x0, x23
    mov x1, x21
    bl center_in_margins
    LEAVE

FUNCTION DetailViewController_viewDidLayoutSubviews
    ENTER 16
    mov x19, x0
    SEND_SUPER x19, DetailViewController, viewDidLayoutSubviews

    SEND_TO x19, view
    SEND bounds
    fmov d8, d2
    fmov d9, d3
    LOAD_VALUE x0, detail_gradient
    SEND setFrame_

    fmov d1, #0.5
    fmul d0, d8, d1
    LOAD_DOUBLE_AT d1, bubble_emitter_drop
    fadd d1, d9, d1
    LOAD_VALUE x0, detail_bubbles
    SEND setEmitterPosition_

    fmov d0, d8
    fmov d1, #1.0
    LOAD_VALUE x0, detail_bubbles
    SEND setEmitterSize_
    LEAVE

FUNCTION make_drifting_gradient
    ENTER 16
    mov x19, x0
    LOAD_CLASS x0, CAGradientLayer
    SEND layer
    mov x20, x0

    mov x0, x19
    LOAD_DOUBLE_AT d0, gradient_tint_alpha
    bl catalog_item_color
    SEND CGColor
    str x0, [sp]
    LOAD_CLASS x0, UIColor
    SEND systemBackgroundColor
    SEND CGColor
    str x0, [sp, #8]
    LOAD_CLASS x0, NSArray
    mov x2, sp
    mov x3, #2
    SEND arrayWithObjects_count_
    mov x2, x0
    SEND_TO x20, setColors_

    LOAD_ADDRESS x0, key_gradient_start
    movi d0, #0
    movi d1, #0
    fmov d2, #1.0
    movi d3, #0
    bl make_drift_animation
    mov x1, x0
    mov x0, x20
    bl animate_layer

    LOAD_ADDRESS x0, key_gradient_end
    fmov d0, #1.0
    fmov d1, #1.0
    movi d2, #0
    fmov d3, #1.0
    bl make_drift_animation
    mov x1, x0
    mov x0, x20
    bl animate_layer

    mov x0, x20
    LEAVE

FUNCTION make_drift_animation
    ENTER
    LOAD_DOUBLE_AT d4, gradient_drift_duration
    bl point_animation
    LOAD_EXTERNAL_OBJECT x1, _kCAMediaTimingFunctionEaseInEaseOut
    bl set_easing
    mov x1, #1
    bl repeat_forever
    LEAVE

FUNCTION make_bubble_emitter
    ENTER 16
    mov x19, x0
    LOAD_CLASS x0, CAEmitterCell
    SEND emitterCell
    mov x20, x0

    bl make_bubble_image
    mov x21, x0
    mov x2, x21
    SEND_TO x20, setContents_
    mov x0, x21
    bl _CGImageRelease

    mov x0, x19
    LOAD_DOUBLE_AT d0, bubble_tint_alpha
    bl catalog_item_color
    SEND CGColor
    mov x2, x0
    SEND_TO x20, setColor_

    mov x0, x20
    LOAD_ADDRESS x1, bubble_float_properties
    mov x2, #4
    bl apply_float_properties
    mov x0, x20
    LOAD_ADDRESS x1, bubble_double_properties
    mov x2, #6
    bl apply_double_properties

    LOAD_CLASS x0, CAEmitterLayer
    SEND layer
    mov x21, x0
    LOAD_EXTERNAL_OBJECT x2, _kCAEmitterLayerLine
    SEND setEmitterShape_
    str x20, [sp]
    LOAD_CLASS x0, NSArray
    mov x2, sp
    mov x3, #1
    SEND arrayWithObjects_count_
    mov x2, x0
    SEND_TO x21, setEmitterCells_

    mov x0, x21
    LEAVE

FUNCTION make_bubble_image
    ENTER
    bl _CGColorSpaceCreateDeviceRGB
    mov x19, x0

    LOAD_DOUBLE_AT d0, bubble_image_size
    fcvtzu x1, d0
    mov x0, #0
    mov x2, x1
    mov x3, #8
    mov x4, #0
    mov x5, x19
    mov w6, #BITMAP_ALPHA_PREMULTIPLIED_LAST
    bl _CGBitmapContextCreate
    mov x20, x0

    LOAD_DOUBLE_AT d8, bubble_ring_inset
    LOAD_DOUBLE_AT d9, bubble_ring_diameter

    mov x0, x20
    fmov d0, #1.0
    fmov d1, #1.0
    fmov d2, #1.0
    LOAD_DOUBLE_AT d3, bubble_fill_alpha
    bl _CGContextSetRGBFillColor
    mov x0, x20
    fmov d0, d8
    fmov d1, d8
    fmov d2, d9
    fmov d3, d9
    bl _CGContextFillEllipseInRect

    mov x0, x20
    fmov d0, #1.0
    fmov d1, #1.0
    fmov d2, #1.0
    fmov d3, #1.0
    bl _CGContextSetRGBStrokeColor
    mov x0, x20
    LOAD_DOUBLE_AT d0, bubble_ring_width
    bl _CGContextSetLineWidth
    mov x0, x20
    fmov d0, d8
    fmov d1, d8
    fmov d2, d9
    fmov d3, d9
    bl _CGContextStrokeEllipseInRect

    mov x0, x20
    bl _CGBitmapContextCreateImage
    mov x21, x0
    mov x0, x20
    bl _CGContextRelease
    mov x0, x19
    bl _CGColorSpaceRelease

    mov x0, x21
    LEAVE

FUNCTION make_icon_tile
    ENTER
    mov x19, x0

    LOAD_CLASS x0, UIImageSymbolConfiguration
    LOAD_DOUBLE_AT d0, tile_symbol_size
    mov x2, #SYMBOL_WEIGHT_BOLD
    SEND configurationWithPointSize_weight_
    mov x3, x0
    ldr x2, [x19, #ITEM_SYMBOL]
    LOAD_CLASS x0, UIImage
    SEND systemImageNamed_withConfiguration_
    mov x20, x0
    LOAD_CLASS x0, UIImageView
    SEND alloc
    mov x2, x20
    SEND initWithImage_
    SEND autorelease
    mov x20, x0

    mov x2, #CONTENT_MODE_CENTER
    SEND_TO x20, setContentMode_
    LOAD_CLASS x0, UIColor
    SEND whiteColor
    mov x2, x0
    SEND_TO x20, setTintColor_
    mov x0, x19
    fmov d0, #1.0
    bl catalog_item_color
    mov x2, x0
    SEND_TO x20, setBackgroundColor_

    mov x0, x20
    LOAD_ADDRESS x1, L_selector_widthAnchor
    bl pin_to_tile_side
    mov x0, x20
    LOAD_ADDRESS x1, L_selector_heightAnchor
    bl pin_to_tile_side

    SEND_TO x20, layer
    mov x21, x0
    LOAD_DOUBLE_AT d0, tile_corner_radius
    SEND setCornerRadius_

    bl make_tile_spin_animation
    mov x1, x0
    mov x0, x21
    bl animate_layer
    bl make_tile_bob_animation
    mov x1, x0
    mov x0, x21
    bl animate_layer
    bl make_tile_pop_animation
    mov x1, x0
    mov x0, x21
    bl animate_layer

    mov x0, x20
    LEAVE

FUNCTION pin_to_tile_side
    ENTER
    mov x19, x0
    ldr x20, [x1]
    mov x2, #0
    SEND setTranslatesAutoresizingMaskIntoConstraints_
    mov x0, x19
    mov x1, x20
    bl _objc_msgSend
    LOAD_DOUBLE_AT d0, tile_side
    SEND constraintEqualToConstant_
    mov x2, #1
    SEND setActive_
    LEAVE

FUNCTION make_tile_spin_animation
    ENTER
    LOAD_CLASS x0, CABasicAnimation
    LOAD_ADDRESS x1, key_rotation_y
    movi d0, #0
    LOAD_DOUBLE_AT d1, tile_full_turn
    LOAD_DOUBLE_AT d2, tile_spin_duration
    bl scalar_animation
    mov x1, #0
    bl repeat_forever
    LEAVE

FUNCTION make_tile_bob_animation
    ENTER
    LOAD_CLASS x0, CABasicAnimation
    LOAD_ADDRESS x1, key_translation_y
    LOAD_DOUBLE_AT d1, tile_bob_height
    fneg d0, d1
    LOAD_DOUBLE_AT d2, tile_bob_duration
    bl scalar_animation
    LOAD_EXTERNAL_OBJECT x1, _kCAMediaTimingFunctionEaseInEaseOut
    bl set_easing
    mov x1, #1
    bl repeat_forever
    LEAVE

FUNCTION make_tile_pop_animation
    ENTER
    LOAD_CLASS x0, CASpringAnimation
    LOAD_ADDRESS x1, key_scale
    LOAD_DOUBLE_AT d0, tile_pop_start_scale
    fmov d1, #1.0
    LOAD_DOUBLE_AT d2, tile_pop_duration
    bl scalar_animation
    mov x19, x0
    LOAD_ADDRESS x1, tile_pop_spring_properties
    mov x2, #3
    bl apply_double_properties
    mov x0, x19
    LEAVE

FUNCTION make_label
    ENTER
    mov x19, x0
    mov x20, x1
    mov x21, x2
    LOAD_CLASS x0, UILabel
    SEND alloc
    SEND init
    SEND autorelease
    mov x22, x0

    mov x2, x19
    SEND_TO x22, setText_
    mov x2, x20
    SEND_TO x22, setFont_
    mov x2, x21
    SEND_TO x22, setTextColor_
    mov x2, #0
    SEND_TO x22, setNumberOfLines_
    mov x2, #TEXT_ALIGNMENT_CENTER
    SEND_TO x22, setTextAlignment_

    mov x0, x22
    LEAVE

FUNCTION monospaced_font
    LOAD_CLASS x0, UIFont
    TAIL_SEND monospacedSystemFontOfSize_weight_

FUNCTION text_style_font
    mov x2, x0
    LOAD_CLASS x0, UIFont
    TAIL_SEND preferredFontForTextStyle_

FUNCTION make_content_stack
    ENTER 48
    mov x19, x0

    bl make_icon_tile
    str x0, [sp]

    LOAD_DOUBLE_AT d0, mnemonic_font_size
    LOAD_EXTERNAL_DOUBLE d1, _UIFontWeightHeavy
    bl monospaced_font
    mov x20, x0
    LOAD_CLASS x0, UIColor
    SEND labelColor
    mov x2, x0
    mov x1, x20
    ldr x0, [x19, #ITEM_MNEMONIC]
    bl make_label
    str x0, [sp, #8]

    LOAD_EXTERNAL_OBJECT x0, _UIFontTextStyleTitle3
    bl text_style_font
    mov x20, x0
    LOAD_CLASS x0, UIColor
    SEND secondaryLabelColor
    mov x2, x0
    mov x1, x20
    ldr x0, [x19, #ITEM_SUMMARY]
    bl make_label
    str x0, [sp, #16]

    LOAD_DOUBLE_AT d0, example_font_size
    LOAD_EXTERNAL_DOUBLE d1, _UIFontWeightSemibold
    bl monospaced_font
    mov x20, x0
    mov x0, x19
    fmov d0, #1.0
    bl catalog_item_color
    mov x2, x0
    mov x1, x20
    ldr x0, [x19, #ITEM_EXAMPLE]
    bl make_label
    str x0, [sp, #24]

    LOAD_EXTERNAL_OBJECT x0, _UIFontTextStyleBody
    bl text_style_font
    mov x20, x0
    LOAD_CLASS x0, UIColor
    SEND labelColor
    mov x2, x0
    mov x1, x20
    ldr x0, [x19, #ITEM_EXPLANATION]
    bl make_label
    str x0, [sp, #32]

    LOAD_CLASS x0, NSArray
    mov x2, sp
    mov x3, #CONTENT_VIEW_COUNT
    SEND arrayWithObjects_count_
    mov x20, x0
    LOAD_CLASS x0, UIStackView
    SEND alloc
    mov x2, x20
    SEND initWithArrangedSubviews_
    SEND autorelease
    mov x20, x0

    mov x2, #AXIS_VERTICAL
    SEND_TO x20, setAxis_
    mov x2, #STACK_ALIGNMENT_CENTER
    SEND_TO x20, setAlignment_
    LOAD_DOUBLE_AT d0, content_spacing
    SEND_TO x20, setSpacing_
    mov x2, #0
    SEND_TO x20, setTranslatesAutoresizingMaskIntoConstraints_
    mov x0, x20
    LOAD_DOUBLE_AT d0, content_perspective
    bl set_perspective

    mov x21, #1
L_make_content_stack_next_label:
    ldr x0, [sp, x21, lsl #3]
    scvtf d0, x21
    LOAD_DOUBLE_AT d1, spring_in_stagger
    LOAD_DOUBLE_AT d2, spring_in_first_delay
    fmadd d0, d0, d1, d2
    bl spring_in
    add x21, x21, #1
    cmp x21, #CONTENT_VIEW_COUNT
    b.lo L_make_content_stack_next_label

    mov x0, x20
    LEAVE

FUNCTION center_in_margins
    ENTER
    mov x19, x0
    mov x20, x1
    SEND_TO x20, layoutMarginsGuide
    mov x21, x0

    mov x0, x19
    mov x1, x20
    LOAD_ADDRESS x2, L_selector_centerYAnchor
    bl pin_anchor
    mov x0, x19
    mov x1, x21
    LOAD_ADDRESS x2, L_selector_leadingAnchor
    bl pin_anchor
    mov x0, x19
    mov x1, x21
    LOAD_ADDRESS x2, L_selector_trailingAnchor
    bl pin_anchor
    LEAVE

FUNCTION pin_anchor
    ENTER
    mov x19, x0
    mov x20, x1
    ldr x21, [x2]

    mov x0, x19
    mov x1, x21
    bl _objc_msgSend
    mov x22, x0
    mov x0, x20
    mov x1, x21
    bl _objc_msgSend

    mov x2, x0
    SEND_TO x22, constraintEqualToAnchor_
    mov x2, #1
    SEND setActive_
    LEAVE

FUNCTION spring_in
    ENTER 96
    mov x19, x0
    fmov d8, d0

    movi d0, #0
    SEND_TO x19, setAlpha_

    LOAD_DOUBLE_AT d0, spring_in_start_scale
    LOAD_DOUBLE_AT d1, spring_in_start_drop
    str d0, [sp, #SPRING_IN_TRANSFORM]
    stp xzr, xzr, [sp, #SPRING_IN_TRANSFORM + 8]
    str d0, [sp, #SPRING_IN_TRANSFORM + 24]
    str xzr, [sp, #SPRING_IN_TRANSFORM + 32]
    str d1, [sp, #SPRING_IN_TRANSFORM + 40]
    add x2, sp, #SPRING_IN_TRANSFORM
    SEND_TO x19, setTransform_

    LOAD_EXTERNAL_ADDRESS x9, __NSConcreteStackBlock
    mov w10, #BLOCK_HAS_SIGNATURE
    LOAD_ADDRESS x11, spring_in_settle
    LOAD_ADDRESS x12, spring_in_block_descriptor
    str x9, [sp, #SPRING_IN_BLOCK]
    str x10, [sp, #SPRING_IN_BLOCK + 8]
    stp x11, x12, [sp, #SPRING_IN_BLOCK + 16]
    str x19, [sp, #SPRING_IN_BLOCK + BLOCK_CAPTURED_VIEW]

    LOAD_CLASS x0, UIView
    LOAD_DOUBLE_AT d0, spring_in_duration
    fmov d1, d8
    LOAD_DOUBLE_AT d2, spring_in_damping
    movi d3, #0
    mov x2, #0
    add x3, sp, #SPRING_IN_BLOCK
    mov x4, #0
    SEND animateWithDuration_delay_usingSpringWithDamping_initialSpringVelocity_options_animations_completion_
    LEAVE

FUNCTION spring_in_settle
    ENTER 48
    ldr x19, [x0, #BLOCK_CAPTURED_VIEW]

    fmov d0, #1.0
    SEND_TO x19, setAlpha_

    fmov d0, #1.0
    str d0, [sp]
    stp xzr, xzr, [sp, #8]
    str d0, [sp, #24]
    stp xzr, xzr, [sp, #32]
    mov x2, sp
    SEND_TO x19, setTransform_
    LEAVE
