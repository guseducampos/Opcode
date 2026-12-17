# Opcode

An iOS and macOS app written entirely in arm64 assembly. There is no Swift, no Objective-C and no C: just 2,080 lines of `.s` files, UIKit, and some questionable transition animations.

It is a small catalogue of arm64 instructions, with a collection view list and an animated detail screen.

<p align="center">
  <a href="docs/demo.mp4"><img src="docs/demo.gif" width="280" alt="The list flies in row by row, the ldr row whirls open into a purple detail screen with a spinning icon, then the screen tumbles away to reveal the list again"></a>
</p>

<p align="center"><a href="docs/demo.mp4">Watch the sharper 60 fps video</a></p>

## What's in it

- **List:** a `UICollectionViewController` with a compositional list layout. Rows spring in one after another at launch.
- **Detail:** a drifting gradient, a bubble emitter, a spinning 3D icon tile and text that springs into place.
- **Push:** the detail screen whirls out of the tapped row through two full turns while the list swings back into the distance.
- **Pop:** the detail screen tumbles off the bottom and the list springs forward.
- **One source, two platforms:** the same assembly builds for the iOS simulator and, through Mac Catalyst, for macOS.

## Build and run

You need an Apple silicon Mac with Xcode installed. There is no Xcode project, only a shell script that calls `clang` to assemble and link.

### iOS simulator

Requires iOS 17 or later. Boot a simulator first, then:

```sh
./build.sh simulator
xcrun simctl install booted build/simulator/Opcode.app
xcrun simctl launch booted dev.handwritten.opcode
```

### macOS

Requires macOS 14 or later.

```sh
./build.sh mac
open build/mac/Opcode.app
```

## How it works

UIKit is an Objective-C framework, and Objective-C is a thin layer over C function calls. Anything that can call `objc_msgSend` with the right registers can use UIKit.

### Sending messages

The receiver goes in `x0`, the selector in `x1`, and the arguments follow in `x2` and up. `CGFloat` arguments go in `d0` and up. A few macros cover the repetition, so this is how the list gets its title:

```asm
LOAD_ADDRESS x2, string_list_title
SEND_TO x19, setTitle_
```

`SEND_TO` expands to this:

```asm
mov x0, x19
adrp x1, L_selector_setTitle_@PAGE
ldr x1, [x1, L_selector_setTitle_@PAGEOFF]
bl _objc_msgSend
```

### Defining classes

The Objective-C runtime finds classes by reading tables in the binary that a compiler normally generates. Here macros lay them out byte by byte: the class, its metaclass, the read-only data and the method list.

```asm
DEFINE_CLASS WarpTransition, NSObject
BEGIN_METHODS WarpTransition
METHOD transitionDuration_, "d24@0:8@16", WarpTransition_transitionDuration
METHOD animateTransition_, "v24@0:8@16", WarpTransition_animateTransition
END_METHODS WarpTransition
```

The app defines five classes this way. The runtime loads them as if a compiler had produced them, and UIKit can't tell the difference.

### Blocks

`UIView`'s spring animation takes a block, so `spring_in` builds one on the stack: an `isa` pointer, flags, a function pointer, a descriptor and the captured view.

### Things that bite

- **Labels starting with `L` disappear.** They are assembler-local on Mach-O. A class called `ListViewController` ended up with every method pointing at the same address, which is why it is now `CatalogViewController`.
- **Every call can destroy `x0` to `x17`.** Set an argument before calling `alloc` and it may be gone by the time you call `init`.
- **The scene delegate needs a real protocol.** UIKit refuses to launch unless the class formally adopts `UISceneDelegate`, so the protocol metadata is handwritten too.

## Source layout

| File | Contents |
| --- | --- |
| [`App.s`](Sources/App.s) | Includes every other file, so the app assembles as one unit |
| [`Macros.s`](Sources/Macros.s) | Function prologues, message sends, class and protocol metadata |
| [`Selectors.s`](Sources/Selectors.s), [`Classes.s`](Sources/Classes.s), [`Strings.s`](Sources/Strings.s) | Tables of selectors, imported classes and string constants |
| [`Catalog.s`](Sources/Catalog.s) | The 14 instructions shown in the app |
| [`Main.s`](Sources/Main.s), [`SceneDelegate.s`](Sources/SceneDelegate.s) | Entry point, window and navigation setup |
| [`CatalogViewController.s`](Sources/CatalogViewController.s) | The list screen |
| [`DetailViewController.s`](Sources/DetailViewController.s) | The detail screen |
| [`Animation.s`](Sources/Animation.s) | Shared Core Animation helpers |
| [`WarpTransition.s`](Sources/WarpTransition.s) | The push and pop transitions |

## Is it faster?

Almost certainly not in any way you would notice, though it hasn't been benchmarked. The app's own code mostly loads arguments and calls `objc_msgSend`, which is what a compiler would emit too. The real work happens inside UIKit and the system's render server.

It is small, though: about 10 KB of machine code in a 78 KB executable.

## Known limitations

- The swipe-back gesture doesn't work, because the custom transition replaces the standard one. Use the back button.
- In a wide window, the receding list can cut through the edge of the incoming detail screen during the push.
- The build script has no target for physical devices, which would need a signing identity and provisioning profile.
