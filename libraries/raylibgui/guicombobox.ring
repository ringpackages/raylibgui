class GUIComboBox from GUIWidget

	aItems = []
	nSelectedIndex = 1
	lExpanded = false
	nCornerRadius = 4
	nDropItemHeight = 26

	func init oGUIKernel, nPosX, nPosY, nSizeW, nSizeH
		super.init(oGUIKernel, nPosX, nPosY, nSizeW, nSizeH)
		aItems = []
		return self

	func addItem cItem
		add(aItems, cItem)

	func clear
		aItems = []
		nSelectedIndex = 1
		lExpanded = false

	func count
		return len(aItems)

	func dropdownHeight
		return len(aItems) * nDropItemHeight + 4

	func draw
		if !lVisible return ok
		drawInputFrame(nCornerRadius)

		# The text area is beside the arrow (the arrow is on the left for right-to-left combo boxes)
		nTextAreaX = partX(8, nWidth - 32)
		cSelected = getSelected()
		oKernel.guiScissorBegin(nTextAreaX, nY, nWidth - 32, nHeight)
		oKernel.guiDrawText(cSelected, alignX(nTextAreaX, nWidth - 32, oKernel.guiMeasureText(cSelected, 14)),
			nY + (nHeight - 14) / 2, 14, GUI_COLOR_TEXT)
		oKernel.guiScissorEnd()

		nArrowX = partX(nWidth - 20, 10)
		nArrowY = nY + nHeight / 2
		nArrowColor = GUI_COLOR_TEXT_DIM
		if lHovered or lFocused nArrowColor = GUI_COLOR_PRIMARY_LIGHT ok
		if lExpanded
			DrawTriangle(Vector2(nArrowX, nArrowY + 4), Vector2(nArrowX + 10, nArrowY + 4),
				Vector2(nArrowX + 5, nArrowY - 4), nArrowColor)
		else
			DrawTriangle(Vector2(nArrowX, nArrowY - 4), Vector2(nArrowX + 10, nArrowY - 4),
				Vector2(nArrowX + 5, nArrowY + 4), nArrowColor)
		ok

	func drawDropdown
		if !lVisible or !lExpanded return ok
		nMouseX = GetMouseX()
		nMouseY = GetMouseY()
		nDropY = nY + nHeight
		nDropHeight = dropdownHeight()
		oKernel.guiDrawRect(nX, nDropY, nWidth, nDropHeight, GUI_COLOR_PANEL_LIGHT)
		oKernel.guiDrawRectBorder(nX, nDropY, nWidth, nDropHeight, GUI_COLOR_BORDER_FOCUS)
		nItemsLen = len(aItems)
		for nItem = 1 to nItemsLen
			nItemY = nDropY + 2 + (nItem - 1) * nDropItemHeight
			lItemHovered = oKernel.pointInRect(nMouseX, nMouseY, nX, nItemY, nWidth, 24)
			if nItem = nSelectedIndex
				oKernel.guiDrawRect(nX + 2, nItemY, nWidth - 4, 24, GUI_COLOR_SELECT)
				nItemColor = GUI_COLOR_SELECT_TEXT
			but lItemHovered
				oKernel.guiDrawRect(nX + 2, nItemY, nWidth - 4, 24, RAYLIBColor(55, 60, 75, 255))
				nItemColor = GUI_COLOR_PRIMARY_LIGHT
			else
				nItemColor = GUI_COLOR_TEXT
			ok
			oKernel.guiDrawText(aItems[nItem], alignX(nX + 10, nWidth - 20,
				oKernel.guiMeasureText(aItems[nItem], 14)), nItemY + 5, 14, nItemColor)
		next

	func handleEvent oEvent
		if oEvent.nType = GUI_EVT_KEY
			nKey = oEvent.nKey
			if guiIsActivateKey(nKey)
				lExpanded = !lExpanded
			ok
			if nKey = KEY_UP and nSelectedIndex > 1
				nSelectedIndex -= 1
			ok
			if nKey = KEY_DOWN and nSelectedIndex < len(aItems)
				nSelectedIndex += 1
			ok
		ok
		if oEvent.nType = GUI_EVT_MOUSE
			if lExpanded
				# Select the clicked item (if any) and close the dropdown
				nDropY = nY + nHeight
				nItemsLen = len(aItems)
				for nItem = 1 to nItemsLen
					nItemY = nDropY + 2 + (nItem - 1) * nDropItemHeight
					if oKernel.pointInRect(oEvent.nMouseX, oEvent.nMouseY, nX, nItemY, nWidth, 24)
						nSelectedIndex = nItem
						exit
					ok
				next
				lExpanded = false
			but oKernel.pointInRect(oEvent.nMouseX, oEvent.nMouseY, nX, nY, nWidth, nHeight)
				lExpanded = true
			ok
		ok

	func getSelected
		if nSelectedIndex >= 1 and nSelectedIndex <= len(aItems)
			return aItems[nSelectedIndex]
		ok
		return ""
