/*
**  RayLibGUI Movable Windows Demo
**  =====================================
**  Demonstrates draggable, resizable windows with z-order management.
**
**  Controls:
**    Drag title bar    - Move window
**    Click window      - Bring to front
**    Click X button    - Close window
**    Drag edges        - Resize window (if resizable)
**    F1-F4             - Create new windows
**    TAB               - Cycle through windows
*/

load "raylibgui.ring"

# ============================================
# Global Variables
# ============================================

oWindowManager = null
oStatusLabel = null
nWindowCounter = 0

# Content item indices (the same in every window, set by createNewWindow())
nOption1Item = 0
nOption2Item = 0
nTextItem = 0
oAppKernel = null

# ============================================
# Main Program
# ============================================

InitWindow(GUI_SCREEN_W, GUI_SCREEN_H, "RayLibGUI - Movable Windows Demo")
SetTargetFPS(60)

guiInitColors()

oAppKernel = new GUIKernel()
oAppEventManager = new GUIEventManager(oAppKernel)

oWindowManager = new GUIWindowManager(oAppKernel)

buildWindowDemo()

# Main Loop
while !WindowShouldClose()
	mx = GetMouseX()
	my = GetMouseY()

	# Handle keyboard
	keyCode = GetKeyPressed()
	while keyCode != 0
		# Window manager gets first chance at keyboard (TAB for focus, text editing)
		handled = oWindowManager.handleKeyboard(keyCode)

		if !handled
			if keyCode = KEY_F1
				createNoteWindow()
			ok
			if keyCode = KEY_F2
				createNewWindow("Tool Window", 100 + nWindowCounter * 30, 150 + nWindowCounter * 20, 250, 240)
			ok
			if keyCode = KEY_F3
				createNewWindow("Properties", 150 + nWindowCounter * 30, 120 + nWindowCounter * 20, 280, 300)
			ok
			if keyCode = KEY_F4
				createNewWindow("Inspector", 200 + nWindowCounter * 30, 80 + nWindowCounter * 20, 320, 260)
			ok
			if keyCode = KEY_F5
				oWindowManager.cycleWindows()
				oStatusLabel.setText("Switched to: " + getActiveWindowTitle())
			ok
		ok

		keyCode = GetKeyPressed()
	end

	# Typed characters for the window text boxes
	chCode = GetCharPressed()
	while chCode != 0
		oWindowManager.handleCharInput(chCode)
		chCode = GetCharPressed()
	end

	# Handle mouse (windows are above the background widgets)
	lOverWindow = oWindowManager.findWindowAt(mx, my) > 0
	if IsMouseButtonPressed(MOUSE_LEFT_BUTTON) and lOverWindow
		oWindowManager.handleMouseDown(mx, my)
	but IsMouseButtonDown(MOUSE_LEFT_BUTTON)
		oWindowManager.handleMouseDrag(mx, my)
	ok

	if IsMouseButtonReleased(MOUSE_LEFT_BUTTON)
		oWindowManager.handleMouseUp()
	ok

	# Background widgets (buttons hover and clicks) when the mouse isn't over a window
	if !lOverWindow
		oAppEventManager.processInput()
	ok

	# Draw
	BeginDrawing()
		ClearBackground(GUI_COLOR_BG)
		oAppEventManager.drawAll()
		oWindowManager.draw()
	EndDrawing()
end

CloseWindow()

# ============================================
# Build Window Demo Function
# ============================================

func buildWindowDemo
	# Title
	titleLbl = new GUILabel(oAppKernel, 20, 15, 600, 30)
	titleLbl.setText("Movable Windows Demo - Drag, Resize, and Manage Windows")
	titleLbl.nFontSize = 24
	titleLbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	oAppEventManager.addWidget(titleLbl)

	instructionsLbl = new GUILabel(oAppKernel, 20, 48, 900, 20)
	instructionsLbl.setText("F1-F4: Create | F5: Cycle windows | TAB: Cycle focus | Click textbox to type | Min/Max/Close buttons")
	instructionsLbl.nFontSize = 14
	instructionsLbl.nTextColor = GUI_COLOR_TEXT_DIM
	oAppEventManager.addWidget(instructionsLbl)

	# Buttons panel
	btnPanel = new GUIFrame(oAppKernel, 15, GUI_SCREEN_H - 90, 400, 55)
	btnPanel.nBgColor = GUI_COLOR_PANEL
	btnPanel.nCornerRadius = 8
	oAppEventManager.addWidget(btnPanel)

	btnNew = new GUIButton(oAppKernel, 25, GUI_SCREEN_H - 80, 90, 35)
	btnNew.setText("New (F1)")
	btnNew.setOnClick(func {
		createNoteWindow()
	})
	oAppEventManager.addWidget(btnNew)

	btnCycle = new GUIButton(oAppKernel, 125, GUI_SCREEN_H - 80, 100, 35)
	btnCycle.setText("Cycle (F5)")
	btnCycle.setOnClick(func {
		oWindowManager.cycleWindows()
		oStatusLabel.setText("Switched to: " + getActiveWindowTitle())
	})
	oAppEventManager.addWidget(btnCycle)

	btnCloseAll = new GUIButton(oAppKernel, 235, GUI_SCREEN_H - 80, 90, 35)
	btnCloseAll.setText("Close All")
	btnCloseAll.nBtnColor = GUI_COLOR_DANGER
	btnCloseAll.nTextColor = WHITE
	btnCloseAll.setOnClick(func {
		closeAllWindows()
	})
	oAppEventManager.addWidget(btnCloseAll)

	# Status Bar - create BEFORE windows so oStatusLabel is available
	oStatusLabel = new GUIStatusBar(oAppKernel, 0, GUI_SCREEN_H - 28, GUI_SCREEN_W, 28)
	oStatusLabel.setText("Ready - Use F1-F4 to create windows, drag to move, drag corners to resize")
	oAppEventManager.addWidget(oStatusLabel)

	# Create some initial windows AFTER status bar
	createNewWindow("Welcome", 50, 100, 350, 240)
	createNewWindow("Properties", 450, 150, 280, 300)
	createNewWindow("Tools", 300, 350, 250, 240)

func createNewWindow title, px, py, w, h
	nWindowCounter += 1
	fullTitle = title + " #" + nWindowCounter

	# Make window tall enough for all content
	winH = h
	if winH < 240 winH = 240 ok

	win = new GUIMovableWindow(oAppKernel, px, py, w, winH, fullTitle)

	# Add content with relative positions
	win.addLabel(10, 8, "Window #" + nWindowCounter)
	win.addLabelEx(10, 30, "Drag title bar to move", 12, GUI_COLOR_TEXT_DIM)
	win.addLabelEx(10, 48, "Drag corner to resize", 12, GUI_COLOR_TEXT_DIM)
	win.addCheckbox(10, 72, "Option 1", true)
	nOption1Item = win.contentCount()
	win.addCheckbox(10, 95, "Option 2", false)
	nOption2Item = win.contentCount()
	win.addTextBox(10, 125, w - 30, 26, "Sample text")
	nTextItem = win.contentCount()
	win.addButton(10, 160, 80, 28, "OK", func { okClicked() })
	win.addButton(100, 160, 80, 28, "Cancel", func { cancelClicked() })

	oWindowManager.addWindow(win)
	oStatusLabel.setText("Created: " + fullTitle)
	return win

func createNoteWindow
	# Each new window is placed a little lower and to the right of the previous one
	nOffset = nWindowCounter % 10
	createNewWindow("Note Window", 50 + nOffset * 30, 100 + nOffset * 20, 300, 240)

func onOff lValue
	if lValue return "On" ok
	return "Off"

func okClicked
	# The clicked window is the active window
	win = oWindowManager.getActiveWindow()
	if win = null return ok
	oStatusLabel.setText(win.cTitle + ": Text = " + win.itemText(nTextItem) +
		" | Option 1: " + onOff(win.itemChecked(nOption1Item)) +
		" | Option 2: " + onOff(win.itemChecked(nOption2Item)))

func cancelClicked
	win = oWindowManager.getActiveWindow()
	if win = null return ok
	cTitle = win.cTitle
	win.close()
	oWindowManager.removeWindow(win)
	oStatusLabel.setText("Closed: " + cTitle)

func getActiveWindowTitle
	win = oWindowManager.getActiveWindow()
	if win != null
		return win.cTitle
	ok
	return "None"

func closeAllWindows
	while len(oWindowManager.aWindows) > 0
		oWindowManager.aWindows[1].close()
		oWindowManager.removeWindow(oWindowManager.aWindows[1])
	end
	oStatusLabel.setText("All windows closed")
	nWindowCounter = 0
