.set INSET_GROUPED_APPEARANCE, 2

    .zerofill __DATA,__bss,main_window,8,3
    .zerofill __DATA,__bss,warp_transition,8,3

DEFINE_PROTOCOL UISceneDelegate
PROTOCOL_LIST protocols_inherited_by_UIWindowSceneDelegate, UISceneDelegate
DEFINE_PROTOCOL UIWindowSceneDelegate, protocols_inherited_by_UIWindowSceneDelegate
PROTOCOL_LIST protocols_adopted_by_SceneDelegate, UIWindowSceneDelegate

DEFINE_CLASS SceneDelegate, UIResponder, protocols_adopted_by_SceneDelegate
BEGIN_METHODS SceneDelegate
METHOD scene_willConnectToSession_options_, "v40@0:8@16@24@32", SceneDelegate_sceneWillConnect
END_METHODS SceneDelegate

FUNCTION SceneDelegate_sceneWillConnect
    ENTER
    mov x19, x2

    bl make_navigation_stack
    mov x20, x0

    LOAD_CLASS x0, UIWindow
    SEND alloc
    mov x2, x19
    SEND initWithWindowScene_
    mov x21, x0
    STORE_GLOBAL x21, main_window

    mov x2, x20
    SEND_TO x21, setRootViewController_
    SEND_TO x21, makeKeyAndVisible
    LEAVE

FUNCTION make_navigation_stack
    ENTER
    LOAD_CLASS x0, UICollectionLayoutListConfiguration
    SEND alloc
    mov x2, #INSET_GROUPED_APPEARANCE
    SEND initWithAppearance_
    SEND autorelease
    mov x2, x0
    LOAD_CLASS x0, UICollectionViewCompositionalLayout
    SEND layoutWithListConfiguration_
    mov x19, x0

    LOAD_CLASS x0, CatalogViewController
    SEND alloc
    mov x2, x19
    SEND initWithCollectionViewLayout_
    SEND autorelease
    mov x19, x0

    LOAD_CLASS x0, UINavigationController
    SEND alloc
    mov x2, x19
    SEND initWithRootViewController_
    SEND autorelease
    mov x19, x0

    SEND navigationBar
    mov x2, #1
    SEND setPrefersLargeTitles_

    LOAD_CLASS x0, WarpTransition
    SEND alloc
    SEND init
    STORE_GLOBAL x0, warp_transition
    mov x2, x0
    SEND_TO x19, setDelegate_

    mov x0, x19
    LEAVE
