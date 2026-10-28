# Container with background

class GUIFrame from GUIWidget

	nBgColor = NULL
	nCornerRadius = 0
	lFocusable = false

	func init oGUIKernel, nPosX, nPosY, nSizeW, nSizeH
		super.init(oGUIKernel, nPosX, nPosY, nSizeW, nSizeH)
		nBgColor = GUI_COLOR_PANEL
		return self

	func draw
		if !lVisible return ok
		if nCornerRadius > 0
			oKernel.guiDrawRectRounded(nX, nY, nWidth, nHeight,
				roundness(nCornerRadius, nHeight), nBgColor)
		else
			oKernel.guiDrawRect(nX, nY, nWidth, nHeight, nBgColor)
		ok
