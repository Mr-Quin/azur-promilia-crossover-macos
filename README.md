# Azur Promilia JP on Apple Silicon

An experimental setup for the Japanese Windows client with CrossOver 26.3.0 and Rosetta 2. It builds one Wine module locally and uses DXMT from your licensed installation. It copies the CrossOver command-line runtime and a game bottle into `local/`. Your original app and bottle stay in place.

The JP client reached gameplay on an M5 Pro running macOS 27.3. That test used a manually assembled runtime. This script reproduces the setup and runs a small CPU compatibility test. Passing that test alone does not verify login or gameplay. Game updates can change compatibility.

## Setup

Use an APFS volume. Keep the checkout outside the bottle, in a path without spaces. You need a licensed copy of CrossOver 26.3.0 in Applications, Rosetta 2, the Xcode command line tools, and Homebrew. Install the game through Yostar in a dedicated 64-bit bottle using the default JP install location. Quit all apps in that bottle before copying it.

```sh
brew install bison mingw-w64
./setup.sh "$HOME/Library/Application Support/CrossOver/Bottles/YourBottle"
./launch.sh --retina
```

Replace `YourBottle` with your bottle name. Wait for the test to print `x64 multi-byte NOP passed`. Launch the game with Play in Yostar. For later sessions use `./launch.sh`. Exit the game and Yostar before switching to `./launch.sh --standard` to disable Retina. Display settings persist in the copy.

Start with a windowed game and upscaling off. In testing, selecting FSR crashed WineD3D. FSR with DXMT is unverified. A Wine virtual desktop also caused cursor alignment issues. If an update finishes but the game stays open, close it normally and press Play in Yostar again.

## What changes

Rosetta raised an illegal instruction exception on `0F 1F C1`, a valid x86-64 no-op. The Wine signal handler recognizes documented multi-byte NOPs and resumes at the next instruction. The script replaces the copied runtime's x64 Unix `ntdll.so`, signs that module locally and selects the bundled DXMT libraries in the copy. It does not patch game files or modify anti-cheat settings.

This is an unofficial experiment. Check the publisher's current terms before playing. Keep the runtime, game, account data and logs private. The copied bottle has independent updates and settings. Back up any local data you want to keep before removing the checkout. Use a fresh checkout to rebuild.

## Credits and license

The NOP decoder comes from [FineWine 3.5.1, patch 0001](https://github.com/stoicswe/FineWine/blob/fe95b58c73d62b3d758335bf580eb7a81b0da5e7/patches/x64/stage1-macos/0001-macos-rosetta-signal-fixes-nop-and-privinstr.patch). This extract omits the unrelated privileged-instruction changes. See [FineWine's patch provenance](https://github.com/stoicswe/FineWine/blob/3.5.1/patches/README.md#licence-and-provenance) and [Wine](https://www.winehq.org/).

Source here is licensed under LGPL-2.1-or-later. CrossOver, DXMT, the game and its assets remain subject to their own licenses. No binaries are distributed here.
