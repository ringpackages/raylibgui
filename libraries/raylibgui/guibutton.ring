class GUIButton from GUIWidget

	cOnClick = NULL
	nBtnColor = NULL
	nBtnHoverColor = NULL
	nBtnPressColor = NULL
	nCornerRadius = 6

	func init oGUIKernel, nPosX, nPosY, nSizeW, nSizeH
		super.init(oGUIKernel, nPosX, nPosY, nSizeW, nSizeH)
		nBtnColor = GUI_COLOR_BUTTON
		nBtnHoverColor = GUI_COLOR_BUTTON_HOVER
		nBtnPressColor = GUI_COLOR_BUTTON_PRESS
		return self

	func draw
		if !lVisible return ok
		lPressing = lHovered and IsMouseButtonDown(MOUSE_LEFT_BUTTON)

		nColor = nBtnColor
		if !lEnabled
			nColor = RAYLIBColor(50, 53, 60, 255)
		but lPressing
			nColor = nBtnPressColor
		but lHovered or lFocused
			nColor = nBtnHoverColor
		ok

		# Pressed buttons move one pixel
		nOffset = 0
		if lPressing nOffset = 1 ok
		nBtnX = nX + nOffset
		nBtnY = nY + nOffset
		nRound = roundness(nCornerRadius, nHeight)

		oKernel.guiDrawRectRounded(nBtnX, nBtnY, nWidth, nHeight, nRound, nColor)
		if lFocused
			oKernel.guiDrawRectRoundedBorder(nBtnX, nBtnY, nWidth, nHeight, nRound, 2, GUI_COLOR_BORDER_FOCUS)
		but lHovered
			oKernel.guiDrawRectRoundedBorder(nBtnX, nBtnY, nWidth, nHeight, nRound, 1, GUI_COLOR_PRIMARY_LIGHT)
		ok

		nTextWidth = oKernel.guiMeasureText(cText, nFontSize)
		oKernel.guiDrawText(cText, nBtnX + (nWidth - nTextWidth) / 2,
			nBtnY + (nHeight - nFontSize) / 2, nFontSize, nTextColor)

	func handleEvent oEvent
		if !lEnabled return ok
		if oEvent.nType = GUI_EVT_KEY and guiIsActivateKey(oEvent.nKey)
			click()
		ok
		if oEvent.nType = GUI_EVT_MOUSE
			if oKernel.pointInRect(oEvent.nMouseX, oEvent.nMouseY, nX, nY, nWidth, nHeight)
				click()
			ok
		ok

	func click
		if cOnClick != NULL
			call cOnClick()
		ok

	func setOnClick cHandler
		cOnClick = cHandler
