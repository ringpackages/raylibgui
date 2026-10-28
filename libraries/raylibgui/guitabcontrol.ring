# Tabbed pages container

class GUITabControl from GUIWidget

	aPages = []
	aPageLabels = []
	nActivePageIndex = 1
	nTabHeight = 30
	nCornerRadius = 6

	func init oGUIKernel, nPosX, nPosY, nSizeW, nSizeH
		super.init(oGUIKernel, nPosX, nPosY, nSizeW, nSizeH)
		aPages = []
		aPageLabels = []
		return self

	func addPage cTitle
		add(aPages, cTitle)
		return len(aPages)

	func setPageLabel nPage, cLabel
		while len(aPageLabels) < nPage
			add(aPageLabels, "")
		end
		aPageLabels[nPage] = cLabel

	func activePage
		return nActivePageIndex

	func tabWidth nPage
		return oKernel.guiMeasureText(aPages[nPage], 14) + 24

	func tabX nPage
		# X of a tab header (the tabs start from the right for right-to-left tab controls)
		nOffset = 0
		for nPrev = 1 to nPage - 1
			nOffset += tabWidth(nPrev)
		next
		return partX(nOffset, tabWidth(nPage))

	func draw
		if !lVisible return ok
		oKernel.guiDrawRect(nX, nY, nWidth, nTabHeight, GUI_COLOR_PANEL_LIGHT)

		nMouseX = GetMouseX()
		nMouseY = GetMouseY()
		nPagesLen = len(aPages)
		for nPage = 1 to nPagesLen
			nTabX = tabX(nPage)
			nTabW = tabWidth(nPage)
			lTabHovered = oKernel.pointInRect(nMouseX, nMouseY, nTabX, nY, nTabW, nTabHeight)
			if nPage = nActivePageIndex
				oKernel.guiDrawRect(nTabX, nY, nTabW, nTabHeight, GUI_COLOR_PRIMARY)
				nTabTextColor = WHITE
			but lTabHovered
				oKernel.guiDrawRect(nTabX, nY, nTabW, nTabHeight, RAYLIBColor(60, 66, 82, 255))
				nTabTextColor = GUI_COLOR_PRIMARY_LIGHT
			else
				nTabTextColor = GUI_COLOR_TEXT_DIM
			ok
			oKernel.guiDrawText(aPages[nPage], nTabX + 12, nY + 8, 14, nTabTextColor)
		next

		nContentY = nY + nTabHeight
		nContentHeight = nHeight - nTabHeight
		nRound = roundness(nCornerRadius, nContentHeight)
		oKernel.guiDrawRectRounded(nX, nContentY, nWidth, nContentHeight, nRound, GUI_COLOR_PANEL)

		if nActivePageIndex >= 1 and nActivePageIndex <= len(aPageLabels)
			oKernel.guiScissorBegin(nX + 10, nContentY + 10, nWidth - 20, nContentHeight - 20)
			cLabel = aPageLabels[nActivePageIndex]
			oKernel.guiDrawText(cLabel, alignX(nX + 15, nWidth - 30, oKernel.guiMeasureText(cLabel, 14)),
				nContentY + 15, 14, GUI_COLOR_TEXT)
			oKernel.guiScissorEnd()
		ok

		nBorder = GUI_COLOR_BORDER
		if lFocused nBorder = GUI_COLOR_BORDER_FOCUS ok
		oKernel.guiDrawRectRoundedBorder(nX, nContentY, nWidth, nContentHeight, nRound, 1, nBorder)

	func handleEvent oEvent
		nPagesLen = len(aPages)
		if nPagesLen = 0 return ok
		if oEvent.nType = GUI_EVT_KEY
			nKey = visualKey(oEvent.nKey)
			if nKey = KEY_LEFT
				nActivePageIndex -= 1
				if nActivePageIndex < 1 nActivePageIndex = nPagesLen ok
			ok
			if nKey = KEY_RIGHT
				nActivePageIndex += 1
				if nActivePageIndex > nPagesLen nActivePageIndex = 1 ok
			ok
		ok
		if oEvent.nType = GUI_EVT_MOUSE
			for nPage = 1 to nPagesLen
				if oKernel.pointInRect(oEvent.nMouseX, oEvent.nMouseY, tabX(nPage), nY, tabWidth(nPage), nTabHeight)
					nActivePageIndex = nPage
				ok
			next
		ok
