---
title: Kernel, events and functions
lead: The kernel, the events, the event manager, the base widget, the functions and the colors.
---

## Functions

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

## Constants and Globals

| Name | Description |
|------|-------------|
| `GUI_SCREEN_W`, `GUI_SCREEN_H` | Screen size (default: 1024 x 700) |
| `GUI_EVT_NONE`, `GUI_EVT_KEY`, `GUI_EVT_MOUSE`, `GUI_EVT_CHAR` | Event types |
| `GUI_MENUITEM_NORMAL`, `GUI_MENUITEM_SEPARATOR`, `GUI_MENUITEM_CHECKBOX`, `GUI_MENUITEM_SUBMENU` | Menu item types |
| `GUI_CONTENT_LABEL`, `GUI_CONTENT_BUTTON`, `GUI_CONTENT_CHECKBOX`, `GUI_CONTENT_TEXTBOX` | Movable window content item types |
| `GUI_RESIZE_NONE`, `GUI_RESIZE_RIGHT`, `GUI_RESIZE_BOTTOM`, `GUI_RESIZE_CORNER` | Movable window resize edges |

### Colors

`GUI_COLOR_BG`, `GUI_COLOR_PANEL`, `GUI_COLOR_PANEL_LIGHT`, `GUI_COLOR_BORDER`, `GUI_COLOR_BORDER_FOCUS`, `GUI_COLOR_TEXT`, `GUI_COLOR_TEXT_DIM`, `GUI_COLOR_PRIMARY`, `GUI_COLOR_PRIMARY_LIGHT`, `GUI_COLOR_PRIMARY_DARK`, `GUI_COLOR_ACCENT`, `GUI_COLOR_DANGER`, `GUI_COLOR_INPUT_BG`, `GUI_COLOR_INPUT_BORDER`, `GUI_COLOR_BUTTON`, `GUI_COLOR_BUTTON_HOVER`, `GUI_COLOR_BUTTON_PRESS`, `GUI_COLOR_SELECT`, `GUI_COLOR_SELECT_TEXT`

Assign new colors (using `RAYLIBColor(r, g, b, a)`) before creating the widgets to change the theme.


## GUIKernel Class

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

## GUIEvent Class

| Attribute | Description |
|-----------|-------------|
| `nType` | Event type (`GUI_EVT_KEY`, `GUI_EVT_MOUSE` or `GUI_EVT_CHAR`) |
| `nKey` | RayLib key code (key events) |
| `nCharCode` | Unicode codepoint of the typed character (char events, from RayLib `GetCharPressed()`) |
| `nMouseX`, `nMouseY`, `nMouseBtn` | Mouse position and button (mouse events) |

## GUIEventManager Class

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


## GUIWidget Class (Base Class)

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

