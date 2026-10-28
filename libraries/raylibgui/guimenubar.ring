# Horizontal menu bar with dropdown menus and nested submenus

class GUIMenuBar from GUIWidget

	aMenus = []			# All menus (top-level menus and submenus)
	aTopMenuIndices = []		# Indices into aMenus for top-level menus only
	nSelectedIndex = 0		# Index into aTopMenuIndices (the selected top-level menu)
	nBarColor = NULL
	lMenuOpen = false
	aActiveSubmenuPath = []		# Open submenus: [[nMenuIndex, nItemIndex, nX, nY], ...]
	nMinDropdownWidth = 180
	nLastMenu = 0			# The last activated item (see getLastItem())
	nLastItem = 0

	func init oGUIKernel, nPosX, nPosY, nSizeW, nSizeH
		super.init(oGUIKernel, nPosX, nPosY, nSizeW, nSizeH)
		aMenus = []
		aTopMenuIndices = []
		aActiveSubmenuPath = []
		nBarColor = GUI_COLOR_PANEL_LIGHT
		lFocusable = false
		return self

	func createMenu cMenuTitle
		oMenu = new GUIMenu(oKernel)
		oMenu.setTitle(cMenuTitle)
		add(aMenus, oMenu)
		add(aTopMenuIndices, len(aMenus))
		return ref(aMenus[len(aMenus)])

	func isMenuIndex nMenu
		return nMenu >= 1 and nMenu <= len(aMenus)

	func addMenuItem nMenu, cItemText, cHandler
		if isMenuIndex(nMenu)
			oItem = new GUIMenuItem(cItemText, GUI_MENUITEM_NORMAL)
			oItem.setOnClick(cHandler)
			aMenus[nMenu].addMenuItem(oItem)
		ok
		return self

	func addMenuItemWithShortcut nMenu, cItemText, cHandler, cKeys
		if isMenuIndex(nMenu)
			oItem = new GUIMenuItem(cItemText, GUI_MENUITEM_NORMAL)
			oItem.setOnClick(cHandler)
			oItem.setShortcut(cKeys)
			aMenus[nMenu].addMenuItem(oItem)
		ok
		return self

	func addMenuCheckbox nMenu, cItemText, lValue, cHandler
		if isMenuIndex(nMenu)
			oItem = new GUIMenuItem(cItemText, GUI_MENUITEM_CHECKBOX)
			oItem.setChecked(lValue)
			oItem.setOnClick(cHandler)
			aMenus[nMenu].addMenuItem(oItem)
		ok
		return self

	func addMenuSeparator nMenu
		if isMenuIndex(nMenu)
			aMenus[nMenu].addMenuItem(new GUIMenuItem("", GUI_MENUITEM_SEPARATOR))
		ok
		return self

	func addSubmenu nMenu, cItemText
		# Add a submenu to a menu - returns the submenu index (used to add items)
		if !isMenuIndex(nMenu) return 0 ok
		oSubmenu = new GUIMenu(oKernel)
		oSubmenu.setTitle(cItemText)
		add(aMenus, oSubmenu)
		nSubmenu = len(aMenus)
		oItem = new GUIMenuItem(cItemText, GUI_MENUITEM_SUBMENU)
		oItem.setSubmenuIndex(nSubmenu)
		aMenus[nMenu].addMenuItem(oItem)
		return nSubmenu

	func getLastItem
		# The last activated item (use it in handlers, e.g. to read lChecked)
		if isMenuIndex(nLastMenu)
			if nLastItem >= 1 and nLastItem <= len(aMenus[nLastMenu].aItems)
				return ref(aMenus[nLastMenu].aItems[nLastItem])
			ok
		ok
		return NULL

	func getMenuCount
		return len(aMenus)

	func getTopLevelCount
		return len(aTopMenuIndices)

	func getTopMenuIdx nPos
		# The aMenus index of a top-level menu by its position (1-based)
		if nPos >= 1 and nPos <= len(aTopMenuIndices)
			return aTopMenuIndices[nPos]
		ok
		return 0

	func findSubmenuIndex nParentMenu, nItem
		return aMenus[nParentMenu].aItems[nItem].nSubmenuIndex

	# ---- Geometry ----

	func titleWidth nMenu
		return oKernel.guiMeasureText(aMenus[nMenu].cTitle, 14) + 16

	func topMenuX nPos
		# X position of a top-level menu title (the titles start from the right for right-to-left)
		nOffset = 10
		for nTop = 1 to nPos - 1
			nOffset += titleWidth(aTopMenuIndices[nTop])
		next
		return partX(nOffset, titleWidth(aTopMenuIndices[nPos]))

	func dropdownX nPos
		# X position of a top-level menu dropdown (aligned with the right side of its title for right-to-left)
		if !lRightToLeft return topMenuX(nPos) ok
		nMenu = aTopMenuIndices[nPos]
		return max(0, topMenuX(nPos) + titleWidth(nMenu) - dropdownWidth(nMenu))

	func dropdownWidth nMenu
		return max(nMinDropdownWidth, aMenus[nMenu].nWidth)

	func dropdownHeight nMenu
		nDropHeight = 16
		aItems = aMenus[nMenu].aItems
		nItemsLen = len(aItems)
		for nItem = 1 to nItemsLen
			nDropHeight += aItems[nItem].displayHeight()
		next
		return nDropHeight

	func itemY nMenu, nMenuY, nItem
		# Y position of an item inside a dropdown
		nItemY = nMenuY + 8
		for nPrev = 1 to nItem - 1
			nItemY += aMenus[nMenu].aItems[nPrev].displayHeight()
		next
		return nItemY

	func submenuX nParentMenu, nMenuX, nSubmenu
		# Submenus appear to the right (to the left for right-to-left menus),
		# or on the other side near the screen edge
		nRightX = nMenuX + dropdownWidth(nParentMenu) - 4
		nLeftX = nMenuX - dropdownWidth(nSubmenu) + 4
		if lRightToLeft
			if nLeftX < 0 return nRightX ok
			return nLeftX
		ok
		if nRightX + dropdownWidth(nSubmenu) > GUI_SCREEN_W return nLeftX ok
		return nRightX

	# ---- Drawing ----

	func draw
		if !lVisible return ok

		oKernel.guiDrawRect(nX, nY, nWidth, nHeight, nBarColor)
		oKernel.guiDrawLine(nX, nY + nHeight - 1, nX + nWidth, nY + nHeight - 1, GUI_COLOR_BORDER)

		# Top-level menu titles
		nMouseX = GetMouseX()
		nMouseY = GetMouseY()
		nTitleY = nY + (nHeight - 14) / 2
		nTopLen = len(aTopMenuIndices)
		for nTop = 1 to nTopLen
			nMenu = aTopMenuIndices[nTop]
			nTitleX = topMenuX(nTop)
			nTitleW = titleWidth(nMenu)
			lTitleHovered = oKernel.pointInRect(nMouseX, nMouseY, nTitleX, nY, nTitleW, nHeight)
			if nTop = nSelectedIndex and lMenuOpen
				oKernel.guiDrawRect(nTitleX, nY + 2, nTitleW, nHeight - 4, GUI_COLOR_PRIMARY)
				nTitleColor = WHITE
			but lTitleHovered
				oKernel.guiDrawRect(nTitleX, nY + 2, nTitleW, nHeight - 4, RAYLIBColor(60, 65, 80, 255))
				nTitleColor = GUI_COLOR_PRIMARY_LIGHT
			else
				nTitleColor = GUI_COLOR_TEXT
			ok
			oKernel.guiDrawText(aMenus[nMenu].cTitle, nTitleX + 8, nTitleY, 14, nTitleColor)
		next

		# Open menu dropdown
		if lMenuOpen and nSelectedIndex >= 1 and nSelectedIndex <= nTopLen
			drawMenuDropdown(nSelectedIndex)
		ok

	func drawMenuDropdown nTopPos
		drawMenuAt(aTopMenuIndices[nTopPos], dropdownX(nTopPos), nY + nHeight, 0)

	func drawMenuAt nMenu, nMenuX, nMenuY, nDepth
		nDropWidth = dropdownWidth(nMenu)
		nDropHeight = dropdownHeight(nMenu)

		# Dropdown background with shadow
		oKernel.guiDrawRect(nMenuX + 3, nMenuY + 3, nDropWidth, nDropHeight, RAYLIBColor(0, 0, 0, 80))
		oKernel.guiDrawRect(nMenuX, nMenuY, nDropWidth, nDropHeight, GUI_COLOR_PANEL_LIGHT)
		oKernel.guiDrawRectBorder(nMenuX, nMenuY, nDropWidth, nDropHeight, GUI_COLOR_BORDER_FOCUS)

		nMouseX = GetMouseX()
		nMouseY = GetMouseY()
		nMenuSelected = aMenus[nMenu].nSelectedIndex
		nItemY = nMenuY + 8
		nItemsLen = len(aMenus[nMenu].aItems)
		for nItem = 1 to nItemsLen
			oItem = aMenus[nMenu].aItems[nItem]

			if oItem.isSeparator()
				oKernel.guiDrawLine(nMenuX + 8, nItemY + 4, nMenuX + nDropWidth - 8, nItemY + 4, GUI_COLOR_BORDER)
				nItemY += 10
				loop
			ok

			nItemH = 26
			lItemHovered = oKernel.pointInRect(nMouseX, nMouseY, nMenuX + 4, nItemY, nDropWidth - 8, nItemH - 2)
			if nItem = nMenuSelected
				oKernel.guiDrawRect(nMenuX + 4, nItemY, nDropWidth - 8, nItemH - 2, GUI_COLOR_SELECT)
			but lItemHovered
				oKernel.guiDrawRect(nMenuX + 4, nItemY, nDropWidth - 8, nItemH - 2, RAYLIBColor(60, 65, 80, 255))
			ok

			# Checkbox (at the start of the item: the right side for right-to-left menus)
			nTextOffset = 12
			if oItem.cItemType = GUI_MENUITEM_CHECKBOX
				cCheck = "[ ] "
				if oItem.lChecked cCheck = "[X] " ok
				nCheckColor = GUI_COLOR_TEXT
				if nItem = nMenuSelected nCheckColor = GUI_COLOR_SELECT_TEXT ok
				nCheckWidth = oKernel.guiMeasureText(cCheck, 14)
				oKernel.guiDrawText(cCheck, itemPartX(nMenuX, nDropWidth, nTextOffset, nCheckWidth),
					nItemY + 5, 14, nCheckColor)
				nTextOffset += 36
			ok

			# Item text
			nItemColor = GUI_COLOR_TEXT
			if !oItem.lEnabled
				nItemColor = GUI_COLOR_TEXT_DIM
			but nItem = nMenuSelected
				nItemColor = GUI_COLOR_SELECT_TEXT
			but lItemHovered
				nItemColor = GUI_COLOR_PRIMARY_LIGHT
			ok
			nTextWidth = oKernel.guiMeasureText(oItem.cText, 14)
			oKernel.guiDrawText(oItem.cText, itemPartX(nMenuX, nDropWidth, nTextOffset, nTextWidth),
				nItemY + 5, 14, nItemColor)

			# Submenu arrow or shortcut (at the end of the item)
			if oItem.cItemType = GUI_MENUITEM_SUBMENU
				cArrow = ">>>"
				if lRightToLeft cArrow = "<<<" ok
				nArrowWidth = oKernel.guiMeasureText(cArrow, 14)
				oKernel.guiDrawText(cArrow, itemPartX(nMenuX, nDropWidth, nDropWidth - 8 - nArrowWidth, nArrowWidth),
					nItemY + 5, 14, nItemColor)
			but len(oItem.cShortcut) > 0
				nShortcutWidth = oKernel.guiMeasureText(oItem.cShortcut, 12)
				oKernel.guiDrawText(oItem.cShortcut,
					itemPartX(nMenuX, nDropWidth, nDropWidth - nShortcutWidth - 12, nShortcutWidth),
					nItemY + 6, 12, GUI_COLOR_TEXT_DIM)
			ok

			# Draw the open submenu (if this item opened it)
			if oItem.cItemType = GUI_MENUITEM_SUBMENU and nDepth < len(aActiveSubmenuPath)
				aOpen = aActiveSubmenuPath[nDepth + 1]
				if aOpen[1] = nMenu and aOpen[2] = nItem
					nSubmenu = oItem.nSubmenuIndex
					if nSubmenu > 0
						drawMenuAt(nSubmenu, submenuX(nMenu, nMenuX, nSubmenu), nItemY - 8, nDepth + 1)
					ok
				ok
			ok

			nItemY += nItemH
		next

	# ---- Events ----

	func handleEvent oEvent
		if oEvent.nType = GUI_EVT_KEY
			return handleKeyboard(oEvent.nKey)
		ok
		if oEvent.nType = GUI_EVT_MOUSE
			return handleMouse(oEvent.nMouseX, oEvent.nMouseY)
		ok
		return false

	func currentMenuIndex
		# The deepest open submenu, or the selected top-level menu
		nPathLen = len(aActiveSubmenuPath)
		if nPathLen > 0
			aLast = aActiveSubmenuPath[nPathLen]
			return findSubmenuIndex(aLast[1], aLast[2])
		ok
		return getTopMenuIdx(nSelectedIndex)

	func closeDeepestSubmenu
		del(aActiveSubmenuPath, len(aActiveSubmenuPath))

	func activateItem nMenu, nItem
		# Toggle checkboxes, call the item handler and close the menu
		oItem = aMenus[nMenu].aItems[nItem]
		if oItem.cItemType = GUI_MENUITEM_CHECKBOX
			aMenus[nMenu].aItems[nItem].lChecked = !oItem.lChecked
		ok
		nLastMenu = nMenu
		nLastItem = nItem
		cHandler = oItem.cOnClick
		if cHandler != NULL
			call cHandler()
		ok
		closeMenu()

	func itemPartX nMenuX, nDropWidth, nOffset, nPartWidth
		# X of a part inside a dropdown item (mirrored for right-to-left menus)
		if lRightToLeft return nMenuX + nDropWidth - nOffset - nPartWidth ok
		return nMenuX + nOffset

	func handleKeyboard nKey
		nKey = visualKey(nKey)
		nTopLen = len(aTopMenuIndices)

		# F2 activates the menu bar
		if nKey = KEY_F2
			if !lMenuOpen
				nSelectedIndex = 1
				openCurrentMenu()
			ok
			return true
		ok

		if !lMenuOpen return false ok

		# ESC - close the deepest submenu or the menu
		if nKey = KEY_ESCAPE
			if len(aActiveSubmenuPath) > 0
				closeDeepestSubmenu()
			else
				closeMenu()
			ok
			return true
		ok

		nMenu = currentMenuIndex()
		nSelItem = 0
		cSelType = ""
		if nMenu > 0
			nSelItem = aMenus[nMenu].nSelectedIndex
			if nSelItem >= 1 and nSelItem <= len(aMenus[nMenu].aItems)
				cSelType = aMenus[nMenu].aItems[nSelItem].cItemType
			else
				nSelItem = 0
			ok
		ok

		# LEFT - close the submenu or go to the previous top-level menu
		if nKey = KEY_LEFT
			if len(aActiveSubmenuPath) > 0
				closeDeepestSubmenu()
			else
				nSelectedIndex -= 1
				if nSelectedIndex < 1 nSelectedIndex = nTopLen ok
				openCurrentMenu()
			ok
			return true
		ok

		# RIGHT - open the submenu or go to the next top-level menu
		if nKey = KEY_RIGHT
			if cSelType = GUI_MENUITEM_SUBMENU
				openSubmenuByKeyboard(nMenu, nSelItem)
				return true
			ok
			nSelectedIndex += 1
			if nSelectedIndex > nTopLen nSelectedIndex = 1 ok
			openCurrentMenu()
			return true
		ok

		# UP/DOWN - move the selection in the current menu
		if nKey = KEY_UP
			if nMenu > 0 aMenus[nMenu].moveUp() ok
			return true
		ok
		if nKey = KEY_DOWN
			if nMenu > 0 aMenus[nMenu].moveDown() ok
			return true
		ok

		# ENTER/SPACE - activate the item or open the submenu
		if guiIsActivateKey(nKey)
			if nSelItem > 0
				if cSelType = GUI_MENUITEM_SUBMENU
					openSubmenuByKeyboard(nMenu, nSelItem)
				else
					activateItem(nMenu, nSelItem)
				ok
			ok
			return true
		ok

		return false

	func openSubmenuByKeyboard nParentMenu, nItem
		nSubmenu = aMenus[nParentMenu].aItems[nItem].nSubmenuIndex
		if nSubmenu < 1 return ok

		# Parent menu position
		nPathLen = len(aActiveSubmenuPath)
		if nPathLen = 0
			nMenuX = dropdownX(nSelectedIndex)
			nMenuY = nY + nHeight
		else
			nMenuX = aActiveSubmenuPath[nPathLen][3]
			nMenuY = aActiveSubmenuPath[nPathLen][4]
		ok

		nSubY = itemY(nParentMenu, nMenuY, nItem) - 8
		add(aActiveSubmenuPath, [nParentMenu, nItem, submenuX(nParentMenu, nMenuX, nSubmenu), nSubY])
		aMenus[nSubmenu].nSelectedIndex = 1

	func handleMouse nMouseX, nMouseY
		nTopLen = len(aTopMenuIndices)

		# Click on the menu bar titles (top-level only)
		if nMouseY >= nY and nMouseY < nY + nHeight
			for nTop = 1 to nTopLen
				nMenu = aTopMenuIndices[nTop]
				nTitleX = topMenuX(nTop)
				nTitleW = titleWidth(nMenu)
				if nMouseX >= nTitleX and nMouseX < nTitleX + nTitleW
					if lMenuOpen and nSelectedIndex = nTop
						closeMenu()
					else
						nSelectedIndex = nTop
						aMenus[nMenu].nSelectedIndex = 1
						aActiveSubmenuPath = []
						lMenuOpen = true
					ok
					return true
				ok
			next
		ok

		if !lMenuOpen return false ok

		# Click on an open submenu (the deepest first)
		for nDepth = len(aActiveSubmenuPath) to 1 step -1
			aOpen = aActiveSubmenuPath[nDepth]
			nSubmenu = findSubmenuIndex(aOpen[1], aOpen[2])
			if nSubmenu > 0
				if handleMenuClick(nSubmenu, aOpen[3], aOpen[4], nMouseX, nMouseY, nDepth) > 0
					return true
				ok
			ok
		next

		# Click on the main dropdown
		if nSelectedIndex >= 1 and nSelectedIndex <= nTopLen
			if handleMenuClick(aTopMenuIndices[nSelectedIndex], dropdownX(nSelectedIndex),
			   nY + nHeight, nMouseX, nMouseY, 0) > 0
				return true
			ok
		ok

		# Click outside - close the menu
		closeMenu()
		return false

	func handleMenuClick nMenu, nMenuX, nMenuY, nMouseX, nMouseY, nDepth
		# Returns: 0 = not handled, 1 = handled (keep open), 2 = handled (menu closed)
		nDropWidth = dropdownWidth(nMenu)
		if !oKernel.pointInRect(nMouseX, nMouseY, nMenuX, nMenuY, nDropWidth, dropdownHeight(nMenu))
			return 0
		ok

		nItemY = nMenuY + 8
		nItemsLen = len(aMenus[nMenu].aItems)
		for nItem = 1 to nItemsLen
			oItem = aMenus[nMenu].aItems[nItem]
			if oItem.isSeparator()
				nItemY += 10
				loop
			ok
			if nMouseY >= nItemY and nMouseY < nItemY + 24
				if !oItem.lEnabled return 1 ok
				aMenus[nMenu].nSelectedIndex = nItem
				if oItem.cItemType = GUI_MENUITEM_SUBMENU
					openSubmenuAt(nMenu, nItem, submenuX(nMenu, nMenuX, oItem.nSubmenuIndex),
						nItemY - 8, nDepth)
					return 1
				ok
				activateItem(nMenu, nItem)
				return 2
			ok
			nItemY += 26
		next
		return 1

	func openSubmenuAt nParentMenu, nItem, nSubX, nSubY, nDepth
		# Close the submenus deeper than this level, then open the new one
		while len(aActiveSubmenuPath) > nDepth
			closeDeepestSubmenu()
		end
		add(aActiveSubmenuPath, [nParentMenu, nItem, nSubX, nSubY])
		nSubmenu = findSubmenuIndex(nParentMenu, nItem)
		if nSubmenu > 0
			aMenus[nSubmenu].nSelectedIndex = 1
		ok

	func openCurrentMenu
		if nSelectedIndex < 1 or nSelectedIndex > len(aTopMenuIndices) return ok
		aMenus[aTopMenuIndices[nSelectedIndex]].nSelectedIndex = 1
		aActiveSubmenuPath = []
		lMenuOpen = true

	func closeMenu
		if nSelectedIndex >= 1 and nSelectedIndex <= len(aTopMenuIndices)
			aMenus[aTopMenuIndices[nSelectedIndex]].lVisible = false
		ok
		aActiveSubmenuPath = []
		lMenuOpen = false
		nSelectedIndex = 0
