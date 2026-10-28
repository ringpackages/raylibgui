class GUIListBox from GUIWidget

	aItems = []
	nSelectedIndex = 1
	nScrollOffset = 0
	nItemHeight = 24
	nCornerRadius = 4

	func init oGUIKernel, nPosX, nPosY, nSizeW, nSizeH
		super.init(oGUIKernel, nPosX, nPosY, nSizeW, nSizeH)
		aItems = []
		return self

	func addItem cItem
		add(aItems, cItem)

	func clear
		aItems = []
		nSelectedIndex = 1
		nScrollOffset = 0

	func count
		return len(aItems)

	func draw
		if !lVisible return ok
		drawInputFrame(nCornerRadius)

		oKernel.guiScissorBegin(nX + 2, nY + 2, nWidth - 4, nHeight - 4)
		nVisCount = floor((nHeight - 4) / nItemHeight)
		adjustScroll(nVisCount)

		nMouseX = GetMouseX()
		nMouseY = GetMouseY()
		nItemsLen = len(aItems)
		for nRow = 1 to nVisCount
			nIndex = nScrollOffset + nRow
			if nIndex > nItemsLen exit ok
			nItemY = nY + 2 + (nRow - 1) * nItemHeight
			lItemHovered = oKernel.pointInRect(nMouseX, nMouseY, nX, nItemY, nWidth, nItemHeight)

			if nIndex = nSelectedIndex and lFocused
				oKernel.guiDrawRect(nX + 2, nItemY, nWidth - 4, nItemHeight, GUI_COLOR_SELECT)
				nItemColor = GUI_COLOR_SELECT_TEXT
			but nIndex = nSelectedIndex
				oKernel.guiDrawRect(nX + 2, nItemY, nWidth - 4, nItemHeight,
					RAYLIBColor(50, 55, 68, 255))
				nItemColor = GUI_COLOR_TEXT
			but lItemHovered
				oKernel.guiDrawRect(nX + 2, nItemY, nWidth - 4, nItemHeight,
					RAYLIBColor(45, 50, 62, 255))
				nItemColor = GUI_COLOR_PRIMARY_LIGHT
			else
				nItemColor = GUI_COLOR_TEXT
			ok
			oKernel.guiDrawText(aItems[nIndex], alignX(nX + 10, nWidth - 20,
				oKernel.guiMeasureText(aItems[nIndex], 14)), nItemY + 4, 14, nItemColor)
		next
		oKernel.guiScissorEnd()

	func adjustScroll nVisCount
		nItemsLen = len(aItems)
		if nSelectedIndex > nScrollOffset + nVisCount
			nScrollOffset = nSelectedIndex - nVisCount
		ok
		if nSelectedIndex <= nScrollOffset
			nScrollOffset = nSelectedIndex - 1
		ok
		if nScrollOffset > nItemsLen - nVisCount
			nScrollOffset = nItemsLen - nVisCount
		ok
		if nScrollOffset < 0 nScrollOffset = 0 ok

	func handleEvent oEvent
		nItemsLen = len(aItems)
		if oEvent.nType = GUI_EVT_KEY
			nKey = oEvent.nKey
			if nKey = KEY_UP and nSelectedIndex > 1
				nSelectedIndex -= 1
			ok
			if nKey = KEY_DOWN and nSelectedIndex < nItemsLen
				nSelectedIndex += 1
			ok
			if nKey = KEY_HOME and nItemsLen > 0
				nSelectedIndex = 1
			ok
			if nKey = KEY_END and nItemsLen > 0
				nSelectedIndex = nItemsLen
			ok
		ok
		if oEvent.nType = GUI_EVT_MOUSE
			nClickIndex = nScrollOffset + floor((oEvent.nMouseY - nY - 2) / nItemHeight) + 1
			if nClickIndex >= 1 and nClickIndex <= nItemsLen
				nSelectedIndex = nClickIndex
			ok
		ok

	func getSelected
		if nSelectedIndex >= 1 and nSelectedIndex <= len(aItems)
			return aItems[nSelectedIndex]
		ok
		return ""

	func handleWheel nDelta
		if nDelta > 0 and nSelectedIndex > 1
			nSelectedIndex -= 1
		but nDelta < 0 and nSelectedIndex < len(aItems)
			nSelectedIndex += 1
		ok
