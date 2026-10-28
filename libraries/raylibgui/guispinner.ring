# Numeric +/- control

class GUISpinner from GUIWidget

	nMinValue = 0
	nMaxValue = 100
	nValue = 0
	nStep = 1
	nBtnWidth = 28

	func setValue nNewValue
		nValue = guiClamp(nNewValue, nMinValue, nMaxValue)

	func value
		return nValue

	func increase
		setValue(nValue + nStep)

	func decrease
		setValue(nValue - nStep)

	func draw
		if !lVisible return ok
		nMouseX = GetMouseX()
		nMouseY = GetMouseY()
		lPressing = IsMouseButtonDown(MOUSE_LEFT_BUTTON)

		# Minus button (at the start: the right side for right-to-left spinners)
		nMinusX = partX(0, nBtnWidth)
		drawSpinButton("-", nMinusX, oKernel.pointInRect(nMouseX, nMouseY, nMinusX, nY, nBtnWidth, nHeight), lPressing)

		# Value
		nMiddleWidth = nWidth - nBtnWidth * 2
		oKernel.guiDrawRect(nX + nBtnWidth, nY, nMiddleWidth, nHeight, GUI_COLOR_INPUT_BG)
		cValue = "" + nValue
		nTextWidth = oKernel.guiMeasureText(cValue, 14)
		oKernel.guiDrawText(cValue, nX + nBtnWidth + (nMiddleWidth - nTextWidth) / 2,
			nY + (nHeight - 14) / 2, 14, GUI_COLOR_TEXT)

		# Plus button
		nPlusX = partX(nWidth - nBtnWidth, nBtnWidth)
		drawSpinButton("+", nPlusX, oKernel.pointInRect(nMouseX, nMouseY, nPlusX, nY, nBtnWidth, nHeight), lPressing)

		nBorder = GUI_COLOR_BORDER
		if lFocused nBorder = GUI_COLOR_BORDER_FOCUS ok
		oKernel.guiDrawRectBorder(nX, nY, nWidth, nHeight, nBorder)

	func drawSpinButton cSign, nBtnX, lBtnHovered, lPressing
		nColor = GUI_COLOR_BUTTON
		if lBtnHovered and lPressing
			nColor = GUI_COLOR_BUTTON_PRESS
		but lBtnHovered
			nColor = GUI_COLOR_BUTTON_HOVER
		ok
		oKernel.guiDrawRect(nBtnX, nY, nBtnWidth, nHeight, nColor)
		nSignWidth = oKernel.guiMeasureText(cSign, 18)
		oKernel.guiDrawText(cSign, nBtnX + (nBtnWidth - nSignWidth) / 2,
			nY + (nHeight - 18) / 2, 18, GUI_COLOR_TEXT)

	func handleEvent oEvent
		if oEvent.nType = GUI_EVT_KEY
			nKey = visualKey(oEvent.nKey)
			if nKey = KEY_LEFT or nKey = KEY_DOWN
				decrease()
			ok
			if nKey = KEY_RIGHT or nKey = KEY_UP
				increase()
			ok
		ok
		if oEvent.nType = GUI_EVT_MOUSE
			if oKernel.pointInRect(oEvent.nMouseX, oEvent.nMouseY, partX(0, nBtnWidth), nY, nBtnWidth, nHeight)
				decrease()
			ok
			if oKernel.pointInRect(oEvent.nMouseX, oEvent.nMouseY, partX(nWidth - nBtnWidth, nBtnWidth),
			   nY, nBtnWidth, nHeight)
				increase()
			ok
		ok

	func handleWheel nDelta
		if nDelta > 0
			increase()
		but nDelta < 0
			decrease()
		ok
