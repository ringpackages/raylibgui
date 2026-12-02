---
title: Movable windows
lead: Windows that the user can drag, resize, minimize, maximize and close, and the window manager.
---

## GUIMovableWindow Class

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

## GUIWindowManager Class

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


