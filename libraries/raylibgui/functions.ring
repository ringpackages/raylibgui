func guiInitColors
	GUI_COLOR_BG            = RAYLIBColor(30, 33, 40, 255)
	GUI_COLOR_PANEL         = RAYLIBColor(42, 46, 56, 255)
	GUI_COLOR_PANEL_LIGHT   = RAYLIBColor(52, 57, 70, 255)
	GUI_COLOR_BORDER        = RAYLIBColor(60, 65, 80, 255)
	GUI_COLOR_BORDER_FOCUS  = RAYLIBColor(100, 149, 237, 255)
	GUI_COLOR_TEXT          = RAYLIBColor(220, 223, 228, 255)
	GUI_COLOR_TEXT_DIM      = RAYLIBColor(140, 145, 155, 255)
	GUI_COLOR_PRIMARY       = RAYLIBColor(66, 133, 244, 255)
	GUI_COLOR_PRIMARY_LIGHT = RAYLIBColor(100, 165, 255, 255)
	GUI_COLOR_PRIMARY_DARK  = RAYLIBColor(45, 100, 200, 255)
	GUI_COLOR_ACCENT        = RAYLIBColor(52, 199, 89, 255)
	GUI_COLOR_DANGER        = RAYLIBColor(220, 70, 70, 255)
	GUI_COLOR_INPUT_BG      = RAYLIBColor(35, 38, 47, 255)
	GUI_COLOR_INPUT_BORDER  = RAYLIBColor(70, 75, 90, 255)
	GUI_COLOR_BUTTON        = RAYLIBColor(55, 60, 75, 255)
	GUI_COLOR_BUTTON_HOVER  = RAYLIBColor(70, 78, 98, 255)
	GUI_COLOR_BUTTON_PRESS  = RAYLIBColor(45, 50, 62, 255)
	GUI_COLOR_SELECT        = RAYLIBColor(66, 133, 244, 200)
	GUI_COLOR_SELECT_TEXT   = RAYLIBColor(255, 255, 255, 255)

func guiIsShiftDown
	return IsKeyDown(KEY_LEFT_SHIFT) or IsKeyDown(KEY_RIGHT_SHIFT)

func guiIsActivateKey nKey
	return nKey = KEY_ENTER or nKey = KEY_KP_ENTER or nKey = KEY_SPACE

func guiClamp nValue, nMin, nMax
	if nValue < nMin return nMin ok
	if nValue > nMax return nMax ok
	return nValue

func guiRatio nValue, nMin, nMax
	# Position of the value inside the range (0.0 to 1.0)
	nRange = nMax - nMin
	if nRange <= 0 return 0 ok
	return (nValue - nMin) * 1.0 / nRange

func guiTextIndexAt oKernel, cStr, nRelX, nFontSize
	# Return the cursor position (in bytes, at a character start) nearest before the X position
	if nRelX < 0 nRelX = 0 ok
	if oKernel.isRTLText(cStr)
		# Right-to-left text: the nearest cursor position
		nBest = 0
		nBestDistance = -1
		for aCursor in oKernel.guiCursorPositions(cStr, nFontSize)
			nDistance = fabs(aCursor[2] - nRelX)
			if nBestDistance < 0 or nDistance < nBestDistance
				nBest = aCursor[1]
				nBestDistance = nDistance
			ok
		next
		return nBest
	ok
	nBest = 0
	nStrLen = len(cStr)
	for nPos = 0 to nStrLen
		if nPos < nStrLen and guiIsUTF8Continuation(cStr, nPos + 1) loop ok
		if oKernel.guiMeasureText(left(cStr, nPos), nFontSize) <= nRelX
			nBest = nPos
		ok
	next
	return nBest

# ---- UTF-8 text editing ----
# Text is stored as UTF-8 and cursor positions count bytes (0 to len(cStr)),
# these functions keep the cursor at character boundaries

func guiUTF8Char nCodepoint
	# The UTF-8 bytes of a Unicode codepoint
	if nCodepoint < 128
		return char(nCodepoint)
	ok
	if nCodepoint < 2048
		return char(192 + floor(nCodepoint / 64)) + char(128 + nCodepoint % 64)
	ok
	if nCodepoint < 65536
		return char(224 + floor(nCodepoint / 4096)) + char(128 + floor(nCodepoint / 64) % 64) +
			char(128 + nCodepoint % 64)
	ok
	return char(240 + floor(nCodepoint / 262144)) + char(128 + floor(nCodepoint / 4096) % 64) +
		char(128 + floor(nCodepoint / 64) % 64) + char(128 + nCodepoint % 64)

func guiIsUTF8Continuation cStr, nByte
	# Is the byte (1-based) inside a character (not its first byte)?
	nCode = ascii(cStr[nByte])
	return nCode >= 128 and nCode < 192

func guiPrevCharPos cStr, nPos
	# Cursor position of the character before nPos
	if nPos <= 0 return 0 ok
	nPos--
	while nPos > 0 and guiIsUTF8Continuation(cStr, nPos + 1)
		nPos--
	end
	return nPos

func guiNextCharPos cStr, nPos
	# Cursor position after the character at nPos
	nStrLen = len(cStr)
	if nPos >= nStrLen return nStrLen ok
	nPos++
	while nPos < nStrLen and guiIsUTF8Continuation(cStr, nPos + 1)
		nPos++
	end
	return nPos

func guiCharCount cStr
	# Number of characters (not bytes)
	nCount = 0
	nStrLen = len(cStr)
	for nByte = 1 to nStrLen
		if !guiIsUTF8Continuation(cStr, nByte) nCount++ ok
	next
	return nCount

func guiInsertChar cStr, nPos, nCodepoint
	# Return [cNewStr, nNewPos] after inserting the character at the cursor
	cChar = guiUTF8Char(nCodepoint)
	return [left(cStr, nPos) + cChar + substr(cStr, nPos + 1), nPos + len(cChar)]

func guiDeleteBefore cStr, nPos
	# Backspace: return [cNewStr, nNewPos]
	nPrev = guiPrevCharPos(cStr, nPos)
	return [left(cStr, nPrev) + substr(cStr, nPos + 1), nPrev]

func guiDeleteAfter cStr, nPos
	# Delete: return the new string (the cursor doesn't move)
	return left(cStr, nPos) + substr(cStr, guiNextCharPos(cStr, nPos) + 1)
