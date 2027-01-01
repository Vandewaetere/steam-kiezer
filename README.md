# Steam Kiezer

A launch picker for the Mac: do you want to start **Steam for Mac** or the **Windows version of Steam in CrossOver**? Choose with your controller, keyboard or mouse. ("Kiezer" is Dutch for "picker".)

![Picker showing Native and CrossOver](docs/screenshot.jpg)

If the other Steam is still running, Steam Kiezer quits it cleanly first.

## Requirements

- A Mac with Apple Silicon and macOS 14 or later
- [Homebrew](https://brew.sh)
- Steam for Mac
- [CrossOver](https://www.codeweavers.com/crossover) (paid, with a free trial)
- Apple's Command Line Tools, to build the app

## Installation

### 1. Install Steam and CrossOver

```sh
brew install --cask steam
brew install --cask crossover
```

### 2. Install Steam inside CrossOver

CrossOver needs its own Windows version of Steam:

1. Open CrossOver and click **Install**.
2. Search for **Steam** and follow the steps.
3. Name the bottle exactly **`Steam`** and keep the default install folder.
4. Open Steam once from CrossOver and sign in.

### 3. Build and install Steam Kiezer

If you don't have the Command Line Tools yet, run `xcode-select --install` first.

```sh
git clone https://github.com/Vandewaetere/steam-kiezer.git
cd steam-kiezer
./build.sh
cp -R "build/Steam Kiezer.app" /Applications/
```

Then add **Steam Kiezer** to your Dock in place of Steam itself.

## Controls

| | Controller | Keyboard |
|---|---|---|
| Select | D-pad or left stick | ← → |
| Open | A (PlayStation: ✕) | Return or Space |
| Close | B (PlayStation: ○) | Esc |

With a mouse, just click an icon. Pair a controller in **System Settings > Bluetooth**.

## Your controller's Home button

You can open Steam Kiezer by holding the Home button (the Xbox or PS button):

1. Open **System Settings > Game Controllers**.
2. Choose **Steam Kiezer** as the app for a long press of the Home button.
3. Keep **Steam** in the list of Home button exceptions, so the button still works inside Steam itself.

What happens next:

- **No Steam is running:** the picker opens.
- **A Steam is already running:** it comes to the front right away, without the picker.
- **A game from Steam in CrossOver is running:** you go back to the game; Steam's window stays where it is.

### Setting it from the terminal

This does the same as step 2:

```sh
defaults write com.apple.GameController homeButtonLongPressAction -string local.steam-kiezer
```

To go back to plain Steam:

```sh
defaults write com.apple.GameController homeButtonLongPressAction -string com.valvesoftware.steam
```

Apple doesn't document this setting, so a macOS update may change it. If the button doesn't respond right away, reconnect your controller or choose the app in System Settings.

### CrossOver limitation

The Home button exception only applies to Steam for Mac. To macOS, Steam in CrossOver has no app ID of its own. A long press brings that Steam to the front when no game is running, but whether the button also opens the Steam menu there is untested.

### Switching

To switch while Steam is running, quit Steam first, or hold **Option (⌥)** while opening Steam Kiezer.

## Troubleshooting

| Message | Fix |
|---|---|
| Steam for Mac is not in Applications | `brew install --cask steam` |
| CrossOver is not in Applications | `brew install --cask crossover` |
| Steam is not in the CrossOver bottle yet | Follow step 2 and check that the bottle is named `Steam` |
| … did not quit | Quit your game, then Steam itself, and try again |
| … did not start | Open Steam directly once to see what is wrong |

**The Dock stays on top of full-screen Steam in CrossOver:** open Steam Kiezer again, or click once inside the Steam window. This happens when macOS considers the wrong CrossOver process active; Steam Kiezer activates the right one.

Is your bottle named differently? Change `bottle` in `src/Launcher.swift` and rebuild the app.

## Good to know

- To update, run `git pull` and `./build.sh`, delete the old app from Applications and copy the new one over.
- Test the controller input with `./build.sh test`.
- To uninstall, move `Steam Kiezer.app` to the Trash.
- The Dock icon is copied from your own Steam app during the build.

This is a hobby project and is not affiliated with Valve, Apple or CodeWeavers.
