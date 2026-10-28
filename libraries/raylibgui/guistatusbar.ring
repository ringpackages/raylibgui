# Bottom status text bar

class GUIStatusBar from GUIWidget

	lFocusable = false
	nBarColor = NULL

	func init oGUIKernel, nPosX, nPosY, nSizeW, nSizeH
		super.init(oGUIKernel, nPosX, nPosY, nSizeW, nSizeH)
		nBarColor = GUI_COLOR_PANEL_LIGHT
		return self

	func draw
		if !lVisible return ok
		oKernel.guiDrawRect(nX, nY, nWidth, nHeight, nBarColor)
		oKernel.guiDrawLine(nX, nY, nX + nWidth, nY, GUI_COLOR_BORDER)
		oKernel.guiDrawText(cText, alignX(nX + 12, nWidth - 24, oKernel.guiMeasureText(cText, 14)),
			nY + (nHeight - 14) / 2, 14, GUI_COLOR_TEXT_DIM)
