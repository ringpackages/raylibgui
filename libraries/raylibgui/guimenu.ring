# Dropdown menu

class GUIMenu

	oKernel = NULL
	aItems = []
	nX = 0
	nY = 0
	nWidth = 0
	nHeight = 0
	nSelectedIndex = 1
	lVisible = false
	cTitle = ""
	nCornerRadius = 4
	nItemHeight = 26
	nPadding = 8

	func init oGUIKernel
		oKernel = ref(oGUIKernel)
		aItems = []
		return self

	func setTitle cMenuTitle
		cTitle = cMenuTitle
		return self

	func addMenuItem oItem
		add(aItems, oItem)
		calculateSize()
		return ref(aItems[len(aItems)])

	func addItem cItemText, cHandler
		addNormalItem(cItemText, cHandler)
		return self

	func addNormalItem cItemText, cHandler
		oItem = new GUIMenuItem(cItemText, GUI_MENUITEM_NORMAL)
		oItem.setOnClick(cHandler)
		return addMenuItem(oItem)

	func addCheckboxItem cItemText, lValue, cHandler
		oItem = new GUIMenuItem(cItemText, GUI_MENUITEM_CHECKBOX)
		oItem.setChecked(lValue)
		oItem.setOnClick(cHandler)
		return addMenuItem(oItem)

	func addSeparator
		addMenuItem(new GUIMenuItem("", GUI_MENUITEM_SEPARATOR))
		return self

	func addSubmenuItem cItemText, oMenu
		oItem = new GUIMenuItem(cItemText, GUI_MENUITEM_SUBMENU)
		oItem.setSubmenu(oMenu)
		addMenuItem(oItem)
		return self

	func calculateSize
		nMaxChars = 0
		nTotalHeight = 0
		for oItem in aItems
			nMaxChars = max(nMaxChars, oItem.getDisplayWidth())
			if oItem.isSeparator()
				nTotalHeight += 10
			else
				nTotalHeight += nItemHeight
			ok
		next
		nWidth = max(120, nMaxChars * 8 + nPadding * 2 + 20)		# Approximate character width
		nHeight = nTotalHeight + nPadding * 2

	func skipSeparators nIndex, nDirection
		# Move from nIndex in nDirection until a non-separator item (or the list end)
		nItemsLen = len(aItems)
		while nIndex >= 1 and nIndex <= nItemsLen and aItems[nIndex].isSeparator()
			nIndex += nDirection
		end
		return nIndex

	func show nPosX, nPosY
		nX = nPosX
		nY = nPosY
		lVisible = true
		nSelectedIndex = skipSeparators(1, 1)

	func hide
		lVisible = false

	func draw
		if !lVisible or nHeight < 1 return ok
		nRound = nCornerRadius * 1.0 / nHeight

		# Menu background with shadow
		oKernel.guiDrawRect(nX + 3, nY + 3, nWidth, nHeight, RAYLIBColor(0, 0, 0, 80))
		oKernel.guiDrawRectRounded(nX, nY, nWidth, nHeight, nRound, GUI_COLOR_PANEL_LIGHT)
		oKernel.guiDrawRectRoundedBorder(nX, nY, nWidth, nHeight, nRound, 1, GUI_COLOR_BORDER)

		nMouseX = GetMouseX()
		nMouseY = GetMouseY()
		nItemY = nY + nPadding
		nItemsLen = len(aItems)
		for nItem = 1 to nItemsLen
			oItem = ref(aItems[nItem])
			if oItem.isSeparator()
				oKernel.guiDrawLine(nX + nPadding, nItemY + 5, nX + nWidth - nPadding, nItemY + 5, GUI_COLOR_BORDER)
				nItemY += 10
				loop
			ok

			lItemHovered = oKernel.pointInRect(nMouseX, nMouseY, nX, nItemY, nWidth, nItemHeight)
			if nItem = nSelectedIndex
				oKernel.guiDrawRect(nX + 4, nItemY, nWidth - 8, nItemHeight, GUI_COLOR_SELECT)
			but lItemHovered
				oKernel.guiDrawRect(nX + 4, nItemY, nWidth - 8, nItemHeight, RAYLIBColor(60, 65, 80, 255))
			ok

			nTextX = nX + nPadding
			if oItem.cItemType = GUI_MENUITEM_CHECKBOX
				cCheck = "[ ] "
				if oItem.lChecked cCheck = "[x] " ok
				oKernel.guiDrawText(cCheck, nTextX, nItemY + 5, 14, GUI_COLOR_TEXT_DIM)
				nTextX += 32
			ok

			nItemColor = GUI_COLOR_TEXT
			if !oItem.lEnabled
				nItemColor = GUI_COLOR_TEXT_DIM
			but nItem = nSelectedIndex
				nItemColor = GUI_COLOR_SELECT_TEXT
			but lItemHovered
				nItemColor = GUI_COLOR_PRIMARY_LIGHT
			ok
			oKernel.guiDrawText(oItem.cText, nTextX, nItemY + 5, 14, nItemColor)

			if len(oItem.cShortcut) > 0
				nShortcutWidth = oKernel.guiMeasureText(oItem.cShortcut, 12)
				oKernel.guiDrawText(oItem.cShortcut, nX + nWidth - nPadding - nShortcutWidth - 4,
					nItemY + 6, 12, GUI_COLOR_TEXT_DIM)
			ok

			if oItem.cItemType = GUI_MENUITEM_SUBMENU
				oKernel.guiDrawText(">", nX + nWidth - nPadding - 8, nItemY + 5, 14, GUI_COLOR_TEXT_DIM)
			ok

			nItemY += nItemHeight
		next

	func itemIndexAt nMouseY
		# Index of the (non-separator) item at the Y position (0 if none)
		nItemY = nY + nPadding
		nItemsLen = len(aItems)
		for nItem = 1 to nItemsLen
			if aItems[nItem].isSeparator()
				nItemY += 10
			else
				if nMouseY >= nItemY and nMouseY < nItemY + nItemHeight
					return nItem
				ok
				nItemY += nItemHeight
			ok
		next
		return 0

	func handleClick nMouseX, nMouseY
		if !lVisible return NULL ok
		if nMouseX < nX or nMouseX >= nX + nWidth return NULL ok
		nItem = itemIndexAt(nMouseY)
		if nItem = 0 return NULL ok
		if !aItems[nItem].lEnabled return NULL ok
		nSelectedIndex = nItem
		cHandler = aItems[nItem].cOnClick
		if cHandler != NULL
			call cHandler()
		ok
		return ref(aItems[nItem])

	func moveUp
		nItemsLen = len(aItems)
		if nItemsLen = 0 return ok
		nSelectedIndex = skipSeparators(nSelectedIndex - 1, -1)
		if nSelectedIndex < 1
			nSelectedIndex = skipSeparators(nItemsLen, -1)
		ok

	func moveDown
		nItemsLen = len(aItems)
		if nItemsLen = 0 return ok
		nSelectedIndex = skipSeparators(nSelectedIndex + 1, 1)
		if nSelectedIndex > nItemsLen
			nSelectedIndex = skipSeparators(1, 1)
		ok

	func selectCurrent
		oItem = getSelectedItem()
		if oItem != NULL
			if oItem.lEnabled and oItem.cOnClick != NULL
				cHandler = oItem.cOnClick
				call cHandler()
				return oItem
			ok
		ok
		return NULL

	func getSelectedItem
		if nSelectedIndex >= 1 and nSelectedIndex <= len(aItems)
			return ref(aItems[nSelectedIndex])
		ok
		return NULL

	func getItemAt nMouseY
		nItem = itemIndexAt(nMouseY)
		if nItem = 0 return NULL ok
		return ref(aItems[nItem])

	func selectItemAt nMouseY
		nItem = itemIndexAt(nMouseY)
		if nItem > 0
			nSelectedIndex = nItem
		ok
