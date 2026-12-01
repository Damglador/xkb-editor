# cpp port
- Modifiers list

# Features
- Toggle for labels on modifier keys
- Report two or more variants with the same id
- Preview output file
- Validate output file

# Long term

- Figure out which "first variant" has priority when no default is found, e.g. if it's the one that's first in ~/.config/xkb or the one that's first in /usr/ or /etc/
- Merging variants
- Generate evdev.xml for user-installed xkb layouts for them to appear in desktop settings
- Display actual modifiers for each level
    - Highlight the modifier keys when switched to the coresponding level
    - Figure out if layout modifier takes priority or global one
- Notify about inability to detect desktop-wide modifiers outside of KDE
