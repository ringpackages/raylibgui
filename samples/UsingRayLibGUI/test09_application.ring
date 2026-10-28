/*
**  RayLibGUI Application Demo
**  =================================
**  Comprehensive demo combining MenuBar with TabControl containing
**  different widgets in each tab page.
**
**  Controls:
**    F2           - Activate menu bar
**    TAB          - Navigate between widgets
**    ENTER/SPACE  - Activate buttons/checkboxes
**    Arrow Keys   - Navigate lists, spinners, sliders, menus
**    Mouse        - Click any widget to interact
**    ESC          - Exit
*/

load "raylibgui.ring"

# ============================================
# Global Variables
# ============================================

oAppKernel = null
oAppEventManager = null
oAppMenuBar = null
oStatusLabel = null
oTabs = null

# Tab page widget groups (lists of widget indices)
aTabWidgets = [[], [], [], []]   # 4 tabs

# Form tab widgets
oTxtName = null
oTxtEmail = null
oTxtPhone = null
oChkNewsletter = null
oChkTerms = null
oChkUpdates = null
oSpinner1 = null
oSlider1 = null
oProgress1 = null

# Data tab widgets
oGrid = null
oLstCountries = null
oCmbStatus = null
oCmbRegion = null
oCmbSort = null
oChkData1 = null
oChkData2 = null
oChkData3 = null
oBtnDataApply = null
oBtnDataClear = null

# Settings tab widgets
oCmbTheme = null
oCmbLanguage = null
oCmbFontSize = null
oSliderVol = null
oSliderBright = null
oChkAutoSave = null
oChkLineNums = null
oChkWordWrap = null
oChkDarkMode = null
oSpinTabSize = null
oChkMinimap = null
oChkBracket = null
oChkHighlight = null
oChkIndent = null
oChkNotif1 = null
oChkNotif2 = null
oChkNotif3 = null
oChkNotif4 = null
oChkPriv1 = null
oChkPriv2 = null
oChkPriv3 = null
oChkPriv4 = null
oBtnSettApply = null
oBtnSettDefault = null
oBtnSettExport = null
oBtnSettDelete = null

# Form tab widgets (buttons)
oBtnFormSubmit = null
oBtnFormReset = null
oBtnFormCancel = null

# About tab - just labels, stored in pageLabels

nActiveTab = 1

# Application state
lAppExit = false
aFormSnapshot = []		# Initial values of the tab widgets (see snapshotTab())
aDataSnapshot = []
aSettingsSnapshot = []

# ============================================
# Main Program
# ============================================

InitWindow(GUI_SCREEN_W, GUI_SCREEN_H, "RayLibGUI - Application Demo")
SetTargetFPS(60)

guiInitColors()

oAppKernel = new GUIKernel()
oAppEventManager = new GUIEventManager(oAppKernel)

buildApp()

# Main Loop
while !WindowShouldClose() and !lAppExit
	# Let event manager handle ALL input (keyboard, mouse, menubar)
	oAppEventManager.processInput()

	# Check if tab changed
	if oTabs != null
		newTab = oTabs.nActivePageIndex
		if newTab != nActiveTab
			switchTab(nActiveTab, newTab)
			nActiveTab = newTab
		ok
	ok

	# Draw
	BeginDrawing()
		ClearBackground(GUI_COLOR_BG)
		oAppEventManager.drawAll()
	EndDrawing()
end

CloseWindow()

# ============================================
# Switch Tab - Show/Hide Widget Groups
# ============================================

func switchTab oldTab, newTab
	# Hide old tab widgets
	if oldTab >= 1 and oldTab <= len(aTabWidgets)
		for i = 1 to len(aTabWidgets[oldTab])
			idx = aTabWidgets[oldTab][i]
			oAppEventManager.aWidgets[idx].lVisible = false
		next
	ok
	# Show new tab widgets
	if newTab >= 1 and newTab <= len(aTabWidgets)
		for i = 1 to len(aTabWidgets[newTab])
			idx = aTabWidgets[newTab][i]
			oAppEventManager.aWidgets[idx].lVisible = true
		next
	ok
	# Move focus to first focusable widget on new tab
	if newTab >= 1 and newTab <= len(aTabWidgets)
		for i = 1 to len(aTabWidgets[newTab])
			idx = aTabWidgets[newTab][i]
			if oAppEventManager.aWidgets[idx].lFocusable and oAppEventManager.aWidgets[idx].lVisible
				oAppEventManager.setFocusByIndex(idx)
				exit
			ok
		next
	ok
	# Update status
	tabNames = ["Form", "Data", "Settings", "About"]
	if newTab >= 1 and newTab <= len(tabNames)
		oStatusLabel.setText("Switched to: " + tabNames[newTab] + " tab")
	ok

# Register widget in a tab group and return its index
func addToTab tabNum, widget
	oAppEventManager.addWidget(widget)
	idx = len(oAppEventManager.aWidgets)
	add(aTabWidgets[tabNum], idx)
	return idx

# ============================================
# Build Application
# ============================================

func buildApp
	# ---- MENU BAR (added to the event manager so processInput finds it) ----
	buildMenuBar()
	oAppEventManager.addWidget(oAppMenuBar)

	# ---- Build tab content FIRST (they go into the event manager via addToTab) ----
	buildFormTab()
	buildDataTab()
	buildSettingsTab()
	buildAboutTab()

	# Remember the initial values (used by Cancel, Clear All and Reset Defaults)
	aFormSnapshot = snapshotTab(1)
	aDataSnapshot = snapshotTab(2)
	aSettingsSnapshot = snapshotTab(3)

	# ---- TAB CONTROL added AFTER content so tab strip draws on top ----
	oTabs = new GUITabControl(oAppKernel, 15, 32, GUI_SCREEN_W - 30, 32)
	oTabs.aPageLabels = ["", "", "", ""]
	page1 = oTabs.addPage("Form")
	page2 = oTabs.addPage("Data")
	page3 = oTabs.addPage("Settings")
	page4 = oTabs.addPage("About")
	oAppEventManager.addWidget(oTabs)

	# ---- STATUS BAR ----
	oStatusLabel = new GUIStatusBar(oAppKernel, 0, GUI_SCREEN_H - 28, GUI_SCREEN_W, 28)
	oStatusLabel.setText("Ready - Use F2 for menus | TAB to navigate | Click tabs to switch")
	oAppEventManager.addWidget(oStatusLabel)
	oAppEventManager.setStatusBar(oStatusLabel)

	# Hide tabs 2, 3, 4 initially
	for t = 2 to len(aTabWidgets)
		for i = 1 to len(aTabWidgets[t])
			idx = aTabWidgets[t][i]
			oAppEventManager.aWidgets[idx].lVisible = false
		next
	next

# ============================================
# Menu Bar
# ============================================

func buildMenuBar
	oAppMenuBar = new GUIMenuBar(oAppKernel, 0, 0, GUI_SCREEN_W, 28)

	# File Menu
	oAppMenuBar.createMenu("File")
	oAppMenuBar.addMenuItemWithShortcut(1, "New", func { setStatus("New file") }, "Ctrl+N")
	oAppMenuBar.addMenuItemWithShortcut(1, "Open...", func { setStatus("Open dialog") }, "Ctrl+O")

	recentIdx = oAppMenuBar.addSubmenu(1, "Recent Files")
	oAppMenuBar.addMenuItem(recentIdx, "Report_Q4.xlsx", func { setStatus("Opening Report_Q4.xlsx") })
	oAppMenuBar.addMenuItem(recentIdx, "Contacts.csv", func { setStatus("Opening Contacts.csv") })
	oAppMenuBar.addMenuItem(recentIdx, "Notes.txt", func { setStatus("Opening Notes.txt") })
	oAppMenuBar.addMenuSeparator(recentIdx)
	oAppMenuBar.addMenuItem(recentIdx, "Clear Recent", func { setStatus("Cleared recent files") })

	oAppMenuBar.addMenuSeparator(1)
	oAppMenuBar.addMenuItemWithShortcut(1, "Save", func { setStatus("Saved!") }, "Ctrl+S")
	oAppMenuBar.addMenuItem(1, "Save As...", func { setStatus("Save As dialog") })

	exportIdx = oAppMenuBar.addSubmenu(1, "Export")
	oAppMenuBar.addMenuItem(exportIdx, "Export as PDF", func { setStatus("Exporting PDF...") })
	oAppMenuBar.addMenuItem(exportIdx, "Export as HTML", func { setStatus("Exporting HTML...") })
	oAppMenuBar.addMenuItem(exportIdx, "Export as CSV", func { setStatus("Exporting CSV...") })

	imgIdx = oAppMenuBar.addSubmenu(exportIdx, "Image Formats")
	oAppMenuBar.addMenuItem(imgIdx, "PNG", func { setStatus("Export PNG") })
	oAppMenuBar.addMenuItem(imgIdx, "JPEG", func { setStatus("Export JPEG") })
	oAppMenuBar.addMenuItem(imgIdx, "SVG", func { setStatus("Export SVG") })

	advIdx = oAppMenuBar.addSubmenu(imgIdx, "Advanced")
	oAppMenuBar.addMenuItem(advIdx, "TIFF (lossless)", func { setStatus("Export TIFF") })
	oAppMenuBar.addMenuItem(advIdx, "WebP (web)", func { setStatus("Export WebP") })
	oAppMenuBar.addMenuItem(advIdx, "AVIF (modern)", func { setStatus("Export AVIF") })

	oAppMenuBar.addMenuSeparator(1)
	oAppMenuBar.addMenuItemWithShortcut(1, "Exit", func { lAppExit = true }, "Alt+F4")

	# Edit Menu
	oAppMenuBar.createMenu("Edit")
	editIdx = oAppMenuBar.getMenuCount()
	oAppMenuBar.addMenuItemWithShortcut(editIdx, "Undo", func { setStatus("Undo") }, "Ctrl+Z")
	oAppMenuBar.addMenuItemWithShortcut(editIdx, "Redo", func { setStatus("Redo") }, "Ctrl+Y")
	oAppMenuBar.addMenuSeparator(editIdx)
	oAppMenuBar.addMenuItemWithShortcut(editIdx, "Cut", func { setStatus("Cut") }, "Ctrl+X")
	oAppMenuBar.addMenuItemWithShortcut(editIdx, "Copy", func { setStatus("Copy") }, "Ctrl+C")

	pasteIdx = oAppMenuBar.addSubmenu(editIdx, "Paste Special")
	oAppMenuBar.addMenuItemWithShortcut(pasteIdx, "Paste", func { setStatus("Paste") }, "Ctrl+V")
	oAppMenuBar.addMenuItem(pasteIdx, "Paste Plain Text", func { setStatus("Paste plain") })
	oAppMenuBar.addMenuItem(pasteIdx, "Paste as HTML", func { setStatus("Paste HTML") })

	oAppMenuBar.addMenuSeparator(editIdx)

	findIdx = oAppMenuBar.addSubmenu(editIdx, "Find & Replace")
	oAppMenuBar.addMenuItemWithShortcut(findIdx, "Find...", func { setStatus("Find") }, "Ctrl+F")
	oAppMenuBar.addMenuItemWithShortcut(findIdx, "Replace...", func { setStatus("Replace") }, "Ctrl+H")
	oAppMenuBar.addMenuCheckbox(findIdx, "Case Sensitive", false, func { checkStatus("Case Sensitive") })
	oAppMenuBar.addMenuCheckbox(findIdx, "Regex", false, func { checkStatus("Regex") })

	scopeIdx = oAppMenuBar.addSubmenu(findIdx, "Search Scope")
	oAppMenuBar.addMenuItem(scopeIdx, "Current File", func { setStatus("Search: Current File") })
	oAppMenuBar.addMenuItem(scopeIdx, "All Files", func { setStatus("Search: All Files") })

	filterIdx = oAppMenuBar.addSubmenu(scopeIdx, "Filter By")
	oAppMenuBar.addMenuCheckbox(filterIdx, "File Extension", true, func { checkStatus("File Extension") })
	oAppMenuBar.addMenuCheckbox(filterIdx, "Modified Date", false, func { checkStatus("Modified Date") })

	oAppMenuBar.addMenuSeparator(editIdx)
	oAppMenuBar.addMenuItemWithShortcut(editIdx, "Select All", func { setStatus("Select All") }, "Ctrl+A")

	# View Menu
	oAppMenuBar.createMenu("View")
	viewIdx = oAppMenuBar.getMenuCount()
	oAppMenuBar.addMenuCheckbox(viewIdx, "Toolbar", true, func { checkStatus("Toolbar") })
	oAppMenuBar.addMenuCheckbox(viewIdx, "Status Bar", true, func { toggleStatusBar() })
	oAppMenuBar.addMenuCheckbox(viewIdx, "Line Numbers", false, func { checkStatus("Line Numbers") })
	oAppMenuBar.addMenuSeparator(viewIdx)

	zoomIdx = oAppMenuBar.addSubmenu(viewIdx, "Zoom")
	oAppMenuBar.addMenuItemWithShortcut(zoomIdx, "Zoom In", func { setStatus("Zoom In") }, "Ctrl++")
	oAppMenuBar.addMenuItemWithShortcut(zoomIdx, "Zoom Out", func { setStatus("Zoom Out") }, "Ctrl+-")
	oAppMenuBar.addMenuSeparator(zoomIdx)
	oAppMenuBar.addMenuItem(zoomIdx, "100%", func { setStatus("Zoom: 100%") })
	oAppMenuBar.addMenuItem(zoomIdx, "150%", func { setStatus("Zoom: 150%") })
	oAppMenuBar.addMenuItem(zoomIdx, "200%", func { setStatus("Zoom: 200%") })

	layoutIdx = oAppMenuBar.addSubmenu(viewIdx, "Layout")
	oAppMenuBar.addMenuItem(layoutIdx, "Single Column", func { setStatus("Layout: Single") })
	oAppMenuBar.addMenuItem(layoutIdx, "Two Columns", func { setStatus("Layout: Two Col") })

	sideIdx = oAppMenuBar.addSubmenu(layoutIdx, "Sidebar")
	oAppMenuBar.addMenuItem(sideIdx, "Left", func { setStatus("Sidebar: Left") })
	oAppMenuBar.addMenuItem(sideIdx, "Right", func { setStatus("Sidebar: Right") })
	oAppMenuBar.addMenuItem(sideIdx, "Hidden", func { setStatus("Sidebar: Hidden") })

	panelIdx = oAppMenuBar.addSubmenu(sideIdx, "Panels")
	oAppMenuBar.addMenuCheckbox(panelIdx, "Explorer", true, func { checkStatus("Explorer") })
	oAppMenuBar.addMenuCheckbox(panelIdx, "Search", true, func { checkStatus("Search") })
	oAppMenuBar.addMenuCheckbox(panelIdx, "Git", false, func { checkStatus("Git") })
	oAppMenuBar.addMenuCheckbox(panelIdx, "Debug", false, func { checkStatus("Debug") })

	# Help Menu
	oAppMenuBar.createMenu("Help")
	helpIdx = oAppMenuBar.getMenuCount()
	oAppMenuBar.addMenuItemWithShortcut(helpIdx, "Documentation", func { setStatus("Opening docs...") }, "F1")
	oAppMenuBar.addMenuItem(helpIdx, "Keyboard Shortcuts", func { setStatus("Shortcuts") })
	oAppMenuBar.addMenuSeparator(helpIdx)
	oAppMenuBar.addMenuItem(helpIdx, "About", func { setStatus("RayLibGUI package for the Ring programming language") })

# ============================================
# Tab 1: Form
# ============================================

func buildFormTab
	baseY = 78
	tabN = 1

	# -- Left Column: User Information --
	panel1 = new GUIFrame(oAppKernel, 30, baseY + 5, 460, 265)
	panel1.nBgColor = RAYLIBColor(30, 34, 48, 255)
	panel1.nCornerRadius = 6
	addToTab(tabN, panel1)

	lbl = new GUILabel(oAppKernel, 45, baseY + 15, 200, 22)
	lbl.setText("User Information")
	lbl.nFontSize = 18
	lbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	addToTab(tabN, lbl)

	# Name
	lbl = new GUILabel(oAppKernel, 45, baseY + 50, 80, 20)
	lbl.setText("Name:")
	addToTab(tabN, lbl)

	oTxtName = new GUITextBox(oAppKernel, 135, baseY + 46, 230, 28)
	oTxtName.setText("Sample User")
	addToTab(tabN, oTxtName)

	# Email
	lbl = new GUILabel(oAppKernel, 45, baseY + 88, 80, 20)
	lbl.setText("Email:")
	addToTab(tabN, lbl)

	oTxtEmail = new GUITextBox(oAppKernel, 135, baseY + 84, 230, 28)
	oTxtEmail.setText("user@example.com")
	addToTab(tabN, oTxtEmail)

	# Phone
	lbl = new GUILabel(oAppKernel, 45, baseY + 126, 80, 20)
	lbl.setText("Phone:")
	addToTab(tabN, lbl)

	oTxtPhone = new GUITextBox(oAppKernel, 135, baseY + 122, 230, 28)
	oTxtPhone.setText("000-000-0000")
	addToTab(tabN, oTxtPhone)

	# Age spinner
	lbl = new GUILabel(oAppKernel, 45, baseY + 166, 80, 20)
	lbl.setText("Age:")
	addToTab(tabN, lbl)

	oSpinner1 = new GUISpinner(oAppKernel, 135, baseY + 160, 120, 28)
	oSpinner1.setValue(30)
	oSpinner1.nMinValue = 1
	oSpinner1.nMaxValue = 120
	addToTab(tabN, oSpinner1)

	# Satisfaction slider
	lbl = new GUILabel(oAppKernel, 45, baseY + 204, 80, 20)
	lbl.setText("Rating:")
	addToTab(tabN, lbl)

	oSlider1 = new GUISlider(oAppKernel, 135, baseY + 200, 200, 24)
	oSlider1.setValue(75)
	addToTab(tabN, oSlider1)

	lbl = new GUILabel(oAppKernel, 345, baseY + 204, 60, 20)
	lbl.setText("75%")
	lbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	addToTab(tabN, lbl)

	# -- Right Column: Options & Progress --
	panel2 = new GUIFrame(oAppKernel, 510, baseY + 5, 480, 265)
	panel2.nBgColor = RAYLIBColor(30, 34, 48, 255)
	panel2.nCornerRadius = 6
	addToTab(tabN, panel2)

	lbl = new GUILabel(oAppKernel, 525, baseY + 15, 200, 22)
	lbl.setText("Preferences")
	lbl.nFontSize = 18
	lbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	addToTab(tabN, lbl)

	oChkNewsletter = new GUICheckBox(oAppKernel, 525, baseY + 50, 220, 24)
	oChkNewsletter.setText("Subscribe to newsletter")
	oChkNewsletter.lChecked = true
	addToTab(tabN, oChkNewsletter)

	oChkTerms = new GUICheckBox(oAppKernel, 525, baseY + 80, 220, 24)
	oChkTerms.setText("Accept terms and conditions")
	addToTab(tabN, oChkTerms)

	oChkUpdates = new GUICheckBox(oAppKernel, 525, baseY + 110, 220, 24)
	oChkUpdates.setText("Enable auto-updates")
	oChkUpdates.lChecked = true
	addToTab(tabN, oChkUpdates)

	# Progress
	lbl = new GUILabel(oAppKernel, 525, baseY + 155, 120, 20)
	lbl.setText("Profile Complete:")
	addToTab(tabN, lbl)

	oProgress1 = new GUIProgressBar(oAppKernel, 525, baseY + 178, 260, 20)
	oProgress1.setValue(68)
	addToTab(tabN, oProgress1)

	# Action buttons
	oBtnFormSubmit = new GUIButton(oAppKernel, 525, baseY + 220, 100, 34)
	oBtnFormSubmit.setText("Submit")
	oBtnFormSubmit.nBtnColor = GUI_COLOR_PRIMARY
	oBtnFormSubmit.nBtnHoverColor = GUI_COLOR_PRIMARY_LIGHT
	oBtnFormSubmit.nBtnPressColor = GUI_COLOR_PRIMARY_DARK
	oBtnFormSubmit.nTextColor = WHITE
	oBtnFormSubmit.cOnClick = func { submitForm() }
	addToTab(tabN, oBtnFormSubmit)

	oBtnFormReset = new GUIButton(oAppKernel, 635, baseY + 220, 100, 34)
	oBtnFormReset.setText("Reset")
	oBtnFormReset.cOnClick = func {
		oTxtName.setText("")
		oTxtEmail.setText("")
		oTxtPhone.setText("")
		oSpinner1.setValue(30)
		oSlider1.setValue(50)
		oProgress1.setValue(0)
		oChkNewsletter.lChecked = false
		oChkTerms.lChecked = false
		oChkUpdates.lChecked = false
		oStatusLabel.setText("Form reset!")
	}
	addToTab(tabN, oBtnFormReset)

	oBtnFormCancel = new GUIButton(oAppKernel, 745, baseY + 220, 100, 34)
	oBtnFormCancel.setText("Cancel")
	oBtnFormCancel.nBtnColor = GUI_COLOR_DANGER
	oBtnFormCancel.nBtnHoverColor = RAYLIBColor(240, 90, 90, 255)
	oBtnFormCancel.nBtnPressColor = RAYLIBColor(180, 50, 50, 255)
	oBtnFormCancel.nTextColor = WHITE
	oBtnFormCancel.cOnClick = func {
		restoreTab(1, aFormSnapshot)
		oStatusLabel.setText("Changes cancelled - the form values are restored")
	}
	addToTab(tabN, oBtnFormCancel)

	# -- Bottom: Grid --
	panel3 = new GUIFrame(oAppKernel, 30, baseY + 282, 960, 155)
	panel3.nBgColor = RAYLIBColor(30, 34, 48, 255)
	panel3.nCornerRadius = 6
	addToTab(tabN, panel3)

	lbl = new GUILabel(oAppKernel, 45, baseY + 290, 200, 22)
	lbl.setText("Recent Registrations")
	lbl.nFontSize = 16
	lbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	addToTab(tabN, lbl)

	oGrid = new GUIGrid(oAppKernel, 45, baseY + 315, 930, 110)
	oGrid.lEditable = true
	oGrid.lShowRowNumbers = true
	oGrid.nRowNumWidth = 36
	oGrid.addColumn("ID", 55)
	oGrid.addColumn("Name", 160)
	oGrid.addColumn("Email", 220)
	oGrid.addColumn("Phone", 140)
	oGrid.addColumn("Age", 50)
	oGrid.addColumn("Status", 90)
	oGrid.addRow(["001", "User 1", "user1@example.com", "000-000-0001", "21", "Active"])
	oGrid.addRow(["002", "User 2", "user2@example.com", "000-000-0002", "22", "Active"])
	oGrid.addRow(["003", "User 3", "user3@example.com", "000-000-0003", "23", "Pending"])
	oGrid.addRow(["004", "User 4", "user4@example.com", "000-000-0004", "24", "Active"])
	addToTab(tabN, oGrid)

# ============================================
# Tab 2: Data
# ============================================

func buildDataTab
	baseY = 78
	tabN = 2

	# -- Left: Country List --
	panel1 = new GUIFrame(oAppKernel, 30, baseY + 5, 300, 430)
	panel1.nBgColor = RAYLIBColor(30, 34, 48, 255)
	panel1.nCornerRadius = 6
	addToTab(tabN, panel1)

	lbl = new GUILabel(oAppKernel, 45, baseY + 15, 200, 22)
	lbl.setText("Countries")
	lbl.nFontSize = 18
	lbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	addToTab(tabN, lbl)

	oLstCountries = new GUIListBox(oAppKernel, 45, baseY + 45, 270, 370)
	countries = ["Saudi Arabia", "United Arab Emirates", "United States", "United Kingdom",
				 "Canada", "Australia", "Germany", "France", "Japan", "Brazil",
				 "South Korea", "India", "China", "Russia", "Spain",
				 "Italy", "Netherlands", "Switzerland", "Sweden", "Norway"]
	for c in countries
		oLstCountries.addItem(c)
	next
	oLstCountries.nSelectedIndex = 1
	addToTab(tabN, oLstCountries)

	# -- Middle: Filters --
	panel2 = new GUIFrame(oAppKernel, 345, baseY + 5, 290, 430)
	panel2.nBgColor = RAYLIBColor(30, 34, 48, 255)
	panel2.nCornerRadius = 6
	addToTab(tabN, panel2)

	lbl = new GUILabel(oAppKernel, 360, baseY + 15, 200, 22)
	lbl.setText("Filters")
	lbl.nFontSize = 18
	lbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	addToTab(tabN, lbl)

	lbl = new GUILabel(oAppKernel, 360, baseY + 50, 80, 20)
	lbl.setText("Status:")
	addToTab(tabN, lbl)

	oCmbStatus = new GUIComboBox(oAppKernel, 360, baseY + 72, 255, 28)
	oCmbStatus.addItem("All")
	oCmbStatus.addItem("Active")
	oCmbStatus.addItem("Pending")
	oCmbStatus.addItem("Inactive")
	oCmbStatus.addItem("Archived")
	addToTab(tabN, oCmbStatus)

	lbl = new GUILabel(oAppKernel, 360, baseY + 115, 80, 20)
	lbl.setText("Region:")
	addToTab(tabN, lbl)

	oCmbRegion = new GUIComboBox(oAppKernel, 360, baseY + 137, 255, 28)
	oCmbRegion.addItem("All Regions")
	oCmbRegion.addItem("Middle East")
	oCmbRegion.addItem("Europe")
	oCmbRegion.addItem("North America")
	oCmbRegion.addItem("Asia Pacific")
	oCmbRegion.addItem("South America")
	oCmbRegion.addItem("Africa")
	addToTab(tabN, oCmbRegion)

	lbl = new GUILabel(oAppKernel, 360, baseY + 180, 80, 20)
	lbl.setText("Sort By:")
	addToTab(tabN, lbl)

	oCmbSort = new GUIComboBox(oAppKernel, 360, baseY + 202, 255, 28)
	oCmbSort.addItem("Name (A-Z)")
	oCmbSort.addItem("Name (Z-A)")
	oCmbSort.addItem("Date Added")
	oCmbSort.addItem("Status")
	oCmbSort.addItem("Country")
	addToTab(tabN, oCmbSort)

	# Checkboxes
	oChkData1 = new GUICheckBox(oAppKernel, 360, baseY + 252, 250, 24)
	oChkData1.setText("Show inactive records")
	addToTab(tabN, oChkData1)

	oChkData2 = new GUICheckBox(oAppKernel, 360, baseY + 282, 250, 24)
	oChkData2.setText("Include archived data")
	addToTab(tabN, oChkData2)

	oChkData3 = new GUICheckBox(oAppKernel, 360, baseY + 312, 250, 24)
	oChkData3.setText("Show duplicates")
	addToTab(tabN, oChkData3)

	# Buttons
	oBtnDataApply = new GUIButton(oAppKernel, 360, baseY + 360, 120, 34)
	oBtnDataApply.setText("Apply Filter")
	oBtnDataApply.nBtnColor = GUI_COLOR_PRIMARY
	oBtnDataApply.nBtnHoverColor = GUI_COLOR_PRIMARY_LIGHT
	oBtnDataApply.nTextColor = WHITE
	oBtnDataApply.cOnClick = func {
		oStatusLabel.setText("Filter applied: Status = " + oCmbStatus.getSelected() +
			" | Region = " + oCmbRegion.getSelected() + " | Sort by " + oCmbSort.getSelected())
	}
	addToTab(tabN, oBtnDataApply)

	oBtnDataClear = new GUIButton(oAppKernel, 490, baseY + 360, 120, 34)
	oBtnDataClear.setText("Clear All")
	oBtnDataClear.cOnClick = func {
		restoreTab(2, aDataSnapshot)
		oStatusLabel.setText("Filters cleared")
	}
	addToTab(tabN, oBtnDataClear)

	# -- Right: Data Grid --
	panel3 = new GUIFrame(oAppKernel, 650, baseY + 5, 340, 430)
	panel3.nBgColor = RAYLIBColor(30, 34, 48, 255)
	panel3.nCornerRadius = 6
	addToTab(tabN, panel3)

	lbl = new GUILabel(oAppKernel, 665, baseY + 15, 200, 22)
	lbl.setText("Statistics")
	lbl.nFontSize = 18
	lbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	addToTab(tabN, lbl)

	# Stats display
	statItems = [
		["Total Records:", "1,247"],
		["Active:", "892"],
		["Pending:", "213"],
		["Inactive:", "142"],
		["Countries:", "45"],
		["Last Updated:", "2026-02-03"]
	]

	statY = baseY + 50
	for i = 1 to len(statItems)
		lbl = new GUILabel(oAppKernel, 665, statY, 140, 20)
		lbl.setText(statItems[i][1])
		lbl.nTextColor = GUI_COLOR_TEXT_DIM
		addToTab(tabN, lbl)

		lbl2 = new GUILabel(oAppKernel, 820, statY, 140, 20)
		lbl2.setText(statItems[i][2])
		lbl2.nTextColor = GUI_COLOR_PRIMARY_LIGHT
		lbl2.nFontSize = 16
		addToTab(tabN, lbl2)

		statY += 32
	next

	# Progress bars for visual stats
	lbl = new GUILabel(oAppKernel, 665, baseY + 260, 140, 20)
	lbl.setText("Active Rate:")
	lbl.nTextColor = GUI_COLOR_TEXT_DIM
	addToTab(tabN, lbl)

	pb1 = new GUIProgressBar(oAppKernel, 665, baseY + 282, 300, 18)
	pb1.setValue(71)
	addToTab(tabN, pb1)

	lbl = new GUILabel(oAppKernel, 665, baseY + 312, 140, 20)
	lbl.setText("Completion:")
	lbl.nTextColor = GUI_COLOR_TEXT_DIM
	addToTab(tabN, lbl)

	pb2 = new GUIProgressBar(oAppKernel, 665, baseY + 334, 300, 18)
	pb2.setValue(85)
	addToTab(tabN, pb2)

	lbl = new GUILabel(oAppKernel, 665, baseY + 364, 140, 20)
	lbl.setText("Storage Used:")
	lbl.nTextColor = GUI_COLOR_TEXT_DIM
	addToTab(tabN, lbl)

	pb3 = new GUIProgressBar(oAppKernel, 665, baseY + 386, 300, 18)
	pb3.setValue(42)
	addToTab(tabN, pb3)

# ============================================
# Tab 3: Settings
# ============================================

func buildSettingsTab
	baseY = 78
	tabN = 3

	# -- Left: Appearance --
	panel1 = new GUIFrame(oAppKernel, 30, baseY + 5, 305, 430)
	panel1.nBgColor = RAYLIBColor(30, 34, 48, 255)
	panel1.nCornerRadius = 6
	addToTab(tabN, panel1)

	lbl = new GUILabel(oAppKernel, 45, baseY + 15, 200, 22)
	lbl.setText("Appearance")
	lbl.nFontSize = 18
	lbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	addToTab(tabN, lbl)

	lbl = new GUILabel(oAppKernel, 45, baseY + 50, 80, 20)
	lbl.setText("Theme:")
	addToTab(tabN, lbl)

	oCmbTheme = new GUIComboBox(oAppKernel, 45, baseY + 72, 270, 28)
	oCmbTheme.addItem("Dark (Default)")
	oCmbTheme.addItem("Light")
	oCmbTheme.addItem("High Contrast")
	oCmbTheme.addItem("Solarized")
	oCmbTheme.addItem("Nord")
	addToTab(tabN, oCmbTheme)

	lbl = new GUILabel(oAppKernel, 45, baseY + 115, 80, 20)
	lbl.setText("Language:")
	addToTab(tabN, lbl)

	oCmbLanguage = new GUIComboBox(oAppKernel, 45, baseY + 137, 270, 28)
	oCmbLanguage.addItem("English")
	oCmbLanguage.addItem("Arabic")
	oCmbLanguage.addItem("Spanish")
	oCmbLanguage.addItem("French")
	oCmbLanguage.addItem("German")
	oCmbLanguage.addItem("Chinese")
	oCmbLanguage.addItem("Japanese")
	addToTab(tabN, oCmbLanguage)

	lbl = new GUILabel(oAppKernel, 45, baseY + 180, 80, 20)
	lbl.setText("Font Size:")
	addToTab(tabN, lbl)

	oCmbFontSize = new GUIComboBox(oAppKernel, 45, baseY + 202, 270, 28)
	oCmbFontSize.addItem("Small (12px)")
	oCmbFontSize.addItem("Medium (14px)")
	oCmbFontSize.addItem("Large (16px)")
	oCmbFontSize.addItem("Extra Large (18px)")
	addToTab(tabN, oCmbFontSize)

	lbl = new GUILabel(oAppKernel, 45, baseY + 248, 120, 20)
	lbl.setText("Brightness:")
	addToTab(tabN, lbl)

	oSliderBright = new GUISlider(oAppKernel, 45, baseY + 270, 200, 24)
	oSliderBright.setValue(80)
	addToTab(tabN, oSliderBright)

	lbl = new GUILabel(oAppKernel, 255, baseY + 248, 40, 20)
	lbl.setText("80%")
	lbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	addToTab(tabN, lbl)

	lbl = new GUILabel(oAppKernel, 45, baseY + 310, 120, 20)
	lbl.setText("Volume:")
	addToTab(tabN, lbl)

	oSliderVol = new GUISlider(oAppKernel, 45, baseY + 332, 200, 24)
	oSliderVol.setValue(60)
	addToTab(tabN, oSliderVol)

	lbl = new GUILabel(oAppKernel, 255, baseY + 310, 40, 20)
	lbl.setText("60%")
	lbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	addToTab(tabN, lbl)

	# Apply/Reset buttons
	oBtnSettApply = new GUIButton(oAppKernel, 45, baseY + 385, 130, 34)
	oBtnSettApply.setText("Apply Settings")
	oBtnSettApply.nBtnColor = GUI_COLOR_PRIMARY
	oBtnSettApply.nBtnHoverColor = GUI_COLOR_PRIMARY_LIGHT
	oBtnSettApply.nTextColor = WHITE
	oBtnSettApply.cOnClick = func {
		oStatusLabel.setText("Settings applied: Theme = " + oCmbTheme.getSelected() +
			" | Language = " + oCmbLanguage.getSelected() + " | Font size = " + oCmbFontSize.getSelected())
	}
	addToTab(tabN, oBtnSettApply)

	oBtnSettDefault = new GUIButton(oAppKernel, 185, baseY + 385, 130, 34)
	oBtnSettDefault.setText("Reset Defaults")
	oBtnSettDefault.cOnClick = func {
		restoreTab(3, aSettingsSnapshot)
		oStatusLabel.setText("Settings reset to defaults")
	}
	addToTab(tabN, oBtnSettDefault)

	# -- Middle: Editor Settings --
	panel2 = new GUIFrame(oAppKernel, 350, baseY + 5, 305, 430)
	panel2.nBgColor = RAYLIBColor(30, 34, 48, 255)
	panel2.nCornerRadius = 6
	addToTab(tabN, panel2)

	lbl = new GUILabel(oAppKernel, 365, baseY + 15, 200, 22)
	lbl.setText("Editor")
	lbl.nFontSize = 18
	lbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	addToTab(tabN, lbl)

	oChkAutoSave = new GUICheckBox(oAppKernel, 365, baseY + 50, 270, 24)
	oChkAutoSave.setText("Auto-save files")
	oChkAutoSave.lChecked = true
	addToTab(tabN, oChkAutoSave)

	oChkLineNums = new GUICheckBox(oAppKernel, 365, baseY + 82, 270, 24)
	oChkLineNums.setText("Show line numbers")
	oChkLineNums.lChecked = true
	addToTab(tabN, oChkLineNums)

	oChkWordWrap = new GUICheckBox(oAppKernel, 365, baseY + 114, 270, 24)
	oChkWordWrap.setText("Enable word wrap")
	addToTab(tabN, oChkWordWrap)

	oChkDarkMode = new GUICheckBox(oAppKernel, 365, baseY + 146, 270, 24)
	oChkDarkMode.setText("Dark mode for editor")
	oChkDarkMode.lChecked = true
	addToTab(tabN, oChkDarkMode)

	oChkMinimap = new GUICheckBox(oAppKernel, 365, baseY + 178, 270, 24)
	oChkMinimap.setText("Show minimap")
	addToTab(tabN, oChkMinimap)

	oChkBracket = new GUICheckBox(oAppKernel, 365, baseY + 210, 270, 24)
	oChkBracket.setText("Bracket matching")
	oChkBracket.lChecked = true
	addToTab(tabN, oChkBracket)

	oChkHighlight = new GUICheckBox(oAppKernel, 365, baseY + 242, 270, 24)
	oChkHighlight.setText("Syntax highlighting")
	oChkHighlight.lChecked = true
	addToTab(tabN, oChkHighlight)

	oChkIndent = new GUICheckBox(oAppKernel, 365, baseY + 274, 270, 24)
	oChkIndent.setText("Auto-indent")
	oChkIndent.lChecked = true
	addToTab(tabN, oChkIndent)

	lbl = new GUILabel(oAppKernel, 365, baseY + 318, 80, 20)
	lbl.setText("Tab Size:")
	addToTab(tabN, lbl)

	oSpinTabSize = new GUISpinner(oAppKernel, 455, baseY + 314, 120, 28)
	oSpinTabSize.setValue(4)
	oSpinTabSize.nMinValue = 1
	oSpinTabSize.nMaxValue = 8
	addToTab(tabN, oSpinTabSize)

	# -- Right: Notifications & Privacy --
	panel3 = new GUIFrame(oAppKernel, 670, baseY + 5, 320, 430)
	panel3.nBgColor = RAYLIBColor(30, 34, 48, 255)
	panel3.nCornerRadius = 6
	addToTab(tabN, panel3)

	lbl = new GUILabel(oAppKernel, 685, baseY + 15, 200, 22)
	lbl.setText("Notifications")
	lbl.nFontSize = 18
	lbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	addToTab(tabN, lbl)

	oChkNotif1 = new GUICheckBox(oAppKernel, 685, baseY + 50, 280, 24)
	oChkNotif1.setText("Email notifications")
	oChkNotif1.lChecked = true
	addToTab(tabN, oChkNotif1)

	oChkNotif2 = new GUICheckBox(oAppKernel, 685, baseY + 82, 280, 24)
	oChkNotif2.setText("Push notifications")
	oChkNotif2.lChecked = true
	addToTab(tabN, oChkNotif2)

	oChkNotif3 = new GUICheckBox(oAppKernel, 685, baseY + 114, 280, 24)
	oChkNotif3.setText("Sound alerts")
	addToTab(tabN, oChkNotif3)

	oChkNotif4 = new GUICheckBox(oAppKernel, 685, baseY + 146, 280, 24)
	oChkNotif4.setText("Desktop notifications")
	oChkNotif4.lChecked = true
	addToTab(tabN, oChkNotif4)

	# Privacy section
	lbl = new GUILabel(oAppKernel, 685, baseY + 195, 200, 22)
	lbl.setText("Privacy")
	lbl.nFontSize = 18
	lbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	addToTab(tabN, lbl)

	oChkPriv1 = new GUICheckBox(oAppKernel, 685, baseY + 225, 280, 24)
	oChkPriv1.setText("Share usage analytics")
	addToTab(tabN, oChkPriv1)

	oChkPriv2 = new GUICheckBox(oAppKernel, 685, baseY + 257, 280, 24)
	oChkPriv2.setText("Remember login")
	oChkPriv2.lChecked = true
	addToTab(tabN, oChkPriv2)

	oChkPriv3 = new GUICheckBox(oAppKernel, 685, baseY + 289, 280, 24)
	oChkPriv3.setText("Clear cache on exit")
	addToTab(tabN, oChkPriv3)

	oChkPriv4 = new GUICheckBox(oAppKernel, 685, baseY + 321, 280, 24)
	oChkPriv4.setText("Two-factor authentication")
	oChkPriv4.lChecked = true
	addToTab(tabN, oChkPriv4)

	oBtnSettExport = new GUIButton(oAppKernel, 685, baseY + 370, 140, 34)
	oBtnSettExport.setText("Export Data")
	oBtnSettExport.cOnClick = func {
		oStatusLabel.setText("Data exported!")
	}
	addToTab(tabN, oBtnSettExport)

	oBtnSettDelete = new GUIButton(oAppKernel, 835, baseY + 370, 140, 34)
	oBtnSettDelete.setText("Delete Account")
	oBtnSettDelete.nBtnColor = GUI_COLOR_DANGER
	oBtnSettDelete.nBtnHoverColor = RAYLIBColor(240, 90, 90, 255)
	oBtnSettDelete.nTextColor = WHITE
	oBtnSettDelete.cOnClick = func {
		oStatusLabel.setText("Account deletion requested")
	}
	addToTab(tabN, oBtnSettDelete)

# ============================================
# Tab 4: About
# ============================================

func buildAboutTab
	baseY = 78
	tabN = 4

	# Main about panel
	panel1 = new GUIFrame(oAppKernel, 30, baseY + 5, 960, 430)
	panel1.nBgColor = RAYLIBColor(30, 34, 48, 255)
	panel1.nCornerRadius = 6
	addToTab(tabN, panel1)

	lbl = new GUILabel(oAppKernel, 60, baseY + 25, 500, 30)
	lbl.setText("RayLibGUI")
	lbl.nFontSize = 28
	lbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	addToTab(tabN, lbl)

	lbl = new GUILabel(oAppKernel, 60, baseY + 60, 400, 22)
	lbl.setText("Version 1.0 - Built with Ring Language + RayLib")
	lbl.nFontSize = 16
	lbl.nTextColor = GUI_COLOR_TEXT_DIM
	addToTab(tabN, lbl)

	# Feature list
	features = [
		"Comprehensive widget library: Buttons, TextBoxes, CheckBoxes, ListBoxes,",
		"ComboBoxes, Spinners, Sliders, ProgressBars, Grids, and TabControls.",
		"",
		"Advanced menu system with 4-level nested submenus, keyboard navigation,",
		"checkable items, shortcuts display, and mouse hover tracking.",
		"",
		"Movable window system with drag, resize, minimize, maximize, and z-order",
		"management. Window content supports buttons, checkboxes, and textboxes.",
		"",
		"Tree view widget with expandable nodes, keyboard navigation, and",
		"hierarchical data display.",
		"",
		"Full keyboard support: TAB navigation, arrow keys, ENTER/SPACE activation,",
		"text editing with cursor positioning, and CAPS LOCK support.",
		"",
		"Event-driven architecture inspired by the Ring TUI Library, with index-based",
		"object management designed for Ring's copy-by-value semantics."
	]

	textY = baseY + 100
	for i = 1 to len(features)
		if len(features[i]) > 0
			lbl = new GUILabel(oAppKernel, 60, textY, 880, 18)
			lbl.setText(features[i])
			lbl.nFontSize = 14
			lbl.nTextColor = GUI_COLOR_TEXT
			addToTab(tabN, lbl)
		ok
		textY += 20
	next

	# Credits
	lbl = new GUILabel(oAppKernel, 60, baseY + 365, 400, 22)
	lbl.setText("Created using Prompt-Driven Development with Claude")
	lbl.nFontSize = 16
	lbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	addToTab(tabN, lbl)

	lbl = new GUILabel(oAppKernel, 60, baseY + 390, 400, 18)
	lbl.setText("Ring Programming Language - ring-lang.net")
	lbl.nFontSize = 14
	lbl.nTextColor = GUI_COLOR_TEXT_DIM
	addToTab(tabN, lbl)

# ============================================
# Helper
# ============================================

func setStatus msg
	if oStatusLabel != null
		oStatusLabel.setText(msg)
	ok

func onOff lValue
	if lValue return "On" ok
	return "Off"

func checkStatus cName
	# Show the new state of the activated checkbox menu item
	setStatus(cName + ": " + onOff(oAppMenuBar.getLastItem().lChecked))

func toggleStatusBar
	oStatusLabel.lVisible = oAppMenuBar.getLastItem().lChecked
	checkStatus("Status Bar")

# ============================================
# Form Actions
# ============================================

func submitForm
	if trim(oTxtName.cText) = ""
		setStatus("Please enter the name first")
		return
	ok
	if !oChkTerms.lChecked
		setStatus("Please accept the terms and conditions first")
		return
	ok
	# Add the registration to the grid
	cID = "" + (oGrid.rowCount() + 1)
	while len(cID) < 3 cID = "0" + cID end
	oGrid.addRow([cID, oTxtName.cText, oTxtEmail.cText, oTxtPhone.cText, "" + oSpinner1.value(), "Pending"])
	oGrid.selectCell(oGrid.rowCount(), 2)
	setStatus("Submitted: " + oTxtName.cText + " (added to Recent Registrations as row " + oGrid.rowCount() + ")")

# ============================================
# Tab Values (Save/Restore)
# ============================================

func snapshotTab nTab
	# Return [nWidgetIndex, value] for the input widgets of a tab
	aSnapshot = []
	for nIndex in aTabWidgets[nTab]
		oWidget = oAppEventManager.aWidgets[nIndex]
		switch classname(oWidget)
		on "guitextbox"
			aSnapshot + [nIndex, oWidget.cText]
		on "guicheckbox"
			aSnapshot + [nIndex, oWidget.lChecked]
		on "guicombobox"
			aSnapshot + [nIndex, oWidget.nSelectedIndex]
		on "guilistbox"
			aSnapshot + [nIndex, oWidget.nSelectedIndex]
		on "guispinner"
			aSnapshot + [nIndex, oWidget.nValue]
		on "guislider"
			aSnapshot + [nIndex, oWidget.nValue]
		off
	next
	return aSnapshot

func restoreTab nTab, aSnapshot
	for aItem in aSnapshot
		oWidget = oAppEventManager.aWidgets[aItem[1]]
		switch classname(oWidget)
		on "guitextbox"
			oWidget.setText(aItem[2])
		on "guicheckbox"
			oWidget.lChecked = aItem[2]
		on "guicombobox"
			oWidget.nSelectedIndex = aItem[2]
			oWidget.lExpanded = false
		on "guilistbox"
			oWidget.nSelectedIndex = aItem[2]
		on "guispinner"
			oWidget.setValue(aItem[2])
		on "guislider"
			oWidget.setValue(aItem[2])
		off
	next
