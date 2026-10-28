class GUITextBox from GUIWidget

	nMaxLength = 100
	nCursorPos = 0
	nCursorBlink = 0.0
	nCornerRadius = 4

	func setText cValue
		cText = cValue
		nCursorPos = len(cValue)

	func draw
		if !lVisible return ok
		drawInputFrame(nCornerRadius)

		nTextX = textX()
		oKernel.guiScissorBegin(nX + 8, nY + 2, nWidth - 16, nHeight - 4)
		oKernel.guiDrawText(cText, nTextX, nY + (nHeight - nFontSize) / 2, nFontSize, GUI_COLOR_TEXT)
		oKernel.guiScissorEnd()

		if lFocused
			# Cursor blink (every 1 second cycle)
			nCursorBlink += GetFrameTime()
			while nCursorBlink >= 1.0
				nCursorBlink -= 1.0
			end
			if nCursorBlink < 0.5
				nCursorX = nTextX + oKernel.guiCursorX(cText, nCursorPos, nFontSize)
				oKernel.guiDrawRect(nCursorX, nY + 6, 2, nHeight - 12, GUI_COLOR_PRIMARY_LIGHT)
			ok
		ok

	func handleEvent oEvent
		if oEvent.nType = GUI_EVT_CHAR
			if oEvent.nCharCode >= 32 and guiCharCount(cText) < nMaxLength
				aResult = guiInsertChar(cText, nCursorPos, oEvent.nCharCode)
				cText = aResult[1]
				nCursorPos = aResult[2]
				nCursorBlink = 0
			ok
		ok
		if oEvent.nType = GUI_EVT_KEY
			nKey = oKernel.textKey(cText, oEvent.nKey)
			if nKey = KEY_BACKSPACE and nCursorPos > 0
				aResult = guiDeleteBefore(cText, nCursorPos)
				cText = aResult[1]
				nCursorPos = aResult[2]
				nCursorBlink = 0
			ok
			if nKey = KEY_DELETE and nCursorPos < len(cText)
				cText = guiDeleteAfter(cText, nCursorPos)
				nCursorBlink = 0
			ok
			if nKey = KEY_LEFT and nCursorPos > 0
				nCursorPos = guiPrevCharPos(cText, nCursorPos)
				nCursorBlink = 0
			ok
			if nKey = KEY_RIGHT and nCursorPos < len(cText)
				nCursorPos = guiNextCharPos(cText, nCursorPos)
				nCursorBlink = 0
			ok
			if nKey = KEY_HOME
				nCursorPos = 0
				nCursorBlink = 0
			ok
			if nKey = KEY_END
				nCursorPos = len(cText)
				nCursorBlink = 0
			ok
		ok
		if oEvent.nType = GUI_EVT_MOUSE
			nCursorPos = guiTextIndexAt(oKernel, cText, oEvent.nMouseX - textX(), nFontSize)
			nCursorBlink = 0
		ok

	func textX
		# X where the text starts (right-aligned for right-to-left text boxes)
		return alignX(nX + 8, nWidth - 16, oKernel.guiMeasureText(cText, nFontSize))
