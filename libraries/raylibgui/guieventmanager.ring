# Event loop, widgets registration and focus management

class GUIEventManager

	oKernel = NULL
	aWidgets = []
	nFocusIndex = 0
	aFocusableIndices = []
	oStatusBar = NULL
	nHoveredIndex = 0
	lRightToLeft = false

	func init oGUIKernel
		oKernel = ref(oGUIKernel)
		aWidgets = []
		aFocusableIndices = []
		return self

	func addWidget oWidget
		add(aWidgets, ref(oWidget))
		if oWidget.lFocusable
			add(aFocusableIndices, len(aWidgets))
		ok
		if lRightToLeft
			mirrorWidget(len(aWidgets))
		ok

	func setRightToLeft lValue
		# Right-to-left layout for all the widgets: mirror their positions on the screen
		# (positions are always given for the left-to-right layout)
		if lValue = lRightToLeft return ok
		lRightToLeft = lValue
		nWidgetsLen = len(aWidgets)
		for nWidget = 1 to nWidgetsLen
			mirrorWidget(nWidget)
		next

	func mirrorWidget nWidget
		oWidget = ref(aWidgets[nWidget])
		oWidget.nX = oKernel.nScreenWidth - oWidget.nX - oWidget.nWidth
		oWidget.setRightToLeft(lRightToLeft)

	func setFocusByIndex nIndex
		nWidgetsLen = len(aWidgets)
		if nFocusIndex > 0 and nFocusIndex <= nWidgetsLen
			aWidgets[nFocusIndex].lFocused = false
		ok
		nFocusIndex = nIndex
		if nIndex > 0 and nIndex <= nWidgetsLen
			aWidgets[nIndex].lFocused = true
			updateStatus()
		ok

	func setFocus oWidget
		cClassName = classname(oWidget)
		nWidgetsLen = len(aWidgets)
		for nWidget = 1 to nWidgetsLen
			oItem = ref(aWidgets[nWidget])
			if classname(oItem) = cClassName and
			   oItem.nX = oWidget.nX and oItem.nY = oWidget.nY and
			   oItem.nWidth = oWidget.nWidth and oItem.nHeight = oWidget.nHeight
				setFocusByIndex(nWidget)
				return
			ok
		next

	func getFocused
		# ref() shares the object (a plain assignment copies it when the list is its only owner)
		if nFocusIndex > 0 and nFocusIndex <= len(aWidgets)
			return ref(aWidgets[nFocusIndex])
		ok
		return NULL

	func setStatusBar oBar
		oStatusBar = ref(oBar)

	func updateStatus
		if oStatusBar = NULL return ok
		if nFocusIndex = 0
			oStatusBar.setText("Ready - Click widgets or press TAB to navigate")
			return
		ok
		cClassName = classname(aWidgets[nFocusIndex])
		switch cClassName
		on "guitextbox"
			cHint = "Type to edit | Home/End: cursor | Arrows: move cursor"
		on "guicheckbox"
			cHint = "SPACE/ENTER: toggle | Click: toggle"
		on "guilistbox"
			cHint = "Up/Down: select | Scroll wheel: scroll | Click: select item"
		on "guicombobox"
			cHint = "Up/Down: change | ENTER: open/close | Click: open dropdown"
		on "guispinner"
			cHint = "Left/Right: adjust | Click +/- buttons"
		on "guislider"
			cHint = "Left/Right: adjust | Click/drag: set value"
		on "guibutton"
			cHint = "ENTER/SPACE: activate | Click: activate"
		on "guitabcontrol"
			cHint = "Left/Right: switch tabs | Click tab header"
		on "guigrid"
			cHint = "Arrows: move | ENTER/F2: edit cell | Home/End: first/last column | PgUp/PgDn: page"
		on "guitreeview"
			cHint = "Up/Down: select | Left/Right: collapse/expand | ENTER/SPACE: toggle"
		other
			cHint = "TAB: next widget | Shift+TAB: previous"
		off
		oStatusBar.setText("Focused: " + cClassName + " - " + cHint)

	func focusNext
		moveFocus(1)

	func focusPrev
		moveFocus(-1)

	func moveFocus nDirection
		# Find the next/previous VISIBLE focusable widget
		nFocusableLen = len(aFocusableIndices)
		if nFocusableLen = 0 return ok
		nPos = 0
		for nFocusable = 1 to nFocusableLen
			if aFocusableIndices[nFocusable] = nFocusIndex
				nPos = nFocusable
				exit
			ok
		next
		for nTry = 1 to nFocusableLen
			nPos += nDirection
			if nPos > nFocusableLen nPos = 1 ok
			if nPos < 1 nPos = nFocusableLen ok
			nIndex = aFocusableIndices[nPos]
			if aWidgets[nIndex].lVisible and aWidgets[nIndex].lEnabled
				setFocusByIndex(nIndex)
				return
			ok
		next

	func processInput
		oMenuBar = findActiveMenuBar()

		# --- Keyboard ---
		nKey = GetKeyPressed()
		while nKey != 0

			# F2 goes to the focused Grid for cell editing (before the MenuBar)
			if nKey = KEY_F2 and nFocusIndex > 0
				oFocused = ref(aWidgets[nFocusIndex])
				if oFocused.lVisible and oFocused.lEnabled and classname(oFocused) = "guigrid"
					if oFocused.lEditable and !oFocused.lEditing
						oFocused.handleEvent(newKeyEvent(nKey))
						nKey = GetKeyPressed()
						loop
					ok
				ok
			ok

			# Send to the MenuBar first (active menu or F2)
			if oMenuBar != NULL
				if oMenuBar.handleEvent(newKeyEvent(nKey))
					nKey = GetKeyPressed()
					loop
				ok
			ok

			# TAB navigation (unless the grid is editing - TAB moves between cells)
			if nKey = KEY_TAB
				lGridEditing = false
				if nFocusIndex > 0
					oFocused = ref(aWidgets[nFocusIndex])
					if classname(oFocused) = "guigrid" and oFocused.lEditing
						lGridEditing = true
					ok
				ok
				if lGridEditing
					aWidgets[nFocusIndex].handleEvent(newKeyEvent(nKey))
				but guiIsShiftDown()
					focusPrev()
				else
					focusNext()
				ok
				nKey = GetKeyPressed()
				loop
			ok

			# Send the key event to the focused widget (only if visible)
			if nFocusIndex > 0
				oFocused = ref(aWidgets[nFocusIndex])
				if oFocused.lVisible and oFocused.lEnabled
					oFocused.handleEvent(newKeyEvent(nKey))
				ok
			ok

			nKey = GetKeyPressed()
		end

		# --- Characters (the system applies the keyboard layout, Shift and CAPS LOCK) ---
		nCharCode = GetCharPressed()
		while nCharCode != 0
			lMenuOpen = false
			if oMenuBar != NULL lMenuOpen = oMenuBar.lMenuOpen ok
			if nFocusIndex > 0 and !lMenuOpen
				oFocused = ref(aWidgets[nFocusIndex])
				if oFocused.lVisible and oFocused.lEnabled
					oCharEvent = new GUIEvent(GUI_EVT_CHAR)
					oCharEvent.nCharCode = nCharCode
					oFocused.handleEvent(oCharEvent)
				ok
			ok
			nCharCode = GetCharPressed()
		end

		# --- Mouse hover tracking ---
		nMouseX = GetMouseX()
		nMouseY = GetMouseY()
		nNewHover = 0
		nWidgetsLen = len(aWidgets)
		for nWidget = 1 to nWidgetsLen
			oItem = ref(aWidgets[nWidget])
			if oItem.lVisible and oItem.lEnabled and oItem.lFocusable
				if oKernel.pointInRect(nMouseX, nMouseY, oItem.nX, oItem.nY, oItem.nWidth, oItem.nHeight)
					nNewHover = nWidget
				ok
			ok
		next
		for nWidget = 1 to nWidgetsLen
			if aWidgets[nWidget].lFocusable
				aWidgets[nWidget].lHovered = (nWidget = nNewHover)
			ok
		next
		nHoveredIndex = nNewHover

		# --- Mouse click ---
		if IsMouseButtonPressed(MOUSE_LEFT_BUTTON)
			# Check the MenuBar first (handles its own dropdown)
			if oMenuBar != NULL
				if oMenuBar.handleEvent(newMouseEvent(nMouseX, nMouseY))
					return
				ok
			ok

			# FIRST: Check expanded ComboBox dropdown areas (highest priority)
			nBestIndex = 0
			for nWidget = 1 to nWidgetsLen
				oItem = ref(aWidgets[nWidget])
				if classname(oItem) = "guicombobox" and oItem.lExpanded
					if oKernel.pointInRect(nMouseX, nMouseY, oItem.nX, oItem.nY + oItem.nHeight,
					   oItem.nWidth, oItem.dropdownHeight())
						nBestIndex = nWidget
					ok
				ok
			next

			# SECOND: If not clicking a dropdown, find the widget at the click position
			if nBestIndex = 0
				for nWidget = 1 to nWidgetsLen
					oItem = ref(aWidgets[nWidget])
					if oItem.lVisible and oItem.lEnabled and oItem.lFocusable
						if oKernel.pointInRect(nMouseX, nMouseY, oItem.nX, oItem.nY, oItem.nWidth, oItem.nHeight)
							nBestIndex = nWidget
						ok
					ok
				next
			ok

			# Close any OTHER expanded ComboBox
			closeExpandedCombos(nMouseX, nMouseY, nBestIndex)

			if nBestIndex > 0
				setFocusByIndex(nBestIndex)
				aWidgets[nBestIndex].handleEvent(newMouseEvent(nMouseX, nMouseY))
			ok
		ok

		# --- Mouse drag (for sliders) ---
		if IsMouseButtonDown(MOUSE_LEFT_BUTTON) and nFocusIndex > 0
			oFocused = ref(aWidgets[nFocusIndex])
			if ismethod(oFocused, "handledrag") and oFocused.lEnabled
				oFocused.handleDrag(nMouseX, nMouseY)
			ok
		ok

		if IsMouseButtonReleased(MOUSE_LEFT_BUTTON) and nFocusIndex > 0
			oFocused = ref(aWidgets[nFocusIndex])
			if ismethod(oFocused, "handlerelease")
				oFocused.handleRelease()
			ok
		ok

		# --- Mouse wheel ---
		nWheel = GetMouseWheelMove()
		if nWheel != 0
			nTarget = nHoveredIndex
			if nTarget = 0 nTarget = nFocusIndex ok
			if nTarget > 0
				oTarget = ref(aWidgets[nTarget])
				if ismethod(oTarget, "handlewheel") and oTarget.lEnabled
					oTarget.handleWheel(nWheel)
				ok
			ok
		ok

	func newKeyEvent nKeyCode
		oEvent = new GUIEvent(GUI_EVT_KEY)
		oEvent.nKey = nKeyCode
		return oEvent

	func newMouseEvent nPosX, nPosY
		oEvent = new GUIEvent(GUI_EVT_MOUSE)
		oEvent.nMouseX = nPosX
		oEvent.nMouseY = nPosY
		oEvent.nMouseBtn = MOUSE_LEFT_BUTTON
		return oEvent

	func closeExpandedCombos nMouseX, nMouseY, nExceptIndex
		nWidgetsLen = len(aWidgets)
		for nWidget = 1 to nWidgetsLen
			if nWidget = nExceptIndex loop ok
			oItem = ref(aWidgets[nWidget])
			if classname(oItem) = "guicombobox" and oItem.lExpanded
				lInMain = oKernel.pointInRect(nMouseX, nMouseY, oItem.nX, oItem.nY,
						oItem.nWidth, oItem.nHeight)
				lInDrop = oKernel.pointInRect(nMouseX, nMouseY, oItem.nX, oItem.nY + oItem.nHeight,
						oItem.nWidth, oItem.dropdownHeight())
				if !lInMain and !lInDrop
					aWidgets[nWidget].lExpanded = false
				ok
			ok
		next

	func findActiveMenuBar
		# Find a MenuBar widget (there should only be one)
		nWidgetsLen = len(aWidgets)
		for nWidget = 1 to nWidgetsLen
			if classname(aWidgets[nWidget]) = "guimenubar"
				return ref(aWidgets[nWidget])
			ok
		next
		return NULL

	func drawAll
		# Menu bars are drawn LAST so their dropdown menus appear on top
		nWidgetsLen = len(aWidgets)
		for nWidget = 1 to nWidgetsLen
			if aWidgets[nWidget].lVisible and classname(aWidgets[nWidget]) != "guimenubar"
				aWidgets[nWidget].draw()
			ok
		next
		# Expanded ComboBox dropdowns are drawn above the other widgets
		for nWidget = 1 to nWidgetsLen
			oItem = ref(aWidgets[nWidget])
			if classname(oItem) = "guicombobox" and oItem.lExpanded
				oItem.drawDropdown()
			ok
		next
		for nWidget = 1 to nWidgetsLen
			if aWidgets[nWidget].lVisible and classname(aWidgets[nWidget]) = "guimenubar"
				aWidgets[nWidget].draw()
			ok
		next
