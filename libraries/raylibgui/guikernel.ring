# RayLib rendering abstraction layer
# Note: the methods use the gui prefix (guiDrawText, etc.) because methods are
# called before functions inside classes (drawText() would hide DrawText())

class GUIKernel

	nScreenWidth = 0
	nScreenHeight = 0
	nFontSize = 16

	# Custom font (TTF/OTF): one RayLib font is loaded for each text size
	cFontFile = ""
	nFontScale = 1.0		# Font size multiplier (font files can look smaller than the default font)
	aFonts = []			# [nPixels, oFont, cSpace]
	nMinSpaceWidth = 0.25		# Minimum space width (part of the text size)
	cFontCharset = ""
	aLayoutCache = []		# Text layouts (Arabic joining and display order): [cText, aLayout]
	nLayoutCacheMax = 500

	func init
		nScreenWidth = GUI_SCREEN_W
		nScreenHeight = GUI_SCREEN_H
		aFonts = []
		aLayoutCache = []
		return self

	func getScreenWidth
		return nScreenWidth

	func getScreenHeight
		return nScreenHeight

	# ---- Fonts ----

	func loadFont cFileName
		# Use a font file for all the text (call it after InitWindow()); returns false if not found
		if !fexists(cFileName) return false ok
		unloadFonts()
		cFontFile = cFileName
		if cFontCharset = "" cFontCharset = guiFontCharset() ok
		return true

	func useDefaultFont
		unloadFonts()
		cFontFile = ""

	func hasCustomFont
		return cFontFile != ""

	func unloadFonts
		for aFont in aFonts
			UnloadFont(aFont[2])
		next
		aFonts = []
		aLayoutCache = []

	func fontFor nSize
		# The font for a text size (loaded on first use)
		return fontEntry(nSize)[2]

	func fontEntry nSize
		# [nPixels, oFont, cSpace] for a text size
		nPixels = floor(nSize * nFontScale)
		for aFont in aFonts
			if aFont[1] = nPixels return aFont ok
		next
		oFont = LoadFontExForText(cFontFile, nPixels, cFontCharset)
		# Some fonts have narrow spaces (and RayLib rounds the widths down): use more spaces
		nSpaceWidth = MeasureTextEx(oFont, " ", nPixels, 0).x
		cSpace = " "
		if nSpaceWidth > 0
			cSpace = copy(" ", max(1, ceil(nSize * nMinSpaceWidth / nSpaceWidth)))
		ok
		aFonts + [nPixels, oFont, cSpace]
		return aFonts[len(aFonts)]

	func fontText cVisual, nSize
		# The text to draw/measure with the font (spaces widened if needed)
		cSpace = fontEntry(nSize)[3]
		if cSpace = " " return cVisual ok
		return substr(cVisual, " ", cSpace)

	func textLayout cStr
		# [cVisual, aItems] (see guiTextLayout()), cached because the text is drawn every frame
		if !guiHasRTL(cStr) return [cStr, NULL, false] ok
		nIndex = find(aLayoutCache, cStr, 1)
		if nIndex > 0 return aLayoutCache[nIndex][2] ok
		if len(aLayoutCache) >= nLayoutCacheMax aLayoutCache = [] ok
		aLayout = guiTextLayout(cStr)
		aLayoutCache + [cStr, aLayout]
		return aLayout

	func isRTLText cStr
		return cFontFile != "" and guiHasRTL(cStr)

	func isParagraphRTL cStr
		# Does the text start with a right-to-left letter (displayed from the right)?
		if !isRTLText(cStr) return false ok
		return textLayout(cStr)[3]

	func textKey cStr, nKey
		# Left and Right arrows move the cursor visually: swapped for right-to-left text
		if isParagraphRTL(cStr)
			if nKey = KEY_LEFT return KEY_RIGHT ok
			if nKey = KEY_RIGHT return KEY_LEFT ok
		ok
		return nKey

	# ---- Drawing ----

	func guiDrawRect nX, nY, nW, nH, nColor
		DrawRectangle(nX, nY, nW, nH, nColor)

	func guiDrawRectBorder nX, nY, nW, nH, nColor
		DrawRectangleLines(nX, nY, nW, nH, nColor)

	func guiDrawRectRounded nX, nY, nW, nH, nRoundness, nColor
		DrawRectangleRounded(Rectangle(nX, nY, nW, nH), nRoundness, 8, nColor)

	func guiDrawRectRoundedBorder nX, nY, nW, nH, nRoundness, nThick, nColor
		DrawRectangleRoundedLines(Rectangle(nX, nY, nW, nH), nRoundness, 8, nThick, nColor)

	func guiDrawLine nX1, nY1, nX2, nY2, nColor
		DrawLine(nX1, nY1, nX2, nY2, nColor)

	func guiDrawText cStr, nX, nY, nSize, nColor
		if cFontFile = ""
			DrawText(cStr, nX, nY, nSize, nColor)
			return
		ok
		if cStr = "" return ok
		# Center the (scaled) font on the line of the requested size
		nPixels = floor(nSize * nFontScale)
		nOffsetY = floor((nSize - nPixels) / 2)
		DrawTextEx(fontFor(nSize), fontText(textLayout(cStr)[1], nSize), Vector2(nX, nY + nOffsetY), nPixels, 0, nColor)

	func guiMeasureText cStr, nSize
		if cFontFile = ""
			return MeasureText(cStr, nSize)
		ok
		return measureVisual(textLayout(cStr)[1], nSize)

	func measureVisual cVisual, nSize
		# Width of text that is already in display order
		if cVisual = "" return 0 ok
		return MeasureTextEx(fontFor(nSize), fontText(cVisual, nSize), floor(nSize * nFontScale), 0).x

	func guiCursorPositions cStr, nSize
		# X position (relative to the text start) of every cursor position:
		# [[nBytePos, nX], ...] for the position before each character and the end of the text
		aCursors = []
		if !isRTLText(cStr)
			nStrLen = len(cStr)
			for nPos = 0 to nStrLen
				if nPos < nStrLen and guiIsUTF8Continuation(cStr, nPos + 1) loop ok
				aCursors + [nPos, guiMeasureText(left(cStr, nPos), nSize)]
			next
			return aCursors
		ok
		# Right-to-left text: the X range of each character in display order
		aLayout = textLayout(cStr)
		aItems = aLayout[2]
		lParagraphRTL = aLayout[3]
		nCharsLen = len(aItems)
		aLeft = list(nCharsLen)
		aRight = list(nCharsLen)
		aRTL = list(nCharsLen)
		nX = 0
		for aItem in aItems
			nWidth = measureVisual(aItem[2], nSize)
			aLeft[aItem[1]] = nX
			aRight[aItem[1]] = nX + nWidth
			aRTL[aItem[1]] = aItem[3]
			nX += nWidth
		next
		# The text start and end are on the right side for right-to-left text,
		# the cursor after a character is on its left side (right-to-left) or its right side
		if lParagraphRTL
			aCursors + [0, nX]
		else
			aCursors + [0, 0]
		ok
		nPos = 0
		for nChar = 1 to nCharsLen
			nPos = guiNextCharPos(cStr, nPos)
			if nChar = nCharsLen
				if lParagraphRTL
					aCursors + [nPos, 0]
				else
					aCursors + [nPos, nX]
				ok
			but aRTL[nChar]
				aCursors + [nPos, aLeft[nChar]]
			else
				aCursors + [nPos, aRight[nChar]]
			ok
		next
		return aCursors

	func guiCursorX cStr, nPos, nSize
		# X position (relative to the text start) of the cursor at nPos (in bytes)
		if !isRTLText(cStr)
			return guiMeasureText(left(cStr, nPos), nSize)
		ok
		for aCursor in guiCursorPositions(cStr, nSize)
			if aCursor[1] = nPos return aCursor[2] ok
		next
		return 0

	func guiScissorBegin nX, nY, nW, nH
		BeginScissorMode(nX, nY, nW, nH)

	func guiScissorEnd
		EndScissorMode()

	func pointInRect nPX, nPY, nRX, nRY, nRW, nRH
		return nPX >= nRX and nPX < nRX + nRW and nPY >= nRY and nPY < nRY + nRH
