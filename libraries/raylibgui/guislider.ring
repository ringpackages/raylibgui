# Horizontal drag slider

class GUISlider from GUIWidget

	nMinValue = 0
	nMaxValue = 100
	nValue = 50
	lDragging = false
	nThumbWidth = 14

	func setValue nNewValue
		nValue = guiClamp(nNewValue, nMinValue, nMaxValue)

	func value
		return nValue

	func draw
		if !lVisible return ok
		nTrackY = nY + nHeight / 2 - 3
		oKernel.guiDrawRectRounded(nX, nTrackY, nWidth, 6, 0.5, GUI_COLOR_INPUT_BG)

		nFillWidth = floor(nWidth * guiRatio(nValue, nMinValue, nMaxValue))
		if nFillWidth > 0
			oKernel.guiDrawRectRounded(partX(0, nFillWidth), nTrackY, nFillWidth, 6, 0.5, GUI_COLOR_PRIMARY)
		ok

		nThumbX = guiClamp(partX(nFillWidth - nThumbWidth / 2, nThumbWidth), nX, nX + nWidth - nThumbWidth)
		nThumbColor = GUI_COLOR_BUTTON
		if lDragging
			nThumbColor = GUI_COLOR_PRIMARY
		but lHovered
			nThumbColor = GUI_COLOR_PRIMARY_LIGHT
		ok
		oKernel.guiDrawRectRounded(nThumbX, nY + 2, nThumbWidth, nHeight - 4, 0.3, nThumbColor)

		nBorder = GUI_COLOR_BORDER
		if lFocused nBorder = GUI_COLOR_BORDER_FOCUS ok
		oKernel.guiDrawRectRoundedBorder(nThumbX, nY + 2, nThumbWidth, nHeight - 4, 0.3, 1, nBorder)

	func handleEvent oEvent
		if oEvent.nType = GUI_EVT_KEY
			nKey = visualKey(oEvent.nKey)
			if nKey = KEY_LEFT
				setValue(nValue - 1)
			ok
			if nKey = KEY_RIGHT
				setValue(nValue + 1)
			ok
		ok
		if oEvent.nType = GUI_EVT_MOUSE
			lDragging = true
			updateFromMouse(oEvent.nMouseX)
		ok

	func handleDrag nMouseX, nMouseY
		if lDragging
			updateFromMouse(nMouseX)
		ok

	func handleRelease
		lDragging = false

	func updateFromMouse nMouseX
		nRelX = nMouseX - nX
		if lRightToLeft nRelX = nX + nWidth - nMouseX ok
		nRatio = guiClamp(nRelX, 0, nWidth) * 1.0 / nWidth
		setValue(nMinValue + floor(nRatio * (nMaxValue - nMinValue)))

	func handleWheel nDelta
		nWheelStep = floor((nMaxValue - nMinValue) / 20)
		if nWheelStep < 1 nWheelStep = 1 ok
		if nDelta > 0
			setValue(nValue + nWheelStep)
		but nDelta < 0
			setValue(nValue - nWheelStep)
		ok
