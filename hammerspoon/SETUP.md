# Type by voice in any window

Press Ctrl+Option+Space, speak, and press it again. The text is pasted into the window you are in. It never presses Enter.

## Set up

1. Run `./install.sh` from the main folder first.
2. Install Hammerspoon:

   ```bash
   brew install --cask hammerspoon
   ```

3. From the main folder, copy the shortcut and add it to your Hammerspoon settings. This keeps an existing `init.lua` and makes a backup of it.

   ```bash
   mkdir -p ~/.hammerspoon
   [ ! -f ~/.hammerspoon/init.lua ] || cp ~/.hammerspoon/init.lua ~/.hammerspoon/init.lua.backup
   cp hammerspoon/hinglish.lua ~/.hammerspoon/
   grep -qs 'require("hinglish")' ~/.hammerspoon/init.lua || printf '\nhinglish = require("hinglish")\n' >> ~/.hammerspoon/init.lua
   ```

4. Open Hammerspoon. If it was already open, choose Reload Config from its menu bar icon.
5. In System Settings > Privacy & Security, allow Hammerspoon under:
   - **Accessibility**, so it can paste.
   - **Microphone**, so it can record. macOS asks the first time you use the shortcut.
6. In Hammerspoon's Preferences, turn on "Launch Hammerspoon at login" to keep the shortcut after a restart.

## Good to know

- Wait for "● Listening" before you speak. The microphone needs a moment to open.
- Your old clipboard is put back after the paste. If you had copied several items at once, such as many files, only the first comes back.
- If nothing happens, check System Settings > Keyboard > Keyboard Shortcuts > Input Sources. macOS can use the same keys to switch keyboard language.

## Remove

Delete `~/.hammerspoon/hinglish.lua` and the `require("hinglish")` line in `~/.hammerspoon/init.lua`, then reload Hammerspoon.
