# Z-order manager for GUIMovableWindow objects (the last window is on top)

class GUIWindowManager

	oKernel = NULL
	aWindows = []
	nActiveWindowIndex = 0
	lRightToLeft = false

	func init oGUIKernel
		oKernel = ref(oGUIKernel)
		aWindows = []
		return self

	func addWindow oWindow
		deactivateWindow()
		add(aWindows, ref(oWindow))
		if lRightToLeft
			mirrorWindow(len(aWindows))
		ok
		activateWindow(len(aWindows))
		return oWindow

	func setRightToLeft lValue
		# Right-to-left layout for all the windows: mirror their positions on the screen
		# (positions are always given for the left-to-right layout)
		if lValue = lRightToLeft return ok
		lRightToLeft = lValue
		nWindowsLen = len(aWindows)
		for nWindow = 1 to nWindowsLen
			mirrorWindow(nWindow)
		next

	func mirrorWindow nWindow
		oWindow = ref(aWindows[nWindow])
		oWindow.nX = oKernel.nScreenWidth - oWindow.nX - oWindow.nWidth
		oWindow.nSavedX = oKernel.nScreenWidth - oWindow.nSavedX - oWindow.nSavedWidth
		oWindow.setRightToLeft(lRightToLeft)

	func removeWindow oWindow
		nIndex = 0
		nWindowsLen = len(aWindows)
		for nWindow = 1 to nWindowsLen
			if aWindows[nWindow] = oWindow
				nIndex = nWindow
				exit
			ok
		next
		if nIndex = 0 return ok
		del(aWindows, nIndex)
		if nIndex = nActiveWindowIndex
			activateWindow(len(aWindows))
		but nIndex < nActiveWindowIndex
			nActiveWindowIndex -= 1
		ok

	func count
		return len(aWindows)

	func findWindow cTitle
		# Index of the first window with the title (0 if not found)
		nWindowsLen = len(aWindows)
		for nWindow = 1 to nWindowsLen
			if aWindows[nWindow].cTitle = cTitle
				return nWindow
			ok
		next
		return 0

	func deactivateWindow
		if nActiveWindowIndex > 0 and nActiveWindowIndex <= len(aWindows)
			aWindows[nActiveWindowIndex].lIsActive = false
		ok

	func activateWindow nIndex
		nActiveWindowIndex = nIndex
		if nIndex > 0
			aWindows[nIndex].lIsActive = true
		ok

	func bringToFront nIndex
		nWindowsLen = len(aWindows)
		if nIndex < 1 or nIndex >= nWindowsLen return ok
		deactivateWindow()
		oWindow = ref(aWindows[nIndex])
		del(aWindows, nIndex)
		add(aWindows, oWindow)
		activateWindow(nWindowsLen)

	func cycleWindows
		# Move the top window to the bottom
		nWindowsLen = len(aWindows)
		if nWindowsLen < 2 return ok
		deactivateWindow()
		oWindow = ref(aWindows[nWindowsLen])
		del(aWindows, nWindowsLen)
		insert(aWindows, 0, oWindow)
		activateWindow(nWindowsLen)

	func getActiveWindow
		# ref() shares the object (a plain assignment copies it when the list is its only owner)
		if nActiveWindowIndex > 0 and nActiveWindowIndex <= len(aWindows)
			return ref(aWindows[nActiveWindowIndex])
		ok
		return NULL

	func findWindowAt nMouseX, nMouseY
		for nWindow = len(aWindows) to 1 step -1
			if aWindows[nWindow].lVisible and aWindows[nWindow].containsPoint(nMouseX, nMouseY)
				return nWindow
			ok
		next
		return 0

	func handleMouseDown nMouseX, nMouseY
		nWindow = findWindowAt(nMouseX, nMouseY)
		if nWindow = 0 return false ok

		if nWindow != len(aWindows)
			bringToFront(nWindow)
			nWindow = len(aWindows)
		ok
		oWindow = ref(aWindows[nWindow])

		if oWindow.isOnCloseButton(nMouseX, nMouseY)
			oWindow.close()
			removeWindow(oWindow)
			return true
		ok

		if oWindow.isOnMaximizeButton(nMouseX, nMouseY)
			oWindow.toggleMaximize()
			return true
		ok

		if oWindow.isOnMinimizeButton(nMouseX, nMouseY)
			oWindow.toggleMinimize()
			return true
		ok

		nEdge = oWindow.isOnResizeHandle(nMouseX, nMouseY)
		if nEdge > 0
			oWindow.startResize(nEdge, nMouseX, nMouseY)
			return true
		ok

		if oWindow.isOnTitleBar(nMouseX, nMouseY)
			oWindow.startDrag(nMouseX, nMouseY)
			return true
		ok

		# Content click (not when minimized)
		if !oWindow.lMinimized
			oWindow.handleContentClick(nMouseX, nMouseY)
		ok
		return true

	func handleMouseDrag nMouseX, nMouseY
		nWindowsLen = len(aWindows)
		for nWindow = 1 to nWindowsLen
			if aWindows[nWindow].lDragging
				aWindows[nWindow].updateDrag(nMouseX, nMouseY)
				return true
			ok
			if aWindows[nWindow].lResizing
				aWindows[nWindow].updateResize(nMouseX, nMouseY)
				return true
			ok
		next
		return false

	func handleMouseUp
		nWindowsLen = len(aWindows)
		for nWindow = 1 to nWindowsLen
			aWindows[nWindow].stopDrag()
			aWindows[nWindow].stopResize()
		next

	func handleKeyboard nKey
		# Forward keyboard events to the active window
		oWindow = getActiveWindow()
		if oWindow != NULL
			return oWindow.handleKeyboard(nKey)
		ok
		return false

	func handleCharInput nCharCode
		# Forward a character (Unicode codepoint from GetCharPressed()) to the active window
		oWindow = getActiveWindow()
		if oWindow != NULL
			return oWindow.handleCharInput(nCharCode)
		ok
		return false

	func draw
		nWindowsLen = len(aWindows)
		for nWindow = 1 to nWindowsLen
			if aWindows[nWindow].lVisible
				aWindows[nWindow].draw()
			ok
		next
