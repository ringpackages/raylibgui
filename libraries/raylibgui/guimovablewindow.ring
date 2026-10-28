# Draggable, resizable window with minimize/maximize/close buttons
# Content items use positions relative to the window content area

class GUIMovableWindow from GUIWidget

	cTitle = ""
	nTitleHeight = 28
	nMinWidth = 150
	nMinHeight = 120
	lDragging = false
	nDragOffsetX = 0
	nDragOffsetY = 0
	lResizing = false
	nResizeEdge = GUI_RESIZE_NONE
	lResizable = true
	lClosable = true
	lIsActive = false
	cOnClose = NULL

	# Maximize/Minimize state
	lMaximized = false
	lMinimized = false
	nSavedX = 0
	nSavedY = 0
	nSavedWidth = 0
	nSavedHeight = 0
	nSavedMinHeight = 0		# Height before minimize
	nMaxBoundsX = 0			# Top-left X for maximize (e.g. 0)
	nMaxBoundsY = 0			# Top-left Y for maximize (e.g. 28 for below the menu bar)
	nMaxBoundsB = 0			# Bottom offset for maximize (e.g. 28 for the status bar)

	# Content
	aContentItems = []
	nFocusedItem = 0		# Index of the focused content item (0 = none)
	nCursorPos = 0			# Cursor position within the focused textbox
	nCursorBlink = 0		# Blink counter (frames)

	nTitleBgColor = NULL
	nTitleBgActiveColor = NULL
	nTitleTextColor = NULL
	nBodyBgColor = NULL
	nBorderColor = NULL
	nBorderActiveColor = NULL

	func init oGUIKernel, nPosX, nPosY, nSizeW, nSizeH, cWindowTitle
		super.init(oGUIKernel, nPosX, nPosY, nSizeW, nSizeH)
		cTitle = cWindowTitle
		nTitleBgColor = GUI_COLOR_PANEL_LIGHT
		nTitleBgActiveColor = GUI_COLOR_PRIMARY
		nTitleTextColor = GUI_COLOR_TEXT
		nBodyBgColor = GUI_COLOR_PANEL
		nBorderColor = GUI_COLOR_BORDER
		nBorderActiveColor = GUI_COLOR_BORDER_FOCUS
		aContentItems = []
		lFocusable = false
		return self

	# ---- Content ----

	func addLabel nRelX, nRelY, cLabel
		add(aContentItems, [GUI_CONTENT_LABEL, nRelX, nRelY, 0, 0, cLabel, 14, GUI_COLOR_TEXT])
		return self

	func addLabelEx nRelX, nRelY, cLabel, nLabelFontSize, nColor
		add(aContentItems, [GUI_CONTENT_LABEL, nRelX, nRelY, 0, 0, cLabel, nLabelFontSize, nColor])
		return self

	func addButton nRelX, nRelY, nBtnWidth, nBtnHeight, cLabel, cHandler
		add(aContentItems, [GUI_CONTENT_BUTTON, nRelX, nRelY, nBtnWidth, nBtnHeight, cLabel, cHandler])
		return self

	func addCheckbox nRelX, nRelY, cLabel, lValue
		add(aContentItems, [GUI_CONTENT_CHECKBOX, nRelX, nRelY, 0, 0, cLabel, lValue])
		return self

	func addTextBox nRelX, nRelY, nBoxWidth, nBoxHeight, cValue
		add(aContentItems, [GUI_CONTENT_TEXTBOX, nRelX, nRelY, nBoxWidth, nBoxHeight, cValue])
		return self

	func itemText nItem
		return aContentItems[nItem][GUI_ITEM_TEXT]

	func setItemText nItem, cValue
		aContentItems[nItem][GUI_ITEM_TEXT] = cValue

	func itemChecked nItem
		return aContentItems[nItem][GUI_ITEM_EXTRA]

	func toggleItem nItem
		aContentItems[nItem][GUI_ITEM_EXTRA] = !aContentItems[nItem][GUI_ITEM_EXTRA]

	func setItemChecked nItem, lValue
		aContentItems[nItem][GUI_ITEM_EXTRA] = lValue

	func contentCount
		# Number of content items (the index of the last added item)
		return len(aContentItems)

	func callItemHandler nItem
		cHandler = aContentItems[nItem][GUI_ITEM_EXTRA]
		if cHandler != NULL
			call cHandler()
		ok

	# ---- Drawing ----

	func draw
		if !lVisible return ok

		# Minimized - just draw the title bar
		if lMinimized
			drawMinimized()
			return
		ok

		# Shadow and body
		oKernel.guiDrawRect(nX + 4, nY + 4, nWidth, nHeight, RAYLIBColor(0, 0, 0, 60))
		oKernel.guiDrawRect(nX, nY, nWidth, nHeight, nBodyBgColor)

		# Title bar background
		drawTitleBarBackground()

		# Content (items handle their own clipping)
		drawContent(nX + 1, nY + nTitleHeight + 1, nWidth - 2, nHeight - nTitleHeight - 2)

		drawTitleBar()

		# Border and title separator drawn LAST (on top of everything)
		nBorder = activeBorderColor()
		oKernel.guiDrawRectBorder(nX, nY, nWidth, nHeight, nBorder)
		oKernel.guiDrawLine(nX, nY + nTitleHeight, nX + nWidth, nY + nTitleHeight, nBorder)

		# Resize handle (not when maximized)
		# (the bottom-right corner, or the bottom-left corner for right-to-left windows)
		if lResizable and !lMaximized
			nHandleY = nY + nHeight - 12
			if lRightToLeft
				nHandleX = nX + 4
				oKernel.guiDrawLine(nHandleX + 8, nHandleY + 8, nHandleX, nHandleY, GUI_COLOR_TEXT_DIM)
				oKernel.guiDrawLine(nHandleX + 4, nHandleY + 8, nHandleX, nHandleY + 4, GUI_COLOR_TEXT_DIM)
			else
				nHandleX = nX + nWidth - 12
				oKernel.guiDrawLine(nHandleX, nHandleY + 8, nHandleX + 8, nHandleY, GUI_COLOR_TEXT_DIM)
				oKernel.guiDrawLine(nHandleX + 4, nHandleY + 8, nHandleX + 8, nHandleY + 4, GUI_COLOR_TEXT_DIM)
			ok
		ok

	func drawMinimized
		oKernel.guiDrawRect(nX + 2, nY + 2, nWidth, nTitleHeight, RAYLIBColor(0, 0, 0, 40))
		drawTitleBarBackground()
		drawTitleBar()
		oKernel.guiDrawRectBorder(nX, nY, nWidth, nTitleHeight, activeBorderColor())

	func activeBorderColor
		if lIsActive return nBorderActiveColor ok
		return nBorderColor

	func drawTitleBarBackground
		nBarColor = nTitleBgColor
		if lIsActive nBarColor = nTitleBgActiveColor ok
		oKernel.guiDrawRect(nX, nY, nWidth, nTitleHeight, nBarColor)

	func drawTitleBar
		# Title text
		nTitleColor = nTitleTextColor
		if lIsActive nTitleColor = WHITE ok
		# (the buttons are on the left side for right-to-left windows)
		nTitleAreaX = partX(8, nWidth - 80)
		oKernel.guiScissorBegin(nTitleAreaX, nY, nWidth - 80, nTitleHeight)
		oKernel.guiDrawText(cTitle, alignX(nTitleAreaX, nWidth - 80, oKernel.guiMeasureText(cTitle, 14)),
			nY + (nTitleHeight - 14) / 2, 14, nTitleColor)
		oKernel.guiScissorEnd()

		# Title bar buttons (from the window end: Close, Maximize, Minimize)
		nMouseX = GetMouseX()
		nMouseY = GetMouseY()
		nBtnY = nY + 4
		nBtnSize = 20

		# Base color: always silver/white for visibility on any title bar
		nBaseColor = RAYLIBColor(170, 175, 185, 255)
		if lIsActive nBaseColor = WHITE ok

		# Close button
		if lClosable
			nCloseX = closeButtonX()
			nColor = nBaseColor
			if oKernel.pointInRect(nMouseX, nMouseY, nCloseX, nBtnY, nBtnSize, nBtnSize)
				nColor = GUI_COLOR_DANGER
			ok
			oKernel.guiDrawText("X", nCloseX + 5, nBtnY + 3, 14, nColor)
		ok

		# Maximize/Restore button
		nMaxX = maximizeButtonX()
		nColor = nBaseColor
		if oKernel.pointInRect(nMouseX, nMouseY, nMaxX, nBtnY, nBtnSize, nBtnSize)
			nColor = GUI_COLOR_PRIMARY_LIGHT
		ok
		if lMaximized and !lMinimized
			oKernel.guiDrawRectBorder(nMaxX + 5, nBtnY + 2, 9, 9, nColor)
			oKernel.guiDrawRectBorder(nMaxX + 7, nBtnY + 5, 9, 9, nColor)
		else
			oKernel.guiDrawRectBorder(nMaxX + 5, nBtnY + 3, 11, 11, nColor)
		ok

		# Minimize button (with an up arrow to restore when minimized)
		nMinX = minimizeButtonX()
		nColor = nBaseColor
		if oKernel.pointInRect(nMouseX, nMouseY, nMinX, nBtnY, nBtnSize, nBtnSize)
			nColor = GUI_COLOR_PRIMARY_LIGHT
		ok
		oKernel.guiDrawLine(nMinX + 4, nBtnY + 12, nMinX + 16, nBtnY + 12, nColor)
		if lMinimized
			oKernel.guiDrawLine(nMinX + 10, nBtnY + 5, nMinX + 10, nBtnY + 12, nColor)
		ok

	func itemSize aItem
		# Return [nWidth, nHeight] of a content item
		switch aItem[GUI_ITEM_TYPE]
		on GUI_CONTENT_BUTTON
			return [aItem[GUI_ITEM_WIDTH], aItem[GUI_ITEM_HEIGHT]]
		on GUI_CONTENT_TEXTBOX
			return [aItem[GUI_ITEM_WIDTH], aItem[GUI_ITEM_HEIGHT]]
		on GUI_CONTENT_CHECKBOX
			return [16 + 6 + oKernel.guiMeasureText(aItem[GUI_ITEM_TEXT], 14), 16]
		on GUI_CONTENT_LABEL
			return [oKernel.guiMeasureText(aItem[GUI_ITEM_TEXT], aItem[GUI_ITEM_EXTRA]),
				aItem[GUI_ITEM_EXTRA]]
		off
		return [0, 20]

	func drawContent nBaseX, nBaseY, nMaxW, nMaxH
		nMouseX = GetMouseX()
		nMouseY = GetMouseY()

		nCursorBlink += 1
		if nCursorBlink > 60 nCursorBlink = 0 ok

		# Edges of the visible content area (absolute)
		nBottomEdge = nBaseY + nMaxH
		nRightEdge = nBaseX + nMaxW

		nItemsLen = len(aContentItems)
		for nItem = 1 to nItemsLen
			aItem = aContentItems[nItem]
			cType = aItem[GUI_ITEM_TYPE]
			aSize = itemSize(aItem)
			nItemW = aSize[1]
			nItemH = aSize[2]
			nItemX = itemX(aItem, nBaseX, nMaxW, nItemW)
			nItemY = nBaseY + aItem[GUI_ITEM_Y]

			# Skip items completely outside the visible area
			if nItemY >= nBottomEdge or nItemX >= nRightEdge or nItemY + nItemH < nBaseY or
			   nItemX + nItemW <= nBaseX
				loop
			ok

			# Clipped region (intersection of the item and the content area)
			nClipX = max(nItemX, nBaseX)
			nClipY = max(nItemY, nBaseY)
			nClipW = min(nItemX + nItemW, nRightEdge) - nClipX
			nClipH = min(nItemY + nItemH, nBottomEdge) - nClipY
			if nClipW < 4 or nClipH < 4 loop ok

			# Available draw width (clamped to the window: buttons and text boxes get narrower,
			# from their end side)
			if lRightToLeft
				nAvailW = nItemX + nItemW - nBaseX - 2
			else
				nAvailW = nRightEdge - nItemX - 2
			ok
			if nAvailW < 10 loop ok
			nDrawW = min(nItemW, nAvailW)
			if lRightToLeft nItemX += nItemW - nDrawW ok

			cItemText = aItem[GUI_ITEM_TEXT]
			lItemFocused = (nFocusedItem = nItem)

			# MASTER SCISSOR: clip everything to the window content bounds
			oKernel.guiScissorBegin(nClipX, nClipY, nClipW, nClipH)

			switch cType
			on GUI_CONTENT_LABEL
				oKernel.guiDrawText(cItemText, nItemX, nItemY, aItem[GUI_ITEM_EXTRA], aItem[GUI_ITEM_COLOR])

			on GUI_CONTENT_BUTTON
				nBtnHeight = aItem[GUI_ITEM_HEIGHT]
				nColor = GUI_COLOR_BUTTON
				if lItemFocused or oKernel.pointInRect(nMouseX, nMouseY, nItemX, nItemY, nDrawW, nBtnHeight)
					nColor = GUI_COLOR_BUTTON_HOVER
				ok
				nBorder = GUI_COLOR_BORDER
				if lItemFocused nBorder = GUI_COLOR_BORDER_FOCUS ok
				oKernel.guiDrawRectRounded(nItemX, nItemY, nDrawW, nBtnHeight, 4.0 / nBtnHeight, nColor)
				oKernel.guiDrawRectRoundedBorder(nItemX, nItemY, nDrawW, nBtnHeight, 4.0 / nBtnHeight, 1, nBorder)
				nTextWidth = oKernel.guiMeasureText(cItemText, 14)
				oKernel.guiDrawText(cItemText, nItemX + (nDrawW - nTextWidth) / 2,
					nItemY + (nBtnHeight - 14) / 2, 14, GUI_COLOR_TEXT)

			on GUI_CONTENT_CHECKBOX
				nBox = 16
				nBorder = GUI_COLOR_BORDER
				if lItemFocused nBorder = GUI_COLOR_BORDER_FOCUS ok
				# The square is on the right side for right-to-left windows (the label on its left)
				nBoxX = nItemX
				nLabelX = nItemX + nBox + 6
				if lRightToLeft
					nBoxX = nItemX + nItemW - nBox
					nLabelX = nItemX
				ok
				oKernel.guiDrawRect(nBoxX, nItemY, nBox, nBox, GUI_COLOR_INPUT_BG)
				oKernel.guiDrawRectBorder(nBoxX, nItemY, nBox, nBox, nBorder)
				if aItem[GUI_ITEM_EXTRA]
					oKernel.guiDrawRect(nBoxX + 3, nItemY + 3, nBox - 6, nBox - 6, GUI_COLOR_PRIMARY)
				ok
				oKernel.guiDrawText(cItemText, nLabelX, nItemY + 1, 14, GUI_COLOR_TEXT)

			on GUI_CONTENT_TEXTBOX
				nBoxHeight = aItem[GUI_ITEM_HEIGHT]
				nBgColor = GUI_COLOR_INPUT_BG
				nBorder = GUI_COLOR_BORDER
				if lItemFocused
					nBorder = GUI_COLOR_BORDER_FOCUS
					nBgColor = RAYLIBColor(35, 40, 55, 255)
				ok
				oKernel.guiDrawRectRounded(nItemX, nItemY, nDrawW, nBoxHeight, 3.0 / nBoxHeight, nBgColor)
				oKernel.guiDrawRectRoundedBorder(nItemX, nItemY, nDrawW, nBoxHeight, 3.0 / nBoxHeight, 1, nBorder)
				nTextX = boxTextX(cItemText, nItemX, nDrawW)
				oKernel.guiDrawText(cItemText, nTextX, nItemY + (nBoxHeight - 14) / 2, 14, GUI_COLOR_TEXT)

				# Cursor (when focused)
				if lItemFocused and nCursorBlink < 35
					nCursorX = nTextX + oKernel.guiCursorX(cItemText, nCursorPos, 14)
					if nCursorX < nItemX + nDrawW - 4
						oKernel.guiDrawLine(nCursorX, nItemY + 4, nCursorX, nItemY + nBoxHeight - 4, GUI_COLOR_PRIMARY_LIGHT)
					ok
				ok
			off

			oKernel.guiScissorEnd()
		next

	# ---- Events ----

	func handleContentClick nMouseX, nMouseY
		nContentX = nX + 1
		nContentY = nY + nTitleHeight + 1
		nContentH = nHeight - nTitleHeight - 2

		nFocusedItem = 0
		nItemsLen = len(aContentItems)
		for nItem = 1 to nItemsLen
			aItem = aContentItems[nItem]
			if aItem[GUI_ITEM_Y] > nContentH loop ok
			cType = aItem[GUI_ITEM_TYPE]
			if cType = GUI_CONTENT_LABEL loop ok

			aSize = itemSize(aItem)
			nItemX = itemX(aItem, nContentX, nWidth - 2, aSize[1])
			nItemY = nContentY + aItem[GUI_ITEM_Y]
			if !oKernel.pointInRect(nMouseX, nMouseY, nItemX, nItemY, aSize[1], aSize[2])
				loop
			ok

			nFocusedItem = nItem
			switch cType
			on GUI_CONTENT_BUTTON
				callItemHandler(nItem)
			on GUI_CONTENT_CHECKBOX
				toggleItem(nItem)
			on GUI_CONTENT_TEXTBOX
				# Set the cursor position based on the click X
				nCursorPos = guiTextIndexAt(oKernel, aItem[GUI_ITEM_TEXT],
					nMouseX - boxTextX(aItem[GUI_ITEM_TEXT], nItemX, aSize[1]), 14)
			off
			return true
		next
		return false

	func handleKeyboard nKey
		if !lIsActive return false ok

		# TAB - cycle the focus between interactive items
		if nKey = KEY_TAB
			focusNextItem()
			return true
		ok

		if nFocusedItem < 1 or nFocusedItem > len(aContentItems) return false ok

		switch aContentItems[nFocusedItem][GUI_ITEM_TYPE]
		on GUI_CONTENT_TEXTBOX
			return handleTextBoxKey(nKey)
		on GUI_CONTENT_BUTTON
			if guiIsActivateKey(nKey)
				callItemHandler(nFocusedItem)
				return true
			ok
		on GUI_CONTENT_CHECKBOX
			if guiIsActivateKey(nKey)
				toggleItem(nFocusedItem)
				return true
			ok
		off
		return false

	func handleCharInput nCharCode
		# nCharCode is a Unicode codepoint (from GetCharPressed())
		if !lIsActive or nCharCode < 32 return false ok
		if nFocusedItem < 1 or nFocusedItem > len(aContentItems) return false ok
		if aContentItems[nFocusedItem][GUI_ITEM_TYPE] != GUI_CONTENT_TEXTBOX return false ok

		# Insert the character at the cursor position
		aResult = guiInsertChar(itemText(nFocusedItem), nCursorPos, nCharCode)
		setItemText(nFocusedItem, aResult[1])
		nCursorPos = aResult[2]
		return true

	func handleTextBoxKey nKey
		cItemText = itemText(nFocusedItem)
		nKey = oKernel.textKey(cItemText, nKey)
		nTextLen = len(cItemText)

		if nKey = KEY_LEFT
			nCursorPos = guiPrevCharPos(cItemText, nCursorPos)
			return true
		ok
		if nKey = KEY_RIGHT
			nCursorPos = guiNextCharPos(cItemText, nCursorPos)
			return true
		ok
		if nKey = KEY_HOME
			nCursorPos = 0
			return true
		ok
		if nKey = KEY_END
			nCursorPos = nTextLen
			return true
		ok
		# BACKSPACE - delete before the cursor
		if nKey = KEY_BACKSPACE
			if nCursorPos > 0
				aResult = guiDeleteBefore(cItemText, nCursorPos)
				setItemText(nFocusedItem, aResult[1])
				nCursorPos = aResult[2]
			ok
			return true
		ok
		# DELETE - delete after the cursor
		if nKey = KEY_DELETE
			if nCursorPos < nTextLen
				setItemText(nFocusedItem, guiDeleteAfter(cItemText, nCursorPos))
			ok
			return true
		ok
		return false

	func focusNextItem
		# Find the next focusable item (button, checkbox, textbox)
		nItemsLen = len(aContentItems)
		nNext = nFocusedItem + 1
		for nTry = 1 to nItemsLen
			if nNext > nItemsLen nNext = 1 ok
			cType = aContentItems[nNext][GUI_ITEM_TYPE]
			if cType != GUI_CONTENT_LABEL
				nFocusedItem = nNext
				if cType = GUI_CONTENT_TEXTBOX
					nCursorPos = len(itemText(nNext))
				ok
				return
			ok
			nNext += 1
		next

	# ---- Title bar buttons, drag and resize ----

	func itemX aItem, nBaseX, nAreaWidth, nItemWidth
		# X of a content item (its position is from the right side for right-to-left windows)
		if lRightToLeft return nBaseX + nAreaWidth - aItem[GUI_ITEM_X] - nItemWidth ok
		return nBaseX + aItem[GUI_ITEM_X]

	func boxTextX cText, nBoxX, nBoxWidth
		# X of a text box text (right-aligned for right-to-left windows)
		if !lRightToLeft return nBoxX + 6 ok
		return alignX(nBoxX + 6, nBoxWidth - 12, oKernel.guiMeasureText(cText, 14))

	func closeButtonX
		return partX(nWidth - 24, 20)

	func maximizeButtonX
		return partX(nWidth - 46, 20)

	func minimizeButtonX
		return partX(nWidth - 68, 20)

	func isOnTitleBar nMouseX, nMouseY
		return oKernel.pointInRect(nMouseX, nMouseY, partX(0, nWidth - 72), nY, nWidth - 72, nTitleHeight)

	func isOnCloseButton nMouseX, nMouseY
		if !lClosable return false ok
		return oKernel.pointInRect(nMouseX, nMouseY, closeButtonX(), nY + 4, 20, 20)

	func isOnMaximizeButton nMouseX, nMouseY
		return oKernel.pointInRect(nMouseX, nMouseY, maximizeButtonX(), nY + 4, 20, 20)

	func isOnMinimizeButton nMouseX, nMouseY
		return oKernel.pointInRect(nMouseX, nMouseY, minimizeButtonX(), nY + 4, 20, 20)

	func isOnResizeHandle nMouseX, nMouseY
		# The side edge is the right edge (the left edge for right-to-left windows)
		if !lResizable or lMaximized or lMinimized return GUI_RESIZE_NONE ok
		if oKernel.pointInRect(nMouseX, nMouseY, partX(nWidth - 15, 15), nY + nHeight - 15, 15, 15)
			return GUI_RESIZE_CORNER
		ok
		if oKernel.pointInRect(nMouseX, nMouseY, partX(nWidth - 5, 5), nY + nTitleHeight, 5, nHeight - nTitleHeight - 5)
			return GUI_RESIZE_RIGHT
		ok
		if oKernel.pointInRect(nMouseX, nMouseY, partX(0, nWidth - 5), nY + nHeight - 5, nWidth - 5, 5)
			return GUI_RESIZE_BOTTOM
		ok
		return GUI_RESIZE_NONE

	func toggleMaximize
		if lMaximized
			# Restore
			nX = nSavedX
			nY = nSavedY
			nWidth = nSavedWidth
			nHeight = nSavedHeight
			lMaximized = false
		else
			nSavedX = nX
			nSavedY = nY
			nSavedWidth = nWidth
			nSavedHeight = nHeight
			# Maximize within the bounds
			nX = nMaxBoundsX
			nY = nMaxBoundsY
			nWidth = GUI_SCREEN_W - nMaxBoundsX
			nHeight = GUI_SCREEN_H - nMaxBoundsY - nMaxBoundsB
			lMaximized = true
		ok

	func toggleMinimize
		if lMinimized
			lMinimized = false
			nHeight = nSavedMinHeight
		else
			nSavedMinHeight = nHeight
			lMinimized = true
			nHeight = nTitleHeight
		ok

	func startDrag nMouseX, nMouseY
		if lMaximized return ok
		lDragging = true
		nDragOffsetX = nMouseX - nX
		nDragOffsetY = nMouseY - nY

	func updateDrag nMouseX, nMouseY
		if !lDragging return ok
		nX = max(0, min(nMouseX - nDragOffsetX, GUI_SCREEN_W - nWidth))
		nY = max(0, min(nMouseY - nDragOffsetY, GUI_SCREEN_H - nHeight))

	func stopDrag
		lDragging = false

	func startResize nEdge, nMouseX, nMouseY
		if lMaximized or lMinimized return ok
		lResizing = true
		nResizeEdge = nEdge
		nDragOffsetX = nMouseX
		nDragOffsetY = nMouseY

	func updateResize nMouseX, nMouseY
		if !lResizing return ok
		if nResizeEdge = GUI_RESIZE_RIGHT or nResizeEdge = GUI_RESIZE_CORNER
			if lRightToLeft
				# The left edge moves (the right edge stays)
				nNewWidth = nWidth - (nMouseX - nDragOffsetX)
				if nNewWidth >= nMinWidth
					nX += nWidth - nNewWidth
					nWidth = nNewWidth
					nDragOffsetX = nMouseX
				ok
			else
				nNewWidth = nWidth + nMouseX - nDragOffsetX
				if nNewWidth >= nMinWidth
					nWidth = nNewWidth
					nDragOffsetX = nMouseX
				ok
			ok
		ok
		if nResizeEdge = GUI_RESIZE_BOTTOM or nResizeEdge = GUI_RESIZE_CORNER
			nNewHeight = nHeight + nMouseY - nDragOffsetY
			if nNewHeight >= nMinHeight
				nHeight = nNewHeight
				nDragOffsetY = nMouseY
			ok
		ok

	func stopResize
		lResizing = false
		nResizeEdge = GUI_RESIZE_NONE

	func containsPoint nMouseX, nMouseY
		nVisibleHeight = nHeight
		if lMinimized nVisibleHeight = nTitleHeight ok
		return oKernel.pointInRect(nMouseX, nMouseY, nX, nY, nWidth, nVisibleHeight)

	func close
		lVisible = false
		if cOnClose != NULL call cOnClose() ok
