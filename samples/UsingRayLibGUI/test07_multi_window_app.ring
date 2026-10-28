/*
**  RayLibGUI Multi-Window Application Demo
**  ================================================
**  Demonstrates multiple movable windows with rich controls,
**  combined with a full menu bar system.
**
**  Controls:
**    F2             - Activate menu bar
**    F5             - Cycle windows
**    TAB            - Cycle focus within active window
**    Click title    - Bring window to front
**    Drag title     - Move window
**    Drag corner    - Resize window
**    Title buttons  - Minimize / Maximize / Close
**    ESC            - Exit
*/

load "raylibgui.ring"

# ============================================
# Global Variables
# ============================================

oAppKernel = null
oAppEventManager = null
oAppMenuBar = null
oWindowManager = null
oStatusLabel = null
lAppExit = false
nQuickWinCount = 0

# Content item indices (set when the windows are created)
aFormItems = []			# Name, Email, Phone, Company, Newsletter, Terms, Notifications
aFormDefaults = []
aSettingsDefaults = []		# [nItem, lChecked]
aEditorLines = []
aStatsItems = []		# [nItem, nBase, cSuffix]
nQuickTextItem = 0
nQuickCheckItem = 0

# ============================================
# Main Program
# ============================================

InitWindow(GUI_SCREEN_W, GUI_SCREEN_H, "RayLibGUI - Multi-Window Application")
ToggleFullScreen()
SetTargetFPS(60)

guiInitColors()

oAppKernel = new GUIKernel()
oAppEventManager = new GUIEventManager(oAppKernel)
oWindowManager = new GUIWindowManager(oAppKernel)

buildApp()

# Main Loop
while !WindowShouldClose() and !lAppExit
	mx = GetMouseX()
	my = GetMouseY()

	# --- Keyboard ---
	keyCode = GetKeyPressed()
	while keyCode != 0
		# Menu bar gets first priority
		if oAppMenuBar.handleKeyboard(keyCode)
			keyCode = GetKeyPressed()
			loop
		ok

		# Then window manager (TAB focus, text editing keys)
		handled = oWindowManager.handleKeyboard(keyCode)

		if !handled
			# F5 = cycle windows
			if keyCode = KEY_F5
				oWindowManager.cycleWindows()
				setStatus("Active: " + getActiveTitle())
			ok
		ok

		keyCode = GetKeyPressed()
	end

	# Typed characters for the window text boxes (not while a menu is open)
	chCode = GetCharPressed()
	while chCode != 0
		if !oAppMenuBar.lMenuOpen
			oWindowManager.handleCharInput(chCode)
		ok
		chCode = GetCharPressed()
	end

	# --- Mouse ---
	if IsMouseButtonPressed(MOUSE_LEFT_BUTTON)
		# Menu bar first
		if !oAppMenuBar.handleMouse(mx, my)
			# Then window manager
			if !oWindowManager.handleMouseDown(mx, my)
				# Fall through to background widgets
				oAppEventManager.processInput()
			ok
		ok
	but IsMouseButtonDown(MOUSE_LEFT_BUTTON)
		oWindowManager.handleMouseDrag(mx, my)
	ok

	if IsMouseButtonReleased(MOUSE_LEFT_BUTTON)
		oWindowManager.handleMouseUp()
	ok

	# --- Draw ---
	BeginDrawing()
		ClearBackground(GUI_COLOR_BG)
		oAppEventManager.drawAll()
		oWindowManager.draw()
		oAppMenuBar.draw()
	EndDrawing()
end

CloseWindow()

# ============================================
# Build Application
# ============================================

func buildApp
	# Menu bar
	buildMenuBar()

	# Background instructions
	lbl = new GUILabel(oAppKernel, 20, 38, 800, 20)
	lbl.setText("F2: Menu | F5: Cycle Windows | TAB: Focus | Drag title to move | Drag corners to resize")
	lbl.nFontSize = 13
	lbl.nTextColor = GUI_COLOR_TEXT_DIM
	oAppEventManager.addWidget(lbl)

	# Status bar
	oStatusLabel = new GUIStatusBar(oAppKernel, 0, GUI_SCREEN_H - 28, GUI_SCREEN_W, 28)
	oStatusLabel.setText("Ready - Multiple windows with different controls. Try the menu bar (F2)!")
	oAppEventManager.addWidget(oStatusLabel)

	# Create all windows with proper sizes
	createUserFormWindow(20, 65, 390, 380)
	createDataBrowserWindow(430, 65, 330, 430)
	createSettingsWindow(30, 340, 390, 330)
	createEditorWindow(440, 330, 350, 310)
	createStatsWindow(780, 65, 240, 370)

# ============================================
# Menu Bar
# ============================================

func buildMenuBar
	oAppMenuBar = new GUIMenuBar(oAppKernel, 0, 0, GUI_SCREEN_W, 28)

	# --- File ---
	oAppMenuBar.createMenu("File")
	oAppMenuBar.addMenuItemWithShortcut(1, "New Window", func {
		createQuickWindow()
	}, "Ctrl+N")

	openIdx = oAppMenuBar.addSubmenu(1, "Open Recent")
	oAppMenuBar.addMenuItem(openIdx, "UserData_2026.db", func { setStatus("Opening UserData_2026.db") })
	oAppMenuBar.addMenuItem(openIdx, "Config_backup.json", func { setStatus("Opening Config_backup.json") })
	oAppMenuBar.addMenuItem(openIdx, "Report_Q1.xlsx", func { setStatus("Opening Report_Q1.xlsx") })
	oAppMenuBar.addMenuSeparator(openIdx)
	oAppMenuBar.addMenuItem(openIdx, "Clear Recent", func { setStatus("Cleared recent files") })

	oAppMenuBar.addMenuSeparator(1)
	oAppMenuBar.addMenuItemWithShortcut(1, "Save All", func { setStatus("All windows saved!") }, "Ctrl+S")

	exportIdx = oAppMenuBar.addSubmenu(1, "Export")
	oAppMenuBar.addMenuItem(exportIdx, "As PDF", func { setStatus("Exporting PDF...") })
	oAppMenuBar.addMenuItem(exportIdx, "As HTML", func { setStatus("Exporting HTML...") })
	oAppMenuBar.addMenuItem(exportIdx, "As CSV", func { setStatus("Exporting CSV...") })

	imgIdx = oAppMenuBar.addSubmenu(exportIdx, "Image Formats")
	oAppMenuBar.addMenuItem(imgIdx, "PNG", func { setStatus("Export PNG") })
	oAppMenuBar.addMenuItem(imgIdx, "JPEG", func { setStatus("Export JPEG") })
	oAppMenuBar.addMenuItem(imgIdx, "SVG", func { setStatus("Export SVG") })

	oAppMenuBar.addMenuSeparator(1)
	oAppMenuBar.addMenuItemWithShortcut(1, "Exit", func { lAppExit = true }, "Alt+F4")

	# --- Edit ---
	oAppMenuBar.createMenu("Edit")
	editIdx = oAppMenuBar.getMenuCount()
	oAppMenuBar.addMenuItemWithShortcut(editIdx, "Undo", func { setStatus("Undo") }, "Ctrl+Z")
	oAppMenuBar.addMenuItemWithShortcut(editIdx, "Redo", func { setStatus("Redo") }, "Ctrl+Y")
	oAppMenuBar.addMenuSeparator(editIdx)
	oAppMenuBar.addMenuItemWithShortcut(editIdx, "Cut", func { setStatus("Cut") }, "Ctrl+X")
	oAppMenuBar.addMenuItemWithShortcut(editIdx, "Copy", func { setStatus("Copy") }, "Ctrl+C")
	oAppMenuBar.addMenuItemWithShortcut(editIdx, "Paste", func { setStatus("Paste") }, "Ctrl+V")
	oAppMenuBar.addMenuSeparator(editIdx)

	findIdx = oAppMenuBar.addSubmenu(editIdx, "Find & Replace")
	oAppMenuBar.addMenuItemWithShortcut(findIdx, "Find...", func { setStatus("Find") }, "Ctrl+F")
	oAppMenuBar.addMenuItemWithShortcut(findIdx, "Replace...", func { setStatus("Replace") }, "Ctrl+H")
	oAppMenuBar.addMenuCheckbox(findIdx, "Case Sensitive", false, func { checkStatus("Case Sensitive") })
	oAppMenuBar.addMenuCheckbox(findIdx, "Use Regex", false, func { checkStatus("Use Regex") })

	oAppMenuBar.addMenuItemWithShortcut(editIdx, "Select All", func { setStatus("Select All") }, "Ctrl+A")

	# --- Window ---
	oAppMenuBar.createMenu("Window")
	winIdx = oAppMenuBar.getMenuCount()
	oAppMenuBar.addMenuItem(winIdx, "User Form", func { showWindow("User Registration") })
	oAppMenuBar.addMenuItem(winIdx, "Data Browser", func { showWindow("Data Browser") })
	oAppMenuBar.addMenuItem(winIdx, "Settings", func { showWindow("Settings") })
	oAppMenuBar.addMenuItem(winIdx, "Editor", func { showWindow("Text Editor") })
	oAppMenuBar.addMenuItem(winIdx, "Statistics", func { showWindow("Statistics") })
	oAppMenuBar.addMenuSeparator(winIdx)

	arrangeIdx = oAppMenuBar.addSubmenu(winIdx, "Arrange")
	oAppMenuBar.addMenuItem(arrangeIdx, "Cascade", func { cascadeWindows() })
	oAppMenuBar.addMenuItem(arrangeIdx, "Tile Horizontal", func { tileWindows(true) })
	oAppMenuBar.addMenuItem(arrangeIdx, "Tile Vertical", func { tileWindows(false) })

	oAppMenuBar.addMenuSeparator(winIdx)
	oAppMenuBar.addMenuItem(winIdx, "Close All", func {
		closeAllWindows()
	})

	# --- View ---
	oAppMenuBar.createMenu("View")
	viewIdx = oAppMenuBar.getMenuCount()
	oAppMenuBar.addMenuCheckbox(viewIdx, "Toolbar", true, func { checkStatus("Toolbar") })
	oAppMenuBar.addMenuCheckbox(viewIdx, "Status Bar", true, func { toggleStatusBar() })
	oAppMenuBar.addMenuSeparator(viewIdx)

	zoomIdx = oAppMenuBar.addSubmenu(viewIdx, "Zoom")
	oAppMenuBar.addMenuItemWithShortcut(zoomIdx, "Zoom In", func { setStatus("Zoom In") }, "Ctrl++")
	oAppMenuBar.addMenuItemWithShortcut(zoomIdx, "Zoom Out", func { setStatus("Zoom Out") }, "Ctrl+-")
	oAppMenuBar.addMenuSeparator(zoomIdx)
	oAppMenuBar.addMenuItem(zoomIdx, "100%", func { setStatus("Zoom: 100%") })
	oAppMenuBar.addMenuItem(zoomIdx, "150%", func { setStatus("Zoom: 150%") })
	oAppMenuBar.addMenuItem(zoomIdx, "200%", func { setStatus("Zoom: 200%") })

	themeIdx = oAppMenuBar.addSubmenu(viewIdx, "Theme")
	oAppMenuBar.addMenuItem(themeIdx, "Dark (Default)", func { setStatus("Theme: Dark") })
	oAppMenuBar.addMenuItem(themeIdx, "Light", func { setStatus("Theme: Light") })
	oAppMenuBar.addMenuItem(themeIdx, "High Contrast", func { setStatus("Theme: High Contrast") })
	oAppMenuBar.addMenuItem(themeIdx, "Solarized", func { setStatus("Theme: Solarized") })

	# --- Help ---
	oAppMenuBar.createMenu("Help")
	helpIdx = oAppMenuBar.getMenuCount()
	oAppMenuBar.addMenuItemWithShortcut(helpIdx, "Documentation", func { setStatus("Opening docs...") }, "F1")
	oAppMenuBar.addMenuItem(helpIdx, "Keyboard Shortcuts", func { setStatus("Showing shortcuts") })
	oAppMenuBar.addMenuSeparator(helpIdx)
	oAppMenuBar.addMenuItem(helpIdx, "Check for Updates", func { setStatus("Checking updates...") })
	oAppMenuBar.addMenuSeparator(helpIdx)
	oAppMenuBar.addMenuItem(helpIdx, "About", func { setStatus("RayLibGUI package for the Ring programming language") })

# ============================================
# Window 1: User Registration Form
# ============================================

func createUserFormWindow px, py, w, h
	win = new GUIMovableWindow(oAppKernel, px, py, w, h, "User Registration")
	win.nMaxBoundsY = 28
	win.nMaxBoundsB = 28
	cw = w - 30

	# Section title
	win.addLabelEx(10, 8, "Personal Information", 16, GUI_COLOR_PRIMARY_LIGHT)

	# Name field
	aFormItems = []
	aFormDefaults = ["Sample User", "user@example.com", "000-000-0000", "Ring Language Team", true, false, true]
	win.addLabel(10, 36, "Full Name:")
	win.addTextBox(100, 32, cw - 100, 26, aFormDefaults[1])
	aFormItems + win.contentCount()

	# Email field
	win.addLabel(10, 68, "Email:")
	win.addTextBox(100, 64, cw - 100, 26, aFormDefaults[2])
	aFormItems + win.contentCount()

	# Phone field
	win.addLabel(10, 100, "Phone:")
	win.addTextBox(100, 96, cw - 100, 26, aFormDefaults[3])
	aFormItems + win.contentCount()

	# Company field
	win.addLabel(10, 132, "Company:")
	win.addTextBox(100, 128, cw - 100, 26, aFormDefaults[4])
	aFormItems + win.contentCount()

	# Section title
	win.addLabelEx(10, 165, "Options", 16, GUI_COLOR_PRIMARY_LIGHT)

	# Checkboxes
	win.addCheckbox(10, 188, "Subscribe to newsletter", aFormDefaults[5])
	aFormItems + win.contentCount()
	win.addCheckbox(10, 212, "Accept terms and conditions", aFormDefaults[6])
	aFormItems + win.contentCount()
	win.addCheckbox(10, 236, "Enable notifications", aFormDefaults[7])
	aFormItems + win.contentCount()

	# Buttons
	win.addButton(10, 272, 100, 30, "Submit", func { submitForm() })
	win.addButton(120, 272, 100, 30, "Reset", func { resetForm() })
	win.addButton(230, 272, 100, 30, "Cancel", func { closeActiveWindow() })

	oWindowManager.addWindow(win)

# ============================================
# Window 2: Data Browser
# ============================================

func createDataBrowserWindow px, py, w, h
	win = new GUIMovableWindow(oAppKernel, px, py, w, h, "Data Browser")
	win.nMaxBoundsY = 28
	win.nMaxBoundsB = 28
	cw = w - 30

	win.addLabelEx(10, 8, "Search & Filter", 16, GUI_COLOR_PRIMARY_LIGHT)

	# Search box
	win.addLabel(10, 34, "Search:")
	win.addTextBox(70, 30, cw - 70, 26, "")

	# Filter checkboxes
	win.addLabelEx(10, 64, "Filters:", 14, GUI_COLOR_TEXT_DIM)
	win.addCheckbox(10, 82, "Active records only", true)
	win.addCheckbox(10, 104, "Include archived", false)
	win.addCheckbox(10, 126, "Show duplicates", false)
	win.addCheckbox(10, 148, "Recent (30 days)", true)

	# Records section
	win.addLabelEx(10, 178, "Records", 16, GUI_COLOR_PRIMARY_LIGHT)

	# Simulated list entries
	entries = [
		["#001", "User 1", "Active"],
		["#002", "User 2", "Active"],
		["#003", "User 3", "Pending"],
		["#004", "User 4", "Active"],
		["#005", "User 5", "Inactive"],
		["#006", "User 6", "Active"]
	]

	rowY = 200
	for i = 1 to len(entries)
		e = entries[i]
		color = GUI_COLOR_TEXT
		if e[3] = "Pending" color = RAYLIBColor(255, 200, 60, 255) ok
		if e[3] = "Inactive" color = GUI_COLOR_TEXT_DIM ok
		win.addLabelEx(10, rowY, e[1] + "  " + e[2], 13, color)
		win.addLabelEx(cw - 60, rowY, e[3], 12, color)
		rowY += 20
	next

	# Action buttons
	win.addButton(10, rowY + 10, 85, 28, "Refresh", func {
		setStatus("Data refreshed!")
	})
	win.addButton(105, rowY + 10, 85, 28, "Export", func {
		setStatus("Exporting data...")
	})
	win.addButton(200, rowY + 10, 85, 28, "Delete", func {
		setStatus("Delete selected")
	})

	oWindowManager.addWindow(win)

# ============================================
# Window 3: Settings
# ============================================

func createSettingsWindow px, py, w, h
	win = new GUIMovableWindow(oAppKernel, px, py, w, h, "Settings")
	win.nMaxBoundsY = 28
	win.nMaxBoundsB = 28
	cw = w - 30
	halfW = cw / 2

	# Left column: Appearance
	win.addLabelEx(10, 8, "Appearance", 16, GUI_COLOR_PRIMARY_LIGHT)
	win.addCheckbox(10, 32, "Dark mode", true)
	win.addCheckbox(10, 54, "Show grid lines", false)
	win.addCheckbox(10, 76, "Compact layout", false)
	win.addCheckbox(10, 98, "Animate transitions", true)

	# Left column: Editor
	win.addLabelEx(10, 128, "Editor", 16, GUI_COLOR_PRIMARY_LIGHT)
	win.addCheckbox(10, 152, "Auto-save (5 min)", true)
	win.addCheckbox(10, 174, "Line numbers", true)
	win.addCheckbox(10, 196, "Word wrap", false)
	win.addCheckbox(10, 218, "Bracket matching", true)

	# Right column: Advanced
	win.addLabelEx(halfW + 10, 8, "Advanced", 16, GUI_COLOR_PRIMARY_LIGHT)
	win.addCheckbox(halfW + 10, 32, "GPU acceleration", true)
	win.addCheckbox(halfW + 10, 54, "Background sync", true)
	win.addCheckbox(halfW + 10, 76, "Error reporting", false)
	win.addCheckbox(halfW + 10, 98, "Debug logging", false)

	# Right column: Privacy
	win.addLabelEx(halfW + 10, 128, "Privacy", 16, GUI_COLOR_PRIMARY_LIGHT)
	win.addCheckbox(halfW + 10, 152, "Cache enabled", true)
	win.addCheckbox(halfW + 10, 174, "Telemetry", false)
	win.addCheckbox(halfW + 10, 196, "Clear on exit", false)
	win.addCheckbox(halfW + 10, 218, "Remember login", true)

	# Buttons at bottom
	# Remember the default value of each checkbox (for the Defaults button)
	aSettingsDefaults = []
	nItemsLen = win.contentCount()
	for nItem = 1 to nItemsLen
		if win.aContentItems[nItem][GUI_ITEM_TYPE] = GUI_CONTENT_CHECKBOX
			aSettingsDefaults + [nItem, win.itemChecked(nItem)]
		ok
	next

	win.addButton(10, 255, 110, 30, "Apply", func { applySettings() })
	win.addButton(130, 255, 110, 30, "Defaults", func { defaultSettings() })

	oWindowManager.addWindow(win)

# ============================================
# Window 4: Text Editor
# ============================================

func createEditorWindow px, py, w, h
	win = new GUIMovableWindow(oAppKernel, px, py, w, h, "Text Editor")
	win.nMaxBoundsY = 28
	win.nMaxBoundsB = 28
	cw = w - 30

	win.addLabelEx(10, 8, "Document", 16, GUI_COLOR_PRIMARY_LIGHT)

	# File info
	win.addLabelEx(10, 32, "File: untitled.ring", 12, GUI_COLOR_TEXT_DIM)
	win.addLabelEx(10, 48, "Status: Modified", 12, RAYLIBColor(255, 200, 60, 255))

	# Multiple text editing fields (simulate lines)
	aEditorLines = []
	win.addTextBox(10, 68, cw, 26, "load " + char(34) + "raylibgui.ring" + char(34))
	aEditorLines + win.contentCount()
	win.addTextBox(10, 100, cw, 26, "oKernel = new GUIKernel()")
	aEditorLines + win.contentCount()
	win.addTextBox(10, 132, cw, 26, "oEventManager = new GUIEventManager(oKernel)")
	aEditorLines + win.contentCount()
	win.addTextBox(10, 164, cw, 26, "")
	aEditorLines + win.contentCount()

	# Editor options
	win.addLabelEx(10, 200, "Options", 14, GUI_COLOR_PRIMARY_LIGHT)
	win.addCheckbox(10, 220, "Read only", false)
	win.addCheckbox(cw/2, 220, "Show whitespace", false)

	# Buttons
	win.addButton(10, 252, 90, 28, "Save", func {
		setStatus("File saved!")
	})
	win.addButton(110, 252, 90, 28, "Run", func {
		setStatus("Running script...")
	})
	win.addButton(210, 252, 90, 28, "Clear", func { clearEditor() })

	oWindowManager.addWindow(win)

# ============================================
# Window 5: Statistics Dashboard
# ============================================

func createStatsWindow px, py, w, h
	win = new GUIMovableWindow(oAppKernel, px, py, w, h, "Statistics")
	win.nMaxBoundsY = 28
	win.nMaxBoundsB = 28
	cw = w - 30

	win.addLabelEx(10, 8, "Dashboard", 16, GUI_COLOR_PRIMARY_LIGHT)

	# Key metrics as label pairs
	stats = [
		["Users:", 1247, ""],
		["Active:", 892, ""],
		["Pending:", 213, ""],
		["Sessions:", 3456, ""],
		["Uptime:", 99, "%"],
		["Errors:", 12, ""],
		["Load:", 45, "%"],
		["Memory:", 2300, " MB"],
		["Disk:", 68, "%"],
		["Network:", 125, " Mbps"]
	]
	aStatsItems = []

	rowY = 36
	for i = 1 to len(stats)
		s = stats[i]
		win.addLabelEx(10, rowY, s[1], 13, GUI_COLOR_TEXT_DIM)

		# Color code based on the value
		valColor = GUI_COLOR_PRIMARY_LIGHT
		if i = 6 valColor = RAYLIBColor(255, 200, 60, 255) ok   # Errors = yellow
		if i = 3 valColor = RAYLIBColor(255, 180, 80, 255) ok    # Pending = orange

		win.addLabelEx(cw - 70, rowY, "" + s[2] + s[3], 14, valColor)
		aStatsItems + [win.contentCount(), s[2], s[3]]
		rowY += 24
	next

	# Buttons
	win.addButton(10, rowY + 10, 95, 28, "Refresh", func { refreshStats() })
	win.addButton(115, rowY + 10, 95, 28, "Export", func {
		setStatus("Exporting stats...")
	})

	oWindowManager.addWindow(win)

# ============================================
# Quick Window (created from menu)
# ============================================

func createQuickWindow
	nQuickWinCount += 1
	px = 100 + nQuickWinCount * 30
	py = 80 + nQuickWinCount * 25
	if px > 700 px = 100 ok
	if py > 500 py = 80 ok

	title = "Window #" + nQuickWinCount

	win = new GUIMovableWindow(oAppKernel, px, py, 280, 200, title)
	win.nMaxBoundsY = 28
	win.nMaxBoundsB = 28
	win.addLabelEx(10, 8, "Quick Window", 16, GUI_COLOR_PRIMARY_LIGHT)
	win.addLabelEx(10, 32, "Created from File > New Window", 12, GUI_COLOR_TEXT_DIM)
	win.addTextBox(10, 60, 240, 26, "Type here...")
	nQuickTextItem = win.contentCount()
	win.addCheckbox(10, 96, "Enable feature", false)
	nQuickCheckItem = win.contentCount()
	win.addButton(10, 130, 80, 28, "OK", func { quickWindowOK() })
	win.addButton(100, 130, 80, 28, "Close", func { closeActiveWindow() })

	oWindowManager.addWindow(win)
	setStatus("Created: " + title)

# ============================================
# Helpers
# ============================================

func setStatus msg
	if oStatusLabel != null
		oStatusLabel.setText(msg)
	ok

func getActiveTitle
	win = oWindowManager.getActiveWindow()
	if win != null
		return win.cTitle
	ok
	return "None"

func closeAllWindows
	while oWindowManager.count() > 0
		oWindowManager.aWindows[1].close()
		oWindowManager.removeWindow(oWindowManager.aWindows[1])
	end
	setStatus("All windows closed")

func onOff lValue
	if lValue return "On" ok
	return "Off"

func checkStatus cName
	# Show the new state of the activated checkbox menu item
	setStatus(cName + ": " + onOff(oAppMenuBar.getLastItem().lChecked))

func toggleStatusBar
	oStatusLabel.lVisible = oAppMenuBar.getLastItem().lChecked
	checkStatus("Status Bar")

func closeActiveWindow
	# Buttons are clicked in the active window
	win = oWindowManager.getActiveWindow()
	if win = null return ok
	cTitle = win.cTitle
	win.close()
	oWindowManager.removeWindow(win)
	setStatus("Closed: " + cTitle)

# ============================================
# Window Menu
# ============================================

func showWindow cTitle
	# Bring the window to the front (create it again if it was closed)
	nWindow = oWindowManager.findWindow(cTitle)
	if nWindow > 0
		oWindowManager.bringToFront(nWindow)
	else
		switch cTitle
		on "User Registration"
			createUserFormWindow(20, 65, 390, 380)
		on "Data Browser"
			createDataBrowserWindow(430, 65, 330, 430)
		on "Settings"
			createSettingsWindow(30, 340, 390, 330)
		on "Text Editor"
			createEditorWindow(440, 330, 350, 310)
		on "Statistics"
			createStatsWindow(780, 65, 240, 370)
		off
	ok
	win = oWindowManager.getActiveWindow()
	if win.lMinimized win.toggleMinimize() ok
	setStatus("Active: " + cTitle)

func restoreWindow nWindow
	# Leave the minimized/maximized state before arranging
	win = oWindowManager.aWindows[nWindow]
	if win.lMinimized win.toggleMinimize() ok
	if win.lMaximized win.toggleMaximize() ok

func cascadeWindows
	nWindowsLen = oWindowManager.count()
	for nWindow = 1 to nWindowsLen
		restoreWindow(nWindow)
		oWindowManager.aWindows[nWindow].nX = 20 + (nWindow - 1) * 30
		oWindowManager.aWindows[nWindow].nY = 60 + (nWindow - 1) * 30
	next
	setStatus("Windows cascaded")

func tileWindows lHorizontal
	# Horizontal: windows stacked from top to bottom; vertical: side by side
	nWindowsLen = oWindowManager.count()
	if nWindowsLen = 0 return ok
	nAreaY = 28
	nAreaW = GUI_SCREEN_W
	nAreaH = GUI_SCREEN_H - 28 - 28
	for nWindow = 1 to nWindowsLen
		restoreWindow(nWindow)
		if lHorizontal
			nTileH = floor(nAreaH / nWindowsLen)
			oWindowManager.aWindows[nWindow].nX = 0
			oWindowManager.aWindows[nWindow].nY = nAreaY + (nWindow - 1) * nTileH
			oWindowManager.aWindows[nWindow].nWidth = nAreaW
			oWindowManager.aWindows[nWindow].nHeight = nTileH
		else
			nTileW = floor(nAreaW / nWindowsLen)
			oWindowManager.aWindows[nWindow].nX = (nWindow - 1) * nTileW
			oWindowManager.aWindows[nWindow].nY = nAreaY
			oWindowManager.aWindows[nWindow].nWidth = nTileW
			oWindowManager.aWindows[nWindow].nHeight = nAreaH
		ok
	next
	if lHorizontal
		setStatus("Windows tiled horizontally")
	else
		setStatus("Windows tiled vertically")
	ok

# ============================================
# Window Buttons
# ============================================

func submitForm
	win = oWindowManager.getActiveWindow()
	if !win.itemChecked(aFormItems[6])
		setStatus("Please accept the terms and conditions first")
		return
	ok
	setStatus("Form submitted: " + win.itemText(aFormItems[1]) + " <" + win.itemText(aFormItems[2]) + ">")

func resetForm
	win = oWindowManager.getActiveWindow()
	for nField = 1 to 4
		win.setItemText(aFormItems[nField], aFormDefaults[nField])
	next
	for nField = 5 to 7
		win.setItemChecked(aFormItems[nField], aFormDefaults[nField])
	next
	setStatus("Form reset")

func applySettings
	win = oWindowManager.getActiveWindow()
	nEnabled = 0
	for aSetting in aSettingsDefaults
		if win.itemChecked(aSetting[1]) nEnabled++ ok
	next
	setStatus("Settings applied: " + nEnabled + " of " + len(aSettingsDefaults) + " options enabled")

func defaultSettings
	win = oWindowManager.getActiveWindow()
	for aSetting in aSettingsDefaults
		win.setItemChecked(aSetting[1], aSetting[2])
	next
	setStatus("Settings reset to defaults")

func clearEditor
	win = oWindowManager.getActiveWindow()
	for nItem in aEditorLines
		win.setItemText(nItem, "")
	next
	setStatus("Editor cleared")

func refreshStats
	# New random values around the original values
	win = oWindowManager.getActiveWindow()
	for aStat in aStatsItems
		nValue = floor(aStat[2] * (90 + random(20)) / 100)
		if aStat[3] = "%" nValue = min(nValue, 100) ok
		win.setItemText(aStat[1], "" + nValue + aStat[3])
	next
	setStatus("Statistics refreshed")

func quickWindowOK
	win = oWindowManager.getActiveWindow()
	setStatus(win.cTitle + ": Text = " + win.itemText(nQuickTextItem) +
		" | Enable feature: " + onOff(win.itemChecked(nQuickCheckItem)))
