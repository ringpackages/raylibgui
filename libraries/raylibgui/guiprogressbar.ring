class GUIProgressBar from GUIWidget

	lFocusable = false
	nMinValue = 0
	nMaxValue = 100
	nValue = 0
	nBarColor = NULL
	nCornerRadius = 4

	func init oGUIKernel, nPosX, nPosY, nSizeW, nSizeH
		super.init(oGUIKernel, nPosX, nPosY, nSizeW, nSizeH)
		nBarColor = GUI_COLOR_ACCENT
		return self

	func setValue nNewValue
		nValue = guiClamp(nNewValue, nMinValue, nMaxValue)

	func value
		return nValue

	func draw
		if !lVisible return ok
		nRound = roundness(nCornerRadius, nHeight)
		oKernel.guiDrawRectRounded(nX, nY, nWidth, nHeight, nRound, GUI_COLOR_INPUT_BG)

		nFillWidth = floor((nWidth - 4) * guiRatio(nValue, nMinValue, nMaxValue))
		if nFillWidth > 0
			oKernel.guiDrawRectRounded(partX(2, nFillWidth), nY + 2, nFillWidth, nHeight - 4, nRound, nBarColor)
		ok

		oKernel.guiDrawRectRoundedBorder(nX, nY, nWidth, nHeight, nRound, 1, GUI_COLOR_BORDER)
