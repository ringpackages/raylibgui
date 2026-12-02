---
title: Widgets, grid, menus and trees
lead: The widgets, the data grid, the menu bar and menus, and the tree view.
---

## Widgets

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

## GUIGrid Class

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

## GUIMenuBar Class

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

## GUIMenu and GUIMenuItem Classes

`GUIMenu` (attributes: `cTitle`, `aItems`, `nSelectedIndex`) is a dropdown menu that can also be used alone: `addItem()`, `addNormalItem()`, `addCheckboxItem()`, `addSeparator()`, `addSubmenuItem()` (only `GUIMenuBar` opens submenus; a standalone menu shows the arrow), `show(nX, nY)`, `hide()`, `draw()`, `handleClick(nMouseX, nMouseY)`, `moveUp()`, `moveDown()`, `selectCurrent()`, `getSelectedItem()`.

`GUIMenuItem` attributes: `cText`, `cItemType`, `lEnabled`, `lChecked`, `cShortcut`, `cOnClick`, `nSubmenuIndex`.

## GUITreeView and GUITreeNode Classes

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

