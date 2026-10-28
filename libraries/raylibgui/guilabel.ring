# Non-focusable text

class GUILabel from GUIWidget

	lFocusable = false

	func draw
		if !lVisible return ok
		oKernel.guiDrawText(cText, alignX(nX, nWidth, oKernel.guiMeasureText(cText, nFontSize)),
			nY, nFontSize, nTextColor)
