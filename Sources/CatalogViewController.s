    .zerofill __DATA,__bss,entrance_deadline,8,3

    .section __TEXT,__const
    .p2align 3
entrance_window:
    .double 1.0
entrance_duration:
    .double 0.9
entrance_first_delay:
    .double 0.05
entrance_stagger:
    .double 0.06
entrance_slide_distance:
    .double 460.0
entrance_tilt:
    .double 0.4
cell_title_size:
    .double 19.0

    .section __DATA,__const
    .p2align 3
entrance_spring_properties:
    PROPERTY setMass_, 1.0
    PROPERTY setStiffness_, 170.0
    PROPERTY setDamping_, 15.0

DEFINE_CLASS CatalogViewController, UICollectionViewController
BEGIN_METHODS CatalogViewController
METHOD viewDidLoad, "v16@0:8", CatalogViewController_viewDidLoad
METHOD collectionView_numberOfItemsInSection_, "q32@0:8@16q24", CatalogViewController_numberOfItems
METHOD collectionView_cellForItemAtIndexPath_, "@32@0:8@16@24", CatalogViewController_cellForItem
METHOD collectionView_willDisplayCell_forItemAtIndexPath_, "v40@0:8@16@24@32", CatalogViewController_willDisplayCell
METHOD collectionView_didSelectItemAtIndexPath_, "v32@0:8@16@24", CatalogViewController_didSelectItem
END_METHODS CatalogViewController

FUNCTION CatalogViewController_viewDidLoad
    ENTER 16
    mov x19, x0
    SEND_SUPER x19, CatalogViewController, viewDidLoad

    LOAD_ADDRESS x2, string_list_title
    SEND_TO x19, setTitle_

    SEND_TO x19, collectionView
    LOAD_CLASS x2, UICollectionViewListCell
    LOAD_ADDRESS x3, string_cell_identifier
    SEND registerClass_forCellWithReuseIdentifier_

    bl _CACurrentMediaTime
    LOAD_DOUBLE_AT d1, entrance_window
    fadd d0, d0, d1
    STORE_GLOBAL d0, entrance_deadline
    LEAVE

FUNCTION CatalogViewController_numberOfItems
    mov x0, #CATALOG_ITEM_COUNT
    ret

FUNCTION CatalogViewController_cellForItem
    ENTER
    mov x19, x2
    mov x20, x3

    SEND_TO x20, item
    LOAD_ADDRESS x21, catalog_items
    add x21, x21, x0, lsl #ITEM_SIZE_SHIFT

    LOAD_ADDRESS x2, string_cell_identifier
    mov x3, x20
    SEND_TO x19, dequeueReusableCellWithReuseIdentifier_forIndexPath_
    mov x22, x0

    mov x0, x22
    mov x1, x21
    bl describe_item_in_cell
    mov x0, x22
    bl add_disclosure_indicator

    mov x0, x22
    LEAVE

FUNCTION describe_item_in_cell
    ENTER
    mov x19, x0
    mov x20, x1

    SEND_TO x19, defaultContentConfiguration
    mov x21, x0

    ldr x2, [x20, #ITEM_MNEMONIC]
    SEND_TO x21, setText_
    ldr x2, [x20, #ITEM_SUMMARY]
    SEND_TO x21, setSecondaryText_

    ldr x2, [x20, #ITEM_SYMBOL]
    LOAD_CLASS x0, UIImage
    SEND systemImageNamed_
    mov x2, x0
    SEND_TO x21, setImage_

    mov x0, x20
    fmov d0, #1.0
    bl catalog_item_color
    mov x22, x0
    SEND_TO x21, imageProperties
    mov x2, x22
    SEND setTintColor_

    LOAD_CLASS x0, UIFont
    LOAD_DOUBLE_AT d0, cell_title_size
    LOAD_EXTERNAL_DOUBLE d1, _UIFontWeightBold
    SEND monospacedSystemFontOfSize_weight_
    mov x22, x0
    SEND_TO x21, textProperties
    mov x2, x22
    SEND setFont_

    LOAD_CLASS x0, UIColor
    SEND secondaryLabelColor
    mov x22, x0
    SEND_TO x21, secondaryTextProperties
    mov x2, x22
    SEND setColor_

    mov x2, x21
    SEND_TO x19, setContentConfiguration_
    LEAVE

FUNCTION add_disclosure_indicator
    ENTER 16
    mov x19, x0
    LOAD_CLASS x0, UICellAccessoryDisclosureIndicator
    SEND alloc
    SEND init
    SEND autorelease
    str x0, [sp]

    LOAD_CLASS x0, NSArray
    mov x2, sp
    mov x3, #1
    SEND arrayWithObjects_count_
    mov x2, x0
    SEND_TO x19, setAccessories_
    LEAVE

FUNCTION CatalogViewController_willDisplayCell
    ENTER
    mov x19, x3
    mov x20, x4

    bl _CACurrentMediaTime
    LOAD_DOUBLE_AT d1, entrance_deadline
    fcmp d0, d1
    b.gt L_willDisplayCell_done

    SEND_TO x20, item
    scvtf d0, x0
    bl make_entrance_animation
    mov x21, x0
    SEND_TO x19, layer
    mov x1, x21
    bl animate_layer
L_willDisplayCell_done:
    LEAVE

FUNCTION make_entrance_animation
    ENTER 32
    fmov d8, d0

    LOAD_CLASS x0, CASpringAnimation
    LOAD_ADDRESS x1, key_translation_x
    LOAD_DOUBLE_AT d0, entrance_slide_distance
    movi d1, #0
    LOAD_DOUBLE_AT d2, entrance_duration
    bl scalar_animation
    str x0, [sp]
    LOAD_ADDRESS x1, entrance_spring_properties
    mov x2, #3
    bl apply_double_properties

    LOAD_CLASS x0, CASpringAnimation
    LOAD_ADDRESS x1, key_rotation_z
    LOAD_DOUBLE_AT d0, entrance_tilt
    movi d1, #0
    LOAD_DOUBLE_AT d2, entrance_duration
    bl scalar_animation
    str x0, [sp, #8]
    LOAD_ADDRESS x1, entrance_spring_properties
    mov x2, #3
    bl apply_double_properties

    LOAD_CLASS x0, CABasicAnimation
    LOAD_ADDRESS x1, key_opacity
    movi d0, #0
    fmov d1, #1.0
    fmov d2, #0.25
    bl scalar_animation
    str x0, [sp, #16]

    mov x0, sp
    mov x1, #3
    LOAD_DOUBLE_AT d0, entrance_duration
    bl animation_group
    mov x19, x0

    bl _CACurrentMediaTime
    LOAD_DOUBLE_AT d1, entrance_first_delay
    fadd d0, d0, d1
    LOAD_DOUBLE_AT d1, entrance_stagger
    fmadd d0, d8, d1, d0
    SEND_TO x19, setBeginTime_
    mov x0, x19
    bl fill_both

    mov x0, x19
    LEAVE

FUNCTION CatalogViewController_didSelectItem
    ENTER
    mov x19, x0
    mov x20, x2
    mov x21, x3

    SEND_TO x21, item
    STORE_GLOBAL x0, selected_item_index

    mov x2, x21
    SEND_TO x20, cellForItemAtIndexPath_
    SEND center
    mov x2, #0
    SEND_TO x20, convertPoint_toView_
    STORE_GLOBAL d0, transition_origin_x
    STORE_GLOBAL d1, transition_origin_y

    mov x2, x21
    mov x3, #1
    SEND_TO x20, deselectItemAtIndexPath_animated_

    LOAD_CLASS x0, DetailViewController
    SEND alloc
    SEND init
    SEND autorelease
    mov x22, x0
    SEND_TO x19, navigationController
    mov x2, x22
    mov x3, #1
    SEND pushViewController_animated_
    LEAVE
