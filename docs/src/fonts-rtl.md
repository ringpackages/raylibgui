---
title: Fonts and right-to-left
lead: Load a font file, show Arabic text and mirror the widgets for a right-to-left layout.
---

## Fonts

```ring
oKernel = new GUIKernel()
oKernel.loadFont(guiFontFile("Changa.ttf"))	# After InitWindow()
oKernel.nFontScale = 1.6			# Changa looks smaller than the default font
```

All the widgets draw their text using the kernel, so they all use the font. RayLib loads the font once for each text size (on first use).

When a custom font is loaded, Arabic text is displayed with joined letters (using the Unicode presentation forms, including Lam-Alef ligatures) and right-to-left text is reordered for display, with English text and numbers kept left-to-right. This is a simplified version of the Unicode bidirectional algorithm, enough for Arabic/English text. The text stays in logical (typing) order in your variables.

## Right-to-Left Layout

```ring
oEventManager.setRightToLeft(true)		# All the widgets (also the ones added later)
oWindowManager.setRightToLeft(true)		# All the movable windows (also the ones added later)
oWidget.setRightToLeft(true)			# One widget or window (its position is not changed)
```

`setRightToLeft()` of the event manager mirrors the widget positions on the screen (write the positions for the left-to-right layout) and sets the `lRightToLeft` attribute of every widget. Right-to-left widgets draw their parts mirrored:

- Labels, text boxes, list boxes, combo boxes, status bars and grid cells: right-aligned text
- Check boxes: the square on the right; combo boxes: the arrow on the left
- Progress bars and sliders fill from the right; spinners have the `-` button on the right
- Tab controls, grids (columns and row numbers) and menu bars start from the right; submenus open to the left
- Tree views: indentation and expanders from the right
- Movable windows: the title bar buttons on the left, the resize corner at the bottom-left, and the content items positioned from the right
- Left/Right arrows are swapped (tabs, sliders, spinners, grid columns, tree nodes and menus)

In text editing, Left/Right move the cursor visually: they are swapped when the text starts with an Arabic letter.

The included `Changa.ttf` font (Arabic and Latin) is licensed under the SIL Open Font License 1.1 (see `font/OFL.txt` in the library folder).

