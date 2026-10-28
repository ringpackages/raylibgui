# RayLibGUI Package

## Overview

RayLibGUI package for the Ring programming language

RayLibGUI is a GUI widgets library written in Ring on top of RayLib (the RingRayLib extension).

It provides a dark-themed widget toolkit (buttons, text boxes, lists, grids, menus, tree views, movable windows, etc.) with keyboard and mouse support, while keeping full access to RayLib drawing functions in the same window.

## Features

- Event manager with focus management (TAB / Shift+TAB), hover tracking, mouse clicks, drag and wheel
- Widgets: Frame, Window, Label, Button, TextBox, CheckBox, ListBox, ComboBox, ProgressBar, Spinner, Slider, TabControl, Grid, StatusBar
- Menu bar with dropdown menus, nested submenus, checkbox items, separators and shortcuts (keyboard: F2)
- Tree view with expandable nodes
- Data grid with row numbers, scrolling and inline cell editing
- Movable windows (drag, resize, minimize, maximize, close) managed by a window manager (z-order)
- Customizable colors (theme) using the `GUI_COLOR_*` globals and the widget color attributes
- Text input using the system keyboard layout (Shift and CAPS LOCK included), stored as UTF-8
- Font files (TTF/OTF) for all the widgets, with Arabic support: joined letters and right-to-left text (the Changa font is included)
- Right-to-left layout for the widgets (mirrored positions, right-aligned text, menus and grids from the right)

## Installation

	ringpm install raylibgui from ringpackages

## Screen Shots

![Screen Shot 1](https://raw.githubusercontent.com/ringpackages/raylibgui/main/images/raylibgui_shot1.png)

![Screen Shot 2](https://raw.githubusercontent.com/ringpackages/raylibgui/main/images/raylibgui_shot2.png)

### Arabic Samples

Arabic text and the right-to-left layout (`test10_arabic_text.ring`):

![Screen Shot 3](https://raw.githubusercontent.com/ringpackages/raylibgui/main/images/raylibgui_shot3.png)

Arabic menus and movable windows in the right-to-left layout (`test11_arabic_windows.ring`):

![Screen Shot 4](https://raw.githubusercontent.com/ringpackages/raylibgui/main/images/raylibgui_shot4.png)

## Quick Start

```ring
load "raylibgui.ring"

func main

	InitWindow(GUI_SCREEN_W, GUI_SCREEN_H, "RayLibGUI")
	SetTargetFPS(60)

	oKernel = new GUIKernel()
	oEventManager = new GUIEventManager(oKernel)

	oName = new GUITextBox(oKernel, 20, 20, 240, 28)
	oName.setText("Ring")
	oEventManager.addWidget(oName)

	oButton = new GUIButton(oKernel, 20, 60, 100, 34)
	oButton.setText("Hello")
	oButton.setOnClick(func { ? "Clicked!" })
	oEventManager.addWidget(oButton)

	while !WindowShouldClose()
		oEventManager.processInput()
		BeginDrawing()
			ClearBackground(GUI_COLOR_BG)
			oEventManager.drawAll()
		EndDrawing()
	end

	CloseWindow()
```

### Notes

- To use another screen size, define `GUI_SCREEN_W` and `GUI_SCREEN_H` after loading the library and before creating the kernel.
- Event handlers (`setOnClick()`, menu items, window buttons) are anonymous functions (or function names). Use global variables (for example `oStatusLabel`) to access widgets from these handlers.
- `addWidget()`, `addWindow()`, `addChild()` and `addRootNode()` keep a reference to the object, so pass a variable (not a `new` expression) and you can change the widget later using the same variable.
- Widgets are drawn in the order they are added (add frames/panels before the widgets on top of them).
- Text is stored as UTF-8 and the cursor moves by whole characters. The RayLib default font draws Latin characters only: use `oKernel.loadFont()` with a font file to display other characters (see Fonts below).
- If you read the keyboard yourself (like `test06` and `test07`), send `GetCharPressed()` codepoints to `GUIWindowManager.handleCharInput()`.

## Samples

See the folder: `ring/samples/UsingRayLibGUI`

| Sample | Description |
|--------|-------------|
| `test01_widgets.ring` | Form with most widgets (text boxes, check boxes, list box, combo box, spinner, slider, progress bar, tabs and grid) |
| `test02_menubar.ring` | Menu bar, menus, submenus, checkbox items and shortcuts |
| `test03_treeview.ring` | Tree view and tree nodes |
| `test04_grid_minimal.ring` | Minimal grid |
| `test05_grid_editing.ring` | Grid cell navigation and inline editing |
| `test06_movable_windows.ring` | Draggable, resizable windows (F1-F4 create windows) |
| `test07_multi_window_app.ring` | Multi-window application with a menu bar (full screen) |
| `test08_shapes_playground.ring` | Mixing widgets with direct RayLib drawing and animation |
| `test09_application.ring` | Application with a menu bar and a tab control |
| `test10_arabic_text.ring` | Arabic text and the right-to-left layout (F1: font file / default font, F2: right-to-left / left-to-right) |
| `test11_arabic_windows.ring` | Arabic menus and movable windows in the right-to-left layout (F3: right-to-left / left-to-right) |

---

### Fonts

```ring
oKernel = new GUIKernel()
oKernel.loadFont(guiFontFile("Changa.ttf"))	# After InitWindow()
oKernel.nFontScale = 1.6			# Changa looks smaller than the default font
```

All the widgets draw their text using the kernel, so they all use the font. RayLib loads the font once for each text size (on first use).

When a custom font is loaded, Arabic text is displayed with joined letters (using the Unicode presentation forms, including Lam-Alef ligatures) and right-to-left text is reordered for display, with English text and numbers kept left-to-right. This is a simplified version of the Unicode bidirectional algorithm, enough for Arabic/English text. The text stays in logical (typing) order in your variables.

### Right-to-Left Layout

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

## API Reference

### Functions

| Function | Description |
|----------|-------------|
| `guiInitColors()` | Restore the default (dark theme) colors |
| `guiIsShiftDown()` | Check if Shift is pressed |
| `guiIsActivateKey(nKey)` | Check if the key is ENTER, keypad ENTER or SPACE |
| `guiClamp(nValue, nMin, nMax)` | Limit a value to a range |
| `guiRatio(nValue, nMin, nMax)` | Position of the value inside the range (0.0 to 1.0) |
| `guiTextIndexAt(oKernel, cStr, nRelX, nFontSize)` | Cursor position (in bytes, at a character start) for an X position relative to the text start |
| `guiUTF8Char(nCodepoint)` | The UTF-8 string of a Unicode codepoint |
| `guiCharCount(cStr)` | Number of characters in a UTF-8 string |
| `guiPrevCharPos(cStr, nPos)`, `guiNextCharPos(cStr, nPos)` | Move a cursor position (in bytes) by one character |
| `guiInsertChar(cStr, nPos, nCodepoint)` | Insert a character at the cursor; returns `[cNewStr, nNewPos]` |
| `guiDeleteBefore(cStr, nPos)`, `guiDeleteAfter(cStr, nPos)` | Backspace (returns `[cNewStr, nNewPos]`) and Delete (returns the new string) |
| `guiFontFile(cFileName)` | Path of a font file in the package `font` folder (installed or source folder); `""` if not found |
| `guiUTF8Decode(cStr)` | List of the Unicode codepoints of a UTF-8 string |
| `guiTextLayout(cStr)` | `[cVisual, aItems, lParagraphRTL]`: the text to draw (joined Arabic letters in display order) |
| `guiHasRTL(cStr)` | Check if a UTF-8 string contains Arabic characters |

### Constants and Globals

| Name | Description |
|------|-------------|
| `GUI_SCREEN_W`, `GUI_SCREEN_H` | Screen size (default: 1024 x 700) |
| `GUI_EVT_NONE`, `GUI_EVT_KEY`, `GUI_EVT_MOUSE`, `GUI_EVT_CHAR` | Event types |
| `GUI_MENUITEM_NORMAL`, `GUI_MENUITEM_SEPARATOR`, `GUI_MENUITEM_CHECKBOX`, `GUI_MENUITEM_SUBMENU` | Menu item types |
| `GUI_CONTENT_LABEL`, `GUI_CONTENT_BUTTON`, `GUI_CONTENT_CHECKBOX`, `GUI_CONTENT_TEXTBOX` | Movable window content item types |
| `GUI_RESIZE_NONE`, `GUI_RESIZE_RIGHT`, `GUI_RESIZE_BOTTOM`, `GUI_RESIZE_CORNER` | Movable window resize edges |

#### Colors

`GUI_COLOR_BG`, `GUI_COLOR_PANEL`, `GUI_COLOR_PANEL_LIGHT`, `GUI_COLOR_BORDER`, `GUI_COLOR_BORDER_FOCUS`, `GUI_COLOR_TEXT`, `GUI_COLOR_TEXT_DIM`, `GUI_COLOR_PRIMARY`, `GUI_COLOR_PRIMARY_LIGHT`, `GUI_COLOR_PRIMARY_DARK`, `GUI_COLOR_ACCENT`, `GUI_COLOR_DANGER`, `GUI_COLOR_INPUT_BG`, `GUI_COLOR_INPUT_BORDER`, `GUI_COLOR_BUTTON`, `GUI_COLOR_BUTTON_HOVER`, `GUI_COLOR_BUTTON_PRESS`, `GUI_COLOR_SELECT`, `GUI_COLOR_SELECT_TEXT`

Assign new colors (using `RAYLIBColor(r, g, b, a)`) before creating the widgets to change the theme.

---

### GUIKernel Class

RayLib rendering abstraction used by all widgets.

| Method | Description |
|--------|-------------|
| `init()` | Create the kernel (reads `GUI_SCREEN_W` and `GUI_SCREEN_H`) |
| `getScreenWidth()`, `getScreenHeight()` | Screen size |
| `loadFont(cFileName)` | Use a font file for all the text (after `InitWindow()`); returns false if the file is not found |
| `useDefaultFont()` | Use the RayLib default font again |
| `hasCustomFont()` | Check if a font file is used |
| `unloadFonts()` | Unload the loaded font sizes (call it before `CloseWindow()`) |
| `guiCursorX(cStr, nPos, nSize)` | X position of the cursor at `nPos` (in bytes), right-to-left aware |
| `guiCursorPositions(cStr, nSize)` | `[nBytePos, nX]` for every cursor position |
| `isParagraphRTL(cStr)`, `textKey(cStr, nKey)` | Check if a text starts with an Arabic letter; swap Left/Right for such text |
| `guiDrawRect(nX, nY, nW, nH, nColor)` | Filled rectangle |
| `guiDrawRectBorder(nX, nY, nW, nH, nColor)` | Rectangle border |
| `guiDrawRectRounded(nX, nY, nW, nH, nRoundness, nColor)` | Filled rounded rectangle |
| `guiDrawRectRoundedBorder(nX, nY, nW, nH, nRoundness, nThick, nColor)` | Rounded rectangle border |
| `guiDrawLine(nX1, nY1, nX2, nY2, nColor)` | Line |
| `guiDrawText(cStr, nX, nY, nSize, nColor)` | Text |
| `guiMeasureText(cStr, nSize)` | Text width |
| `guiScissorBegin(nX, nY, nW, nH)`, `guiScissorEnd()` | Clipping |
| `pointInRect(nPX, nPY, nRX, nRY, nRW, nRH)` | Check if a point is inside a rectangle |

Attributes: `nFontScale` (font size multiplier, default 1.0), `nMinSpaceWidth` (minimum space width as part of the text size, default 0.25: some fonts have narrow spaces at small sizes)

### GUIEvent Class

| Attribute | Description |
|-----------|-------------|
| `nType` | Event type (`GUI_EVT_KEY`, `GUI_EVT_MOUSE` or `GUI_EVT_CHAR`) |
| `nKey` | RayLib key code (key events) |
| `nCharCode` | Unicode codepoint of the typed character (char events, from RayLib `GetCharPressed()`) |
| `nMouseX`, `nMouseY`, `nMouseBtn` | Mouse position and button (mouse events) |

### GUIEventManager Class

| Method | Description |
|--------|-------------|
| `init(oKernel)` | Create the event manager |
| `addWidget(oWidget)` | Register a widget (drawing order = adding order) |
| `processInput()` | Process the keyboard and mouse input (call it every frame) |
| `drawAll()` | Draw the visible widgets (combo box dropdowns and menu bars are drawn last, so they appear on top) |
| `setFocus(oWidget)` | Focus a widget |
| `setFocusByIndex(nIndex)` | Focus a widget by its index in `aWidgets` |
| `getFocused()` | The focused widget (`NULL` if none) |
| `focusNext()`, `focusPrev()` | Move the focus to the next/previous visible focusable widget |
| `setStatusBar(oStatusBar)` | Show hints about the focused widget in a status bar |
| `setRightToLeft(lValue)` | Right-to-left layout: mirror the widget positions and set their `lRightToLeft` |

Attributes: `aWidgets`, `nFocusIndex`, `nHoveredIndex`

---

### GUIWidget Class (Base Class)

| Attribute | Default | Description |
|-----------|---------|-------------|
| `nX`, `nY`, `nWidth`, `nHeight` | | Position and size |
| `cText` | `""` | Text |
| `lVisible` | `true` | Visible |
| `lEnabled` | `true` | Enabled |
| `lFocusable` | `true` | Can take the focus |
| `lFocused`, `lHovered` | `false` | State (set by the event manager) |
| `nFontSize` | `16` | Font size |
| `nTextColor` | `GUI_COLOR_TEXT` | Text color |

| Method | Description |
|--------|-------------|
| `init(oKernel, nX, nY, nWidth, nHeight)` | Create the widget |
| `setText(cValue)`, `text()` | Set/get the text |
| `show()`, `hide()` | Change the visibility |
| `enable()`, `disable()` | Enable/disable (a disabled widget doesn't take the focus, mouse or keyboard input) |
| `isHovered()` | Check if the mouse is over the widget |
| `setRightToLeft(lValue)` | Right-to-left drawing of the widget parts (`lRightToLeft` attribute) |
| `alignX(nAreaX, nAreaWidth, nTextWidth)`, `partX(nRelX, nPartWidth)`, `visualKey(nKey)` | Helpers for right-to-left widgets (aligned text, mirrored parts, swapped arrows) |
| `draw()`, `handleEvent(oEvent)` | Override in new widgets |

### Widgets

| Class | Attributes | Methods |
|-------|-----------|---------|
| `GUIFrame` | `nBgColor`, `nCornerRadius` | |
| `GUIWindow` | `cTitle`, `nTitleColor`, `nTitleBgColor`, `nBorderColor` | `init(oKernel, nX, nY, nWidth, nHeight, cTitle)` |
| `GUILabel` | | |
| `GUIStatusBar` | `nBarColor` | |
| `GUIButton` | `cOnClick`, `nBtnColor`, `nBtnHoverColor`, `nBtnPressColor`, `nCornerRadius` | `setOnClick(cHandler)`, `click()` |
| `GUITextBox` | `nMaxLength`, `nCursorPos` | `setText(cValue)` (moves the cursor to the end) |
| `GUICheckBox` | `lChecked` | `toggle()`, `setChecked(lValue)`, `isChecked()` |
| `GUIListBox` | `aItems`, `nSelectedIndex`, `nItemHeight` | `addItem(cItem)`, `getSelected()`, `clear()`, `count()` |
| `GUIComboBox` | `aItems`, `nSelectedIndex`, `lExpanded` | `addItem(cItem)`, `getSelected()`, `clear()`, `count()` |
| `GUIProgressBar` | `nMinValue`, `nMaxValue`, `nValue`, `nBarColor` | `setValue(nValue)`, `value()` |
| `GUISpinner` | `nMinValue`, `nMaxValue`, `nValue`, `nStep` | `setValue(nValue)`, `value()`, `increase()`, `decrease()` |
| `GUISlider` | `nMinValue`, `nMaxValue`, `nValue` | `setValue(nValue)`, `value()` |
| `GUITabControl` | `aPages`, `aPageLabels`, `nActivePageIndex`, `nTabHeight` | `addPage(cTitle)` (returns the page number), `setPageLabel(nPage, cLabel)`, `activePage()` |

`setValue()` limits the value to the range `nMinValue` to `nMaxValue`.

### GUIGrid Class

| Attribute | Default | Description |
|-----------|---------|-------------|
| `aColumns` | `[]` | List of `[cName, nWidth]` |
| `aRows` | `[]` | List of rows (each row is a list of cells) |
| `nCurrentRow`, `nCurrentCol` | `1` | Current cell |
| `lShowRowNumbers` | `true` | Show the row numbers column |
| `lEditable` | `true` | Allow cell editing (ENTER, F2 or clicking the current cell) |
| `lEditing`, `cEditText` | | Editing state |
| `nHeaderHeight`, `nRowHeight`, `nRowNumWidth` | `28`, `24`, `40` | Sizes |

| Method | Description |
|--------|-------------|
| `addColumn(cName, nWidth)` | Add a column |
| `addRow(aRowData)` | Add a row |
| `setCell(nRow, nCol, cValue)`, `getCell(nRow, nCol)` | Set/get a cell |
| `rowCount()`, `columnCount()` | Counts |
| `deleteRow(nRow)` | Delete a row (keeps the current row and scrolling valid) |
| `selectCell(nRow, nCol)` | Move the current cell (saves any edit in progress) |
| `clearData()` | Remove all rows |
| `startEditing()`, `saveEdit()`, `cancelEdit()` | Cell editing |

Editing keys: ENTER saves, ESC cancels, TAB/Shift+TAB saves and moves to the next/previous cell.

### GUIMenuBar Class

Menus are stored in `aMenus` (top-level menus and submenus); the methods use the menu index (`nMenu`).

| Method | Description |
|--------|-------------|
| `createMenu(cTitle)` | Add a top-level menu (its index is `getMenuCount()`) |
| `addMenuItem(nMenu, cText, cHandler)` | Add an item |
| `addMenuItemWithShortcut(nMenu, cText, cHandler, cShortcut)` | Add an item with a shortcut label |
| `addMenuCheckbox(nMenu, cText, lChecked, cHandler)` | Add a checkbox item |
| `addMenuSeparator(nMenu)` | Add a separator |
| `addSubmenu(nMenu, cText)` | Add a submenu; returns the submenu index (used to add its items) |
| `getLastItem()` | The last activated item (use it in a handler to read `lChecked` of a checkbox item) |
| `getMenuCount()`, `getTopLevelCount()`, `getTopMenuIdx(nPos)` | Menus information |
| `openCurrentMenu()`, `closeMenu()` | Open/close the selected menu |

Keyboard: F2 opens the menu bar, arrows navigate, ENTER/SPACE activates, ESC closes.

### GUIMenu and GUIMenuItem Classes

`GUIMenu` (attributes: `cTitle`, `aItems`, `nSelectedIndex`) is a dropdown menu that can also be used alone: `addItem()`, `addNormalItem()`, `addCheckboxItem()`, `addSeparator()`, `addSubmenuItem()` (only `GUIMenuBar` opens submenus; a standalone menu shows the arrow), `show(nX, nY)`, `hide()`, `draw()`, `handleClick(nMouseX, nMouseY)`, `moveUp()`, `moveDown()`, `selectCurrent()`, `getSelectedItem()`.

`GUIMenuItem` attributes: `cText`, `cItemType`, `lEnabled`, `lChecked`, `cShortcut`, `cOnClick`, `nSubmenuIndex`.

### GUITreeView and GUITreeNode Classes

| GUITreeNode Method | Description |
|--------------------|-------------|
| `init(cText)` | Create a node |
| `addChild(oNode)`, `addChildText(cText)` | Add a child node (returns the child) |
| `hasChildren()`, `childCount()` | Children information |
| `toggle()`, `expand()`, `collapse()`, `expandAll()`, `collapseAll()` | Expand/collapse |

GUITreeNode attributes: `cText`, `cIcon`, `aChildren`, `oParent`, `lExpanded`, `nLevel`, `vData` (user data).

| GUITreeView Method | Description |
|--------------------|-------------|
| `addRootNode(oNode)`, `addRootText(cText)` | Add a root node (returns the node) |
| `updateVisibleNodes()` | Call it after changing the nodes from your code |
| `getSelectedNode()`, `selectNode(oNode)` | Selection |
| `expandAll()`, `collapseAll()` | Expand/collapse all nodes |

Keyboard: arrows navigate, LEFT collapses (or selects the parent), RIGHT expands, ENTER/SPACE toggles.

### GUIMovableWindow Class

| Method | Description |
|--------|-------------|
| `init(oKernel, nX, nY, nWidth, nHeight, cTitle)` | Create the window |
| `addLabel(nRelX, nRelY, cText)` | Add a label (positions are relative to the content area) |
| `addLabelEx(nRelX, nRelY, cText, nFontSize, nColor)` | Add a label with font size and color |
| `addButton(nRelX, nRelY, nWidth, nHeight, cText, cHandler)` | Add a button |
| `addCheckbox(nRelX, nRelY, cText, lChecked)` | Add a checkbox |
| `addTextBox(nRelX, nRelY, nWidth, nHeight, cText)` | Add a text box |
| `itemText(nItem)`, `setItemText(nItem, cValue)`, `itemChecked(nItem)`, `setItemChecked(nItem, lValue)` | Read/write content items (by adding order) |
| `contentCount()` | Number of content items (call it after adding an item to get its index) |
| `toggleMaximize()`, `toggleMinimize()`, `close()` | Window state |

Attributes: `cTitle`, `lResizable`, `lClosable`, `lIsActive`, `lMaximized`, `lMinimized`, `nMinWidth`, `nMinHeight`, `nMaxBoundsX`, `nMaxBoundsY`, `nMaxBoundsB` (maximize area), `cOnClose`, `aContentItems`.

### GUIWindowManager Class

| Method | Description |
|--------|-------------|
| `init(oKernel)` | Create the window manager |
| `addWindow(oWindow)` | Add a window (it becomes the active window) |
| `removeWindow(oWindow)` | Remove a window |
| `getActiveWindow()`, `count()`, `findWindow(cTitle)` | Windows information |
| `setRightToLeft(lValue)` | Right-to-left layout: mirror the window positions and set their `lRightToLeft` |
| `bringToFront(nIndex)`, `cycleWindows()` | Z-order |
| `handleMouseDown(nX, nY)`, `handleMouseDrag(nX, nY)`, `handleMouseUp()` | Mouse events (call them from the main loop) |
| `handleKeyboard(nKey)`, `handleCharInput(nCharCode)` | Keyboard events for the active window |
| `draw()` | Draw the windows |

---

## License

MIT License

The included Changa font is licensed under the SIL Open Font License 1.1.
