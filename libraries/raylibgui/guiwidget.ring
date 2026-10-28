# Base widget class: position, size, draw() and handleEvent()

class GUIWidget

	nX = 0
	nY = 0
	nWidth = 100
	nHeight = 30
	cText = ""
	lVisible = true
	lEnabled = true
	lFocused = false
	lFocusable = true
	lHovered = false
	oKernel = NULL
	nFontSize = 16
	nTextColor = NULL
	lRightToLeft = false		# Right-to-left layout (see setRightToLeft())

	func init oGUIKernel, nPosX, nPosY, nSizeW, nSizeH
		oKernel = ref(oGUIKernel)
		nX = nPosX
		nY = nPosY
		nWidth = nSizeW
		nHeight = nSizeH
		nTextColor = GUI_COLOR_TEXT
		return self

	func draw
		# Override

	func handleEvent oEvent
		# Override

	func setText cValue
		cText = cValue

	func text
		return cText

	func show
		lVisible = true

	func hide
		lVisible = false

	func enable
		lEnabled = true

	func disable
		lEnabled = false

	func setRightToLeft lValue
		# Mirror the widget parts (text alignment, check box square, arrows, etc.)
		lRightToLeft = lValue

	func alignX nAreaX, nAreaWidth, nTextWidth
		# X of a text at the start of an area (the right side for right-to-left widgets)
		if lRightToLeft return nAreaX + nAreaWidth - nTextWidth ok
		return nAreaX

	func partX nRelX, nPartWidth
		# X of a part at nRelX from the widget start (mirrored for right-to-left widgets)
		if lRightToLeft return nX + nWidth - nRelX - nPartWidth ok
		return nX + nRelX

	func visualKey nKey
		# Left and Right arrows are swapped in right-to-left widgets
		if lRightToLeft
			if nKey = KEY_LEFT return KEY_RIGHT ok
			if nKey = KEY_RIGHT return KEY_LEFT ok
		ok
		return nKey

	func isHovered
		return oKernel.pointInRect(GetMouseX(), GetMouseY(), nX, nY, nWidth, nHeight)

	func roundness nRadius, nForHeight
		# Convert a corner radius (pixels) to the RayLib roundness ratio
		if nForHeight <= 0 return 0 ok
		return nRadius * 1.0 / nForHeight

	func drawInputFrame nRadius
		# Input-like background and border (focused/hovered states)
		nRound = roundness(nRadius, nHeight)
		oKernel.guiDrawRectRounded(nX, nY, nWidth, nHeight, nRound, GUI_COLOR_INPUT_BG)
		nBorder = GUI_COLOR_INPUT_BORDER
		nThick = 1
		if lFocused
			nBorder = GUI_COLOR_BORDER_FOCUS
			nThick = 2
		but lHovered
			nBorder = GUI_COLOR_PRIMARY_LIGHT
		ok
		oKernel.guiDrawRectRoundedBorder(nX, nY, nWidth, nHeight, nRound, nThick, nBorder)
