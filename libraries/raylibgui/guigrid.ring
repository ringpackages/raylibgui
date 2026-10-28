# Data table with headers, selection and inline cell editing

class GUIGrid from GUIWidget

	aColumns = []		# List of [cName, nWidth]
	aRows = []		# List of rows (each row is a list of cells)
	nCurrentRow = 1
	nCurrentCol = 1
	nScrollOffset = 0
	nHeaderHeight = 28
	nRowHeight = 24
	nCornerRadius = 4
	lShowRowNumbers = true
	nRowNumWidth = 40
	lEditable = true
	lEditing = false
	cEditText = ""
	nEditCursorPos = 0
	nEditCursorBlink = 0.0
	nColSepWidth = 1

	func init oGUIKernel, nPosX, nPosY, nSizeW, nSizeH
		super.init(oGUIKernel, nPosX, nPosY, nSizeW, nSizeH)
		aColumns = []
		aRows = []
		return self

	func addColumn cName, nColWidth
		add(aColumns, [cName, nColWidth])

	func addRow aRowData
		add(aRows, aRowData)

	func rowCount
		return len(aRows)

	func columnCount
		return len(aColumns)

	func setCell nRow, nCol, cValue
		if nRow >= 1 and nRow <= len(aRows) and nCol >= 1
			while len(aRows[nRow]) < nCol
				add(aRows[nRow], "")
			end
			aRows[nRow][nCol] = cValue
		ok

	func getCell nRow, nCol
		if nRow >= 1 and nRow <= len(aRows)
			if nCol >= 1 and nCol <= len(aRows[nRow])
				return aRows[nRow][nCol]
			ok
		ok
		return ""

	func deleteRow nRow
		if nRow < 1 or nRow > len(aRows) return ok
		lEditing = false
		del(aRows, nRow)
		nRowsLen = len(aRows)
		if nCurrentRow > nRowsLen nCurrentRow = nRowsLen ok
		if nCurrentRow < 1 nCurrentRow = 1 ok
		if nScrollOffset > nRowsLen - visibleRows()
			nScrollOffset = max(0, nRowsLen - visibleRows())
		ok

	func selectCell nRow, nCol
		if nRow < 1 or nRow > len(aRows) return ok
		if lEditing saveEdit() ok
		nCurrentRow = nRow
		nCurrentCol = guiClamp(nCol, 1, max(1, len(aColumns)))
		adjustScroll()

	func clearData
		aRows = []
		nCurrentRow = 1
		nCurrentCol = 1
		nScrollOffset = 0
		lEditing = false

	func visibleRows
		nVisCount = floor((nHeight - nHeaderHeight - 1) / nRowHeight)
		if nVisCount < 1 nVisCount = 1 ok
		return nVisCount

	func draw
		if !lVisible return ok
		nColsLen = len(aColumns)
		nRowsLen = len(aRows)
		if nColsLen = 0 return ok

		# Background
		nRound = roundness(nCornerRadius, nHeight)
		oKernel.guiDrawRectRounded(nX, nY, nWidth, nHeight, nRound, GUI_COLOR_INPUT_BG)

		# ---- Header ----
		nSepColor = RAYLIBColor(55, 60, 74, 200)
		if lShowRowNumbers
			nNumX = rowNumberX()
			oKernel.guiDrawRect(nNumX, nY, nRowNumWidth, nHeaderHeight, GUI_COLOR_PANEL_LIGHT)
			oKernel.guiScissorBegin(nNumX, nY, nRowNumWidth, nHeaderHeight)
			oKernel.guiDrawText("#", cellTextX(nNumX, nRowNumWidth, "#", 14, 8), nY + 6, 14, GUI_COLOR_TEXT_DIM)
			oKernel.guiScissorEnd()
			oKernel.guiDrawRect(partX(nRowNumWidth, nColSepWidth), nY, nColSepWidth, nHeaderHeight, nSepColor)
		ok

		for nCol = 1 to nColsLen
			nColWidth = aColumns[nCol][2]
			nCellX = columnLeft(nCol)
			oKernel.guiDrawRect(nCellX, nY, nColWidth, nHeaderHeight, GUI_COLOR_PANEL_LIGHT)
			oKernel.guiScissorBegin(nCellX + 4, nY, nColWidth - 8, nHeaderHeight)
			oKernel.guiDrawText(aColumns[nCol][1], cellTextX(nCellX, nColWidth, aColumns[nCol][1], 14, 8),
				nY + 6, 14, GUI_COLOR_TEXT_DIM)
			oKernel.guiScissorEnd()
			if nCol < nColsLen
				oKernel.guiDrawRect(partX(columnOffset(nCol) + nColWidth, nColSepWidth), nY,
					nColSepWidth, nHeaderHeight, nSepColor)
			ok
		next

		oKernel.guiDrawLine(nX, nY + nHeaderHeight, nX + nWidth, nY + nHeaderHeight, GUI_COLOR_BORDER)

		# ---- Data rows ----
		nRowLineColor = RAYLIBColor(55, 60, 74, 150)
		nCellSepColor = RAYLIBColor(55, 60, 74, 100)
		nMouseX = GetMouseX()
		nMouseY = GetMouseY()
		nDataY = nY + nHeaderHeight + 1
		nDataHeight = nHeight - nHeaderHeight - 1
		oKernel.guiScissorBegin(nX, nDataY, nWidth, nDataHeight)
		nVisCount = floor(nDataHeight / nRowHeight)
		if nVisCount < 1 nVisCount = 1 ok

		for nVisRow = 1 to nVisCount
			nRow = nScrollOffset + nVisRow
			if nRow > nRowsLen exit ok
			nRowY = nDataY + (nVisRow - 1) * nRowHeight

			lRowHovered = oKernel.pointInRect(nMouseX, nMouseY, nX, nRowY, nWidth, nRowHeight)
			lCurrentRow = (nRow = nCurrentRow)

			# Row background
			if lCurrentRow and lFocused
				oKernel.guiDrawRect(nX, nRowY, nWidth, nRowHeight, RAYLIBColor(35, 45, 60, 255))
			but lCurrentRow
				oKernel.guiDrawRect(nX, nRowY, nWidth, nRowHeight, RAYLIBColor(45, 50, 62, 255))
			but lRowHovered
				oKernel.guiDrawRect(nX, nRowY, nWidth, nRowHeight, RAYLIBColor(40, 44, 58, 255))
			ok

			oKernel.guiDrawLine(nX, nRowY + nRowHeight, nX + nWidth, nRowY + nRowHeight, nRowLineColor)

			# Row number cell
			if lShowRowNumbers
				nNumColor = GUI_COLOR_TEXT_DIM
				if lCurrentRow and lFocused nNumColor = GUI_COLOR_PRIMARY_LIGHT ok
				nNumX = rowNumberX()
				oKernel.guiScissorBegin(nNumX, nRowY, nRowNumWidth, nRowHeight)
				oKernel.guiDrawText("" + nRow, cellTextX(nNumX, nRowNumWidth, "" + nRow, 13, 8), nRowY + 5, 13, nNumColor)
				oKernel.guiScissorEnd()
				oKernel.guiDrawRect(partX(nRowNumWidth, nColSepWidth), nRowY, nColSepWidth, nRowHeight, nRowLineColor)
			ok

			# Cells
			aRow = aRows[nRow]
			nCellsLen = len(aRow)
			for nCol = 1 to nColsLen
				nColWidth = aColumns[nCol][2]
				nCellX = columnLeft(nCol)
				lCurrentCell = (lCurrentRow and nCol = nCurrentCol)

				if lCurrentCell and lFocused
					if lEditing
						# Edit mode: gold/yellow background
						oKernel.guiDrawRect(nCellX, nRowY + 1, nColWidth, nRowHeight - 2,
							RAYLIBColor(60, 55, 20, 255))
						oKernel.guiDrawRectBorder(nCellX, nRowY + 1, nColWidth, nRowHeight - 2,
							RAYLIBColor(200, 180, 50, 255))
					else
						oKernel.guiDrawRect(nCellX, nRowY + 1, nColWidth, nRowHeight - 2, GUI_COLOR_SELECT)
					ok
				ok

				if lCurrentCell and lEditing
					drawEditCell(nCellX, nRowY, nColWidth)
				else
					nCellColor = GUI_COLOR_TEXT
					if lCurrentCell and lFocused
						nCellColor = GUI_COLOR_SELECT_TEXT
					but lRowHovered and !(lCurrentRow and lFocused)
						nCellColor = GUI_COLOR_PRIMARY_LIGHT
					ok
					cCellText = ""
					if nCol <= nCellsLen cCellText = aRow[nCol] ok
					oKernel.guiScissorBegin(nCellX + 4, nRowY, nColWidth - 8, nRowHeight)
					oKernel.guiDrawText(cCellText, cellTextX(nCellX, nColWidth, cCellText, 13, 6), nRowY + 5, 13, nCellColor)
					oKernel.guiScissorEnd()
				ok

				if nCol < nColsLen
					oKernel.guiDrawRect(partX(columnOffset(nCol) + nColWidth, nColSepWidth), nRowY,
						nColSepWidth, nRowHeight, nCellSepColor)
				ok
			next
		next
		oKernel.guiScissorEnd()

		# ---- Border ----
		nBorder = GUI_COLOR_BORDER
		nThick = 1
		if lFocused
			nBorder = GUI_COLOR_BORDER_FOCUS
			nThick = 2
		but lHovered
			nBorder = GUI_COLOR_PRIMARY_LIGHT
		ok
		oKernel.guiDrawRectRoundedBorder(nX, nY, nWidth, nHeight, nRound, nThick, nBorder)

	func drawEditCell nCellX, nRowY, nColWidth
		nTextX = cellTextX(nCellX, nColWidth, cEditText, 13, 6)
		oKernel.guiScissorBegin(nCellX + 4, nRowY, nColWidth - 8, nRowHeight)
		oKernel.guiDrawText(cEditText, nTextX, nRowY + 5, 13, RAYLIBColor(240, 220, 100, 255))
		oKernel.guiScissorEnd()
		# Blinking cursor
		nEditCursorBlink += GetFrameTime()
		while nEditCursorBlink >= 1.0
			nEditCursorBlink -= 1.0
		end
		if nEditCursorBlink < 0.5
			nCursorX = nTextX + oKernel.guiCursorX(cEditText, nEditCursorPos, 13)
			oKernel.guiDrawRect(nCursorX, nRowY + 4, 2, nRowHeight - 8, RAYLIBColor(255, 220, 60, 255))
		ok

	func startEditing
		if !lEditable or len(aRows) = 0 return ok
		lEditing = true
		cEditText = getCell(nCurrentRow, nCurrentCol)
		nEditCursorPos = len(cEditText)
		nEditCursorBlink = 0

	func saveEdit
		setCell(nCurrentRow, nCurrentCol, cEditText)
		lEditing = false

	func cancelEdit
		lEditing = false

	func handleEvent oEvent
		if len(aRows) = 0 or len(aColumns) = 0 return ok

		if oEvent.nType = GUI_EVT_KEY
			if lEditing
				handleEditKey(oEvent.nKey)
			else
				handleNavKey(oEvent.nKey)
			ok
		ok

		if oEvent.nType = GUI_EVT_CHAR and lEditing
			if oEvent.nCharCode >= 32
				aResult = guiInsertChar(cEditText, nEditCursorPos, oEvent.nCharCode)
				cEditText = aResult[1]
				nEditCursorPos = aResult[2]
				nEditCursorBlink = 0
			ok
		ok

		if oEvent.nType = GUI_EVT_MOUSE
			handleMouseClick(oEvent.nMouseX, oEvent.nMouseY)
		ok

	func handleEditKey nKey
		# Left/Right move the cursor visually (swapped for right-to-left text)
		nKey = oKernel.textKey(cEditText, nKey)
		# ENTER - save and exit edit
		if nKey = KEY_ENTER or nKey = KEY_KP_ENTER
			saveEdit()
			return
		ok
		# ESCAPE - cancel edit
		if nKey = KEY_ESCAPE
			cancelEdit()
			return
		ok
		# TAB - save and move to the next (Shift: previous) cell
		if nKey = KEY_TAB
			saveEdit()
			if guiIsShiftDown()
				if nCurrentCol > 1
					nCurrentCol -= 1
				but nCurrentRow > 1
					nCurrentRow -= 1
					nCurrentCol = len(aColumns)
					adjustScroll()
				ok
			else
				if nCurrentCol < len(aColumns)
					nCurrentCol += 1
				but nCurrentRow < len(aRows)
					nCurrentRow += 1
					nCurrentCol = 1
					adjustScroll()
				ok
			ok
			startEditing()
			return
		ok
		# Cursor movement inside the edit text
		nEditLen = len(cEditText)
		if nKey = KEY_BACKSPACE and nEditCursorPos > 0
			aResult = guiDeleteBefore(cEditText, nEditCursorPos)
			cEditText = aResult[1]
			nEditCursorPos = aResult[2]
		ok
		if nKey = KEY_DELETE and nEditCursorPos < nEditLen
			cEditText = guiDeleteAfter(cEditText, nEditCursorPos)
		ok
		if nKey = KEY_LEFT and nEditCursorPos > 0
			nEditCursorPos = guiPrevCharPos(cEditText, nEditCursorPos)
		ok
		if nKey = KEY_RIGHT and nEditCursorPos < nEditLen
			nEditCursorPos = guiNextCharPos(cEditText, nEditCursorPos)
		ok
		if nKey = KEY_HOME
			nEditCursorPos = 0
		ok
		if nKey = KEY_END
			nEditCursorPos = len(cEditText)
		ok
		nEditCursorBlink = 0

	func handleNavKey nKey
		nKey = visualKey(nKey)
		nRowsLen = len(aRows)
		nColsLen = len(aColumns)

		# ENTER or F2 = start editing
		if nKey = KEY_ENTER or nKey = KEY_KP_ENTER or nKey = KEY_F2
			startEditing()
			return
		ok
		if nKey = KEY_UP and nCurrentRow > 1
			nCurrentRow -= 1
		ok
		if nKey = KEY_DOWN and nCurrentRow < nRowsLen
			nCurrentRow += 1
		ok
		if nKey = KEY_LEFT and nCurrentCol > 1
			nCurrentCol -= 1
		ok
		if nKey = KEY_RIGHT and nCurrentCol < nColsLen
			nCurrentCol += 1
		ok
		if nKey = KEY_HOME
			nCurrentCol = 1
		ok
		if nKey = KEY_END
			nCurrentCol = nColsLen
		ok
		if nKey = KEY_PAGE_UP
			nCurrentRow = guiClamp(nCurrentRow - visibleRows(), 1, nRowsLen)
		ok
		if nKey = KEY_PAGE_DOWN
			nCurrentRow = guiClamp(nCurrentRow + visibleRows(), 1, nRowsLen)
		ok
		adjustScroll()

	func columnOffset nCol
		# Distance of a column from the grid start (the right side for right-to-left grids)
		nOffset = 0
		if lShowRowNumbers nOffset = nRowNumWidth + nColSepWidth ok
		for nColumn = 1 to nCol - 1
			nOffset += aColumns[nColumn][2] + nColSepWidth
		next
		return nOffset

	func columnLeft nCol
		# X of the left side of a column
		return partX(columnOffset(nCol), aColumns[nCol][2])

	func rowNumberX
		# X of the left side of the row numbers column
		return partX(0, nRowNumWidth)

	func cellTextX nCellX, nCellWidth, cText, nSize, nPadding
		# X of a cell text (right-aligned for right-to-left grids)
		if !lRightToLeft return nCellX + nPadding ok
		return alignX(nCellX + nPadding, nCellWidth - nPadding * 2, oKernel.guiMeasureText(cText, nSize))

	func handleMouseClick nMouseX, nMouseY
		nRowsLen = len(aRows)
		nColsLen = len(aColumns)

		# Clicked row
		nRelY = nMouseY - nY - nHeaderHeight - 1
		if nRelY < 0 return ok
		nClickRow = nScrollOffset + floor(nRelY / nRowHeight) + 1
		if nClickRow < 1 or nClickRow > nRowsLen return ok

		# Row number area - just select the row
		if lShowRowNumbers and nMouseX >= rowNumberX() and nMouseX < rowNumberX() + nRowNumWidth
			if lEditing saveEdit() ok
			nCurrentRow = nClickRow
			adjustScroll()
			return
		ok

		# Clicked column
		nClickCol = 0
		for nCol = 1 to nColsLen
			nColLeft = columnLeft(nCol)
			if nMouseX >= nColLeft and nMouseX < nColLeft + aColumns[nCol][2]
				nClickCol = nCol
				exit
			ok
		next
		if nClickCol = 0 return ok

		if nCurrentRow = nClickRow and nCurrentCol = nClickCol
			if lEditing
				# Click inside the edit cell - reposition the cursor
				nEditX = nMouseX - cellTextX(columnLeft(nClickCol), aColumns[nClickCol][2], cEditText, 13, 6)
				nEditCursorPos = guiTextIndexAt(oKernel, cEditText, nEditX, 13)
				nEditCursorBlink = 0
			else
				# Clicking the selected cell starts editing
				startEditing()
			ok
		else
			# Different cell - save any edit and move
			if lEditing saveEdit() ok
			nCurrentRow = nClickRow
			nCurrentCol = nClickCol
			adjustScroll()
		ok

	func adjustScroll
		nVisCount = visibleRows()
		if nCurrentRow > nScrollOffset + nVisCount
			nScrollOffset = nCurrentRow - nVisCount
		ok
		if nCurrentRow <= nScrollOffset
			nScrollOffset = nCurrentRow - 1
		ok
		if nScrollOffset < 0 nScrollOffset = 0 ok

	func handleWheel nDelta
		if nDelta > 0 and nScrollOffset > 0
			nScrollOffset -= 1
		but nDelta < 0 and nScrollOffset < len(aRows) - visibleRows()
			nScrollOffset += 1
		ok
