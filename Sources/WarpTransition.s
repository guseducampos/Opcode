.set NAVIGATION_OPERATION_POP, 2

    .zerofill __DATA,__bss,transition_operation,8,3
    .zerofill __DATA,__bss,transition_context,8,3
    .zerofill __DATA,__bss,transition_departing_view,8,3
    .zerofill __DATA,__bss,transition_origin_x,8,3
    .zerofill __DATA,__bss,transition_origin_y,8,3

    .section __TEXT,__const
    .p2align 3
transition_duration:
    .double 0.9
transition_perspective:
    .double -0.0016
whirl_start_scale:
    .double 0.03
whirl_start_angle:
    .double -12.566370614359172
whirl_start_corner_radius:
    .double 220.0
whirl_fade_duration:
    .double 0.1
receded_depth:
    .double -300.0
receded_angle:
    .double 0.75
receded_opacity:
    .double 0.25
fall_distance_ratio:
    .double 1.25
fall_tumble_angle:
    .double 1.4
fall_end_scale:
    .double 0.6

    .section __DATA,__const
    .p2align 3
whirl_spring_properties:
    PROPERTY setMass_, 1.0
    PROPERTY setStiffness_, 45.0
    PROPERTY setDamping_, 8.0
return_spring_properties:
    PROPERTY setMass_, 1.0
    PROPERTY setStiffness_, 190.0
    PROPERTY setDamping_, 28.0

DEFINE_CLASS WarpTransition, NSObject
BEGIN_METHODS WarpTransition
METHOD navigationController_animationControllerForOperation_fromViewController_toViewController_, "@48@0:8@16q24@32@40", WarpTransition_animationController
METHOD transitionDuration_, "d24@0:8@16", WarpTransition_transitionDuration
METHOD animateTransition_, "v24@0:8@16", WarpTransition_animateTransition
METHOD animationDidStop_finished_, "v28@0:8@16B24", WarpTransition_animationDidStop
END_METHODS WarpTransition

FUNCTION WarpTransition_animationController
    STORE_GLOBAL x3, transition_operation
    ret

FUNCTION WarpTransition_transitionDuration
    LOAD_DOUBLE_AT d0, transition_duration
    ret

FUNCTION WarpTransition_animateTransition
    ENTER
    mov x19, x0
    mov x20, x2
    SEND_TO x20, retain
    STORE_GLOBAL x20, transition_context

    SEND_TO x20, containerView
    mov x21, x0

    LOAD_EXTERNAL_OBJECT x2, _UITransitionContextToViewKey
    SEND_TO x20, viewForKey_
    mov x22, x0
    LOAD_EXTERNAL_OBJECT x2, _UITransitionContextFromViewKey
    SEND_TO x20, viewForKey_
    mov x23, x0
    STORE_GLOBAL x23, transition_departing_view

    LOAD_EXTERNAL_OBJECT x2, _UITransitionContextToViewControllerKey
    SEND_TO x20, viewControllerForKey_
    mov x2, x0
    SEND_TO x20, finalFrameForViewController_
    fmov d11, d3
    fmov d14, #0.5
    fmadd d12, d2, d14, d0
    fmadd d13, d3, d14, d1
    SEND_TO x22, setFrame_

    mov x0, x21
    LOAD_DOUBLE_AT d0, transition_perspective
    bl set_perspective

    LOAD_VALUE x9, transition_operation
    cmp x9, #NAVIGATION_OPERATION_POP
    b.eq L_animateTransition_pop

    mov x2, x22
    SEND_TO x21, addSubview_
    fmov d0, d12
    fmov d1, d13
    bl make_whirl_in_animation
    mov x24, x0
    bl make_recede_animation
    mov x25, x0
    b L_animateTransition_run

L_animateTransition_pop:
    mov x2, x22
    mov x3, x23
    SEND_TO x21, insertSubview_belowSubview_
    bl make_return_animation
    mov x24, x0
    fmov d0, d13
    fmov d1, d11
    bl make_fall_away_animation
    mov x25, x0

L_animateTransition_run:
    mov x2, x19
    SEND_TO x24, setDelegate_
    SEND_TO x22, layer
    mov x1, x24
    bl animate_layer

    mov x0, x25
    bl hold_final_frame
    SEND_TO x23, layer
    mov x1, x25
    bl animate_layer
    LEAVE

FUNCTION WarpTransition_animationDidStop
    ENTER
    LOAD_VALUE x19, transition_context
    cbz x19, L_animationDidStop_done
    STORE_GLOBAL xzr, transition_context

    LOAD_VALUE x0, transition_departing_view
    SEND layer
    SEND removeAllAnimations

    SEND_TO x19, containerView
    movi d0, #0
    bl set_perspective

    mov x2, #1
    SEND_TO x19, completeTransition_
    SEND_TO x19, release
L_animationDidStop_done:
    LEAVE

FUNCTION make_whirl_in_animation
    ENTER 48
    fmov d2, d0
    fmov d3, d1
    LOAD_ADDRESS x0, key_position
    LOAD_DOUBLE_AT d0, transition_origin_x
    LOAD_DOUBLE_AT d1, transition_origin_y
    LOAD_DOUBLE_AT d4, transition_duration
    bl point_animation
    LOAD_EXTERNAL_OBJECT x1, _kCAMediaTimingFunctionEaseOut
    bl set_easing
    str x0, [sp]

    LOAD_CLASS x0, CASpringAnimation
    LOAD_ADDRESS x1, key_scale
    LOAD_DOUBLE_AT d0, whirl_start_scale
    fmov d1, #1.0
    LOAD_DOUBLE_AT d2, transition_duration
    bl scalar_animation
    str x0, [sp, #8]
    LOAD_ADDRESS x1, whirl_spring_properties
    mov x2, #3
    bl apply_double_properties

    LOAD_CLASS x0, CABasicAnimation
    LOAD_ADDRESS x1, key_rotation_z
    LOAD_DOUBLE_AT d0, whirl_start_angle
    movi d1, #0
    LOAD_DOUBLE_AT d2, transition_duration
    bl scalar_animation
    LOAD_EXTERNAL_OBJECT x1, _kCAMediaTimingFunctionEaseOut
    bl set_easing
    str x0, [sp, #16]

    LOAD_CLASS x0, CABasicAnimation
    LOAD_ADDRESS x1, key_corner_radius
    LOAD_DOUBLE_AT d0, whirl_start_corner_radius
    movi d1, #0
    LOAD_DOUBLE_AT d2, transition_duration
    bl scalar_animation
    str x0, [sp, #24]

    LOAD_CLASS x0, CABasicAnimation
    LOAD_ADDRESS x1, key_opacity
    movi d0, #0
    fmov d1, #1.0
    LOAD_DOUBLE_AT d2, whirl_fade_duration
    bl scalar_animation
    str x0, [sp, #32]

    mov x0, sp
    mov x1, #5
    LOAD_DOUBLE_AT d0, transition_duration
    bl animation_group
    LEAVE

FUNCTION make_recede_animation
    ENTER 32
    LOAD_CLASS x0, CABasicAnimation
    LOAD_ADDRESS x1, key_translation_z
    movi d0, #0
    LOAD_DOUBLE_AT d1, receded_depth
    LOAD_DOUBLE_AT d2, transition_duration
    bl scalar_animation
    str x0, [sp]

    LOAD_CLASS x0, CABasicAnimation
    LOAD_ADDRESS x1, key_rotation_y
    movi d0, #0
    LOAD_DOUBLE_AT d1, receded_angle
    LOAD_DOUBLE_AT d2, transition_duration
    bl scalar_animation
    str x0, [sp, #8]

    LOAD_CLASS x0, CABasicAnimation
    LOAD_ADDRESS x1, key_opacity
    fmov d0, #1.0
    LOAD_DOUBLE_AT d1, receded_opacity
    LOAD_DOUBLE_AT d2, transition_duration
    bl scalar_animation
    str x0, [sp, #16]

    mov x0, sp
    mov x1, #3
    LOAD_DOUBLE_AT d0, transition_duration
    bl animation_group
    LOAD_EXTERNAL_OBJECT x1, _kCAMediaTimingFunctionEaseOut
    bl set_easing
    LEAVE

FUNCTION make_return_animation
    ENTER 32
    LOAD_CLASS x0, CASpringAnimation
    LOAD_ADDRESS x1, key_translation_z
    LOAD_DOUBLE_AT d0, receded_depth
    movi d1, #0
    LOAD_DOUBLE_AT d2, transition_duration
    bl scalar_animation
    str x0, [sp]
    LOAD_ADDRESS x1, return_spring_properties
    mov x2, #3
    bl apply_double_properties

    LOAD_CLASS x0, CASpringAnimation
    LOAD_ADDRESS x1, key_rotation_y
    LOAD_DOUBLE_AT d0, receded_angle
    movi d1, #0
    LOAD_DOUBLE_AT d2, transition_duration
    bl scalar_animation
    str x0, [sp, #8]
    LOAD_ADDRESS x1, return_spring_properties
    mov x2, #3
    bl apply_double_properties

    LOAD_CLASS x0, CABasicAnimation
    LOAD_ADDRESS x1, key_opacity
    LOAD_DOUBLE_AT d0, receded_opacity
    fmov d1, #1.0
    LOAD_DOUBLE_AT d2, transition_duration
    bl scalar_animation
    str x0, [sp, #16]

    mov x0, sp
    mov x1, #3
    LOAD_DOUBLE_AT d0, transition_duration
    bl animation_group
    LEAVE

FUNCTION make_fall_away_animation
    ENTER 32
    fmov d8, d0
    LOAD_DOUBLE_AT d2, fall_distance_ratio
    fmadd d9, d1, d2, d0

    LOAD_CLASS x0, CABasicAnimation
    LOAD_ADDRESS x1, key_position_y
    fmov d0, d8
    fmov d1, d9
    LOAD_DOUBLE_AT d2, transition_duration
    bl scalar_animation
    str x0, [sp]

    LOAD_CLASS x0, CABasicAnimation
    LOAD_ADDRESS x1, key_rotation_z
    movi d0, #0
    LOAD_DOUBLE_AT d1, fall_tumble_angle
    LOAD_DOUBLE_AT d2, transition_duration
    bl scalar_animation
    str x0, [sp, #8]

    LOAD_CLASS x0, CABasicAnimation
    LOAD_ADDRESS x1, key_scale
    fmov d0, #1.0
    LOAD_DOUBLE_AT d1, fall_end_scale
    LOAD_DOUBLE_AT d2, transition_duration
    bl scalar_animation
    str x0, [sp, #16]

    mov x0, sp
    mov x1, #3
    LOAD_DOUBLE_AT d0, transition_duration
    bl animation_group
    LOAD_EXTERNAL_OBJECT x1, _kCAMediaTimingFunctionEaseIn
    bl set_easing
    LEAVE
