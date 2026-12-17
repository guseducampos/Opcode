    .section __DATA,__objc_imageinfo,regular,no_dead_strip
L_objc_image_info:
    .long 0
    .long 64

    .globl _main
FUNCTION _main
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x2, #0
    LOAD_ADDRESS x3, string_app_delegate_class
    bl _UIApplicationMain
    ldp x29, x30, [sp], #16
    ret

DEFINE_CLASS AppDelegate, UIResponder
BEGIN_METHODS AppDelegate
METHOD application_didFinishLaunchingWithOptions_, "B32@0:8@16@24", AppDelegate_didFinishLaunching
END_METHODS AppDelegate

FUNCTION AppDelegate_didFinishLaunching
    mov w0, #1
    ret
