class GUICheckBox from GUIWidget

	lChecked = false
	nBoxSize = 18

	func draw
		if !lVisible return ok
		nBoxX = partX(0, nBoxSize)
		nBoxY = nY + (nHeight - nBoxSize) / 2

		nBgColor = GUI_COLOR_INPUT_BG
		if lHovered and !lFocused
			nBgColor = GUI_COLOR_PANEL_LIGHT
		ok
		oKernel.guiDrawRect(nBoxX, nBoxY, nBoxSize, nBoxSize, nBgColor)

		nBorder = GUI_COLOR_INPUT_BORDER
		if lFocused
			nBorder = GUI_COLOR_BORDER_FOCUS
		but lHovered
			nBorder = GUI_COLOR_PRIMARY_LIGHT
		ok
		oKernel.guiDrawRectBorder(nBoxX, nBoxY, nBoxSize, nBoxSize, nBorder)

		if lChecked
			oKernel.guiDrawRect(nBoxX + 3, nBoxY + 3, nBoxSize - 6, nBoxSize - 6, GUI_COLOR_PRIMARY)
		ok

		nLabelColor = GUI_COLOR_TEXT
		if lHovered
			nLabelColor = GUI_COLOR_PRIMARY_LIGHT
		ok
		# The label is after the square (on its left side for right-to-left check boxes)
		nLabelX = nX + nBoxSize + 8
		if lRightToLeft
			nLabelX = nBoxX - 8 - oKernel.guiMeasureText(cText, nFontSize)
		ok
		oKernel.guiDrawText(cText, nLabelX, nY + (nHeight - nFontSize) / 2, nFontSize, nLabelColor)

	func handleEvent oEvent
		if oEvent.nType = GUI_EVT_KEY and guiIsActivateKey(oEvent.nKey)
			toggle()
		ok
		if oEvent.nType = GUI_EVT_MOUSE
			toggle()
		ok

	func toggle
		lChecked = !lChecked

	func setChecked lValue
		lChecked = lValue

	func isChecked
		return lChecked
