# Text layout for custom fonts: Arabic letter joining and right-to-left display order
# (a simplified version of the Unicode bidirectional algorithm, enough for Arabic/English text)

func guiUTF8Decode cStr
	# Return the Unicode codepoints of a UTF-8 string
	aCodes = []
	nStrLen = len(cStr)
	nByte = 1
	while nByte <= nStrLen
		nFirst = ascii(cStr[nByte])
		if nFirst < 128
			nCode = nFirst
			nSize = 1
		but nFirst >= 240 and nByte + 3 <= nStrLen
			nCode = (nFirst - 240) * 262144 + (ascii(cStr[nByte + 1]) - 128) * 4096 +
				(ascii(cStr[nByte + 2]) - 128) * 64 + ascii(cStr[nByte + 3]) - 128
			nSize = 4
		but nFirst >= 224 and nByte + 2 <= nStrLen
			nCode = (nFirst - 224) * 4096 + (ascii(cStr[nByte + 1]) - 128) * 64 +
				ascii(cStr[nByte + 2]) - 128
			nSize = 3
		but nFirst >= 192 and nByte + 1 <= nStrLen
			nCode = (nFirst - 192) * 64 + ascii(cStr[nByte + 1]) - 128
			nSize = 2
		else
			nCode = 65533		# Replacement character (invalid UTF-8)
			nSize = 1
		ok
		aCodes + nCode
		nByte += nSize
	end
	return aCodes

func guiHasRTL cStr
	# Quick check: does the UTF-8 string contain Arabic characters?
	nStrLen = len(cStr)
	for nByte = 1 to nStrLen
		nCode = ascii(cStr[nByte])
		if (nCode >= 216 and nCode <= 219) or nCode = 239
			return true
		ok
	next
	return false

func guiCharType nCode
	# "R" right-to-left letter, "L" left-to-right letter, "N" number, "M" mark, "W" neutral
	if (nCode >= 48 and nCode <= 57) or (nCode >= 1632 and nCode <= 1641) or
	   (nCode >= 1776 and nCode <= 1785)
		return "N"
	ok
	if (nCode >= 1611 and nCode <= 1631) or nCode = 1648
		return "M"
	ok
	if (nCode >= 1536 and nCode <= 1791) or (nCode >= 64336 and nCode <= 65279)
		return "R"
	ok
	if (nCode >= 65 and nCode <= 90) or (nCode >= 97 and nCode <= 122) or
	   (nCode >= 192 and nCode != 215 and nCode != 247)
		return "L"
	ok
	return "W"

func guiArabicForms nCode
	# [nFinal, nInitial, nMedial] of an Arabic letter (NULL for other characters)
	if nCode >= 1569 and nCode <= 1610
		return GUI_ARABIC_FORMS[nCode - 1568]
	ok
	return NULL

func guiArabicJoinsNext nCode
	aForms = guiArabicForms(nCode)
	return islist(aForms) and aForms[2] > 0

func guiArabicJoinsPrev nCode
	aForms = guiArabicForms(nCode)
	return islist(aForms) and aForms[1] > 0

func guiArabicShape aCodes, aTypes
	# Return the codepoints to draw (Arabic letters get their joining forms,
	# 0 means nothing to draw: the Alef that is part of a Lam-Alef ligature)
	aGlyphs = []
	for nCode in aCodes aGlyphs + nCode next
	nCodesLen = len(aCodes)
	for nChar = 1 to nCodesLen
		if aGlyphs[nChar] = 0 loop ok
		aForms = guiArabicForms(aCodes[nChar])
		if !islist(aForms) loop ok
		# The previous and the next characters (marks are skipped)
		nPrev = nChar - 1
		while nPrev >= 1 and aTypes[nPrev] = "M" nPrev-- end
		nNext = nChar + 1
		while nNext <= nCodesLen and aTypes[nNext] = "M" nNext++ end
		lPrev = nPrev >= 1 and aForms[1] > 0 and guiArabicJoinsNext(aCodes[nPrev])
		# Lam-Alef ligature
		if aCodes[nChar] = 1604 and nNext <= nCodesLen
			for aLigature in GUI_ARABIC_LAMALEF
				if aLigature[1] = aCodes[nNext]
					if lPrev
						aGlyphs[nChar] = aLigature[3]
					else
						aGlyphs[nChar] = aLigature[2]
					ok
					aGlyphs[nNext] = 0
					exit
				ok
			next
			if aGlyphs[nChar] != 1604 loop ok
		ok
		lNext = nNext <= nCodesLen and aForms[2] > 0 and guiArabicJoinsPrev(aCodes[nNext])
		if lPrev and lNext
			aGlyphs[nChar] = aForms[3]
		but lPrev
			aGlyphs[nChar] = aForms[1]
		but lNext
			aGlyphs[nChar] = aForms[2]
		ok
	next
	return aGlyphs

func guiTextLayout cStr
	# Return [cVisual, aItems, lParagraphRTL]
	#   cVisual       : the text to draw (joined letters in display order)
	#   aItems        : the characters in display order: [nChar (logical index), cGlyph, lRTL]
	#   lParagraphRTL : the text direction (from its first letter)
	aCodes = guiUTF8Decode(cStr)
	nCodesLen = len(aCodes)

	# Character types (marks take the type of their base character)
	aTypes = []
	for nChar = 1 to nCodesLen
		cType = guiCharType(aCodes[nChar])
		if cType = "M" and nChar > 1 cType = aTypes[nChar - 1] ok
		aTypes + cType
	next

	# Paragraph direction: the first strong character
	lParagraphRTL = false
	for cType in aTypes
		if cType = "R" lParagraphRTL = true exit ok
		if cType = "L" exit ok
	next
	nBaseLevel = 0
	if lParagraphRTL nBaseLevel = 1 ok
	cNumberDir = "L"
	if lParagraphRTL cNumberDir = "R" ok

	# Levels: right-to-left characters are odd, left-to-right characters (and numbers) are even
	aLevels = []
	for nChar = 1 to nCodesLen
		cType = aTypes[nChar]
		# A separator between two digits is part of the number (1.5, 10:30, 1/2)
		if cType = "W" and nChar > 1 and nChar < nCodesLen and
		   find([44, 46, 47, 58], aCodes[nChar]) > 0 and
		   aTypes[nChar - 1] = "N" and aTypes[nChar + 1] = "N"
			cType = "N"
		ok
		if cType = "W"
			# Neutral: the direction of the surrounding characters (or the paragraph)
			cBefore = ""
			nPos = nChar - 1
			while nPos >= 1 and aTypes[nPos] = "W" nPos-- end
			if nPos >= 1 cBefore = aTypes[nPos] ok
			cAfter = ""
			nPos = nChar + 1
			while nPos <= nCodesLen and aTypes[nPos] = "W" nPos++ end
			if nPos <= nCodesLen cAfter = aTypes[nPos] ok
			if cBefore = "N" cBefore = cNumberDir ok
			if cAfter = "N" cAfter = cNumberDir ok
			cType = "L"
			if lParagraphRTL cType = "R" ok
			if cBefore = cAfter and cBefore != "" cType = cBefore ok
		ok
		if cType = "R"
			aLevels + 1
		else
			aLevels + (nBaseLevel + (nBaseLevel % 2))	# 0 (LTR paragraph) or 2 (RTL paragraph)
		ok
	next

	aGlyphs = guiArabicShape(aCodes, aTypes)

	# Clusters: a base character with its marks (kept together while reordering)
	aClusters = []		# [nLevel, aChars]
	for nChar = 1 to nCodesLen
		if guiCharType(aCodes[nChar]) = "M" and len(aClusters) > 0
			aClusters[len(aClusters)][2] + nChar
		else
			aClusters + [aLevels[nChar], [nChar]]
		ok
	next

	# Reorder: from the highest level, reverse every run of clusters at that level or higher
	nMaxLevel = 0
	for aCluster in aClusters nMaxLevel = max(nMaxLevel, aCluster[1]) next
	nClustersLen = len(aClusters)
	for nLevel = nMaxLevel to 1 step -1
		nStart = 1
		while nStart <= nClustersLen
			if aClusters[nStart][1] < nLevel
				nStart++
				loop
			ok
			nEnd = nStart
			while nEnd < nClustersLen and aClusters[nEnd + 1][1] >= nLevel nEnd++ end
			# Reverse aClusters[nStart..nEnd]
			nLeft = nStart
			nRight = nEnd
			while nLeft < nRight
				aTemp = aClusters[nLeft]
				aClusters[nLeft] = aClusters[nRight]
				aClusters[nRight] = aTemp
				nLeft++
				nRight--
			end
			nStart = nEnd + 1
		end
	next

	cVisual = ""
	aItems = []
	for aCluster in aClusters
		lRTL = (aCluster[1] % 2 = 1)
		for nChar in aCluster[2]
			cGlyph = ""
			if aGlyphs[nChar] > 0 cGlyph = guiUTF8Char(aGlyphs[nChar]) ok
			cVisual += cGlyph
			aItems + [nChar, cGlyph, lRTL]
		next
	next
	return [cVisual, aItems, lParagraphRTL]

func guiFontCharset
	# The characters loaded from font files: ASCII, Latin-1, Arabic and Arabic presentation forms
	cCharset = ""
	for nCode = 32 to 126 cCharset += char(nCode) next
	for nCode = 160 to 255 cCharset += guiUTF8Char(nCode) next
	for nCode = 1536 to 1791 cCharset += guiUTF8Char(nCode) next
	for nCode = 65136 to 65279 cCharset += guiUTF8Char(nCode) next
	return cCharset

func guiFontFile cFileName
	# Find a font file of the package (installed or running from the package source folder)
	aFolders = [exefolder() + "../libraries/raylibgui/font/", "../../libraries/raylibgui/font/",
		"libraries/raylibgui/font/", "font/", ""]
	for cFolder in aFolders
		if fexists(cFolder + cFileName) return cFolder + cFileName ok
	next
	return ""
