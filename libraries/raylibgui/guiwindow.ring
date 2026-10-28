# Frame with title bar and border

class GUIWindow from GUIFrame

	cTitle = ""
	nTitleColor = NULL
	nTitleBgColor = NULL
	nBorderColor = NULL
	lFocusable = false

	func init oGUIKernel, nPosX, nPosY, nSizeW, nSizeH, cWindowTitle
		super.init(oGUIKernel, nPosX, nPosY, nSizeW, nSizeH)
		cTitle = cWindowTitle
		nTitleColor = GUI_COLOR_TEXT
		nTitleBgColor = GUI_COLOR_PRIMARY_DARK
		nBorderColor = GUI_COLOR_BORDER
		return self

	func draw
		if !lVisible return ok
		nRound = roundness(6, nHeight)
		oKernel.guiDrawRectRounded(nX, nY, nWidth, nHeight, nRound, nBgColor)
		oKernel.guiDrawRect(nX, nY, nWidth, 32, nTitleBgColor)
		oKernel.guiDrawText(cTitle, alignX(nX + 10, nWidth - 20, oKernel.guiMeasureText(cTitle, 18)),
			nY + 7, 18, nTitleColor)
		oKernel.guiDrawRectRoundedBorder(nX, nY, nWidth, nHeight, nRound, 1, nBorderColor)
