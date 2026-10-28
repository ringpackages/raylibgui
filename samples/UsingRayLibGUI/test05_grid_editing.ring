# ==============================================
# Grid Cell Editing Demo
# Demonstrates: Cell navigation, inline editing,
# row numbers, scroll, mouse click, status updates
# ==============================================

load "raylibgui.ring"

GUI_SCREEN_W = 1024
GUI_SCREEN_H = 580

# ---- Global widgets ----
oAppKernel = null
oAppEventManager = null
oAppMenuBar = null
oGrid = null
oStatusLabel = null

# Info labels
oLblCellInfo = null
oLblEditHint = null
oLblRowCount = null
oLblCellValue = null

# Action buttons
oBtnAddRow = null
oBtnDeleteRow = null
oBtnClearAll = null
oBtnResetData = null
oBtnToggleEdit = null
oBtnToggleRowNums = null

# Panels, title, separators, shortcut labels
oLblTitle = null
oPanelInfo = null
oPanelActions = null
oPanelLegend = null
oLblInfoTitle = null
oLblActionsTitle = null
oSepInfoFrame = null

# Shortcut labels (20 total: 10 keys + 10 descriptions)
aShortcutLabels = []

# Application state
nEditMenu = 0			# Index of the Edit menu (has the checkbox items)
lAppExit = false
cAppMessage = ""		# Temporary status bar message
nAppMessageUntil = 0

# ============================================
# Main Program
# ============================================

InitWindow(GUI_SCREEN_W, GUI_SCREEN_H, "RayLibGUI - Grid Cell Editing Demo")
SetTargetFPS(60)

guiInitColors()

oAppKernel = new GUIKernel()
oAppEventManager = new GUIEventManager(oAppKernel)

buildApp()

# Main Loop
while !WindowShouldClose() and !lAppExit
	oAppEventManager.processInput()

	# Update info labels
	updateInfo()

	BeginDrawing()
		ClearBackground(GUI_COLOR_BG)
		oAppEventManager.drawAll()
	EndDrawing()
end

CloseWindow()

# ============================================
# Update Info Panel
# ============================================

func updateInfo
	if oGrid = null return ok
	nRows = len(oGrid.aRows)
	nCols = len(oGrid.aColumns)

	# Row/Column info
	oLblRowCount.setText("Rows: " + nRows + "  |  Columns: " + nCols)

	# Cell position
	cellInfo = "Cell: R" + oGrid.nCurrentRow + " x C" + oGrid.nCurrentCol
	if oGrid.nCurrentCol >= 1 and oGrid.nCurrentCol <= nCols
		cellInfo += " (" + oGrid.aColumns[oGrid.nCurrentCol][1] + ")"
	ok
	oLblCellInfo.setText(cellInfo)

	# Cell value
	val = oGrid.getCell(oGrid.nCurrentRow, oGrid.nCurrentCol)
	if oGrid.lEditing
		oLblCellValue.setText("Editing: " + oGrid.cEditText)
		oLblCellValue.nTextColor = RAYLIBColor(240, 220, 100, 255)
	else
		if len(val) > 40
			val = left(val, 37) + "..."
		ok
		oLblCellValue.setText("Value: " + val)
		oLblCellValue.nTextColor = GUI_COLOR_TEXT
	ok

	# Edit hint
	if oGrid.lEditing
		oLblEditHint.setText("ENTER: Save  |  ESC: Cancel" + char(10) + "TAB: Next Cell  |  Shift+TAB: Prev Cell")
		oLblEditHint.nTextColor = RAYLIBColor(240, 220, 100, 255)
	else
		oLblEditHint.setText("Arrows: Navigate  |  ENTER/F2: Edit Cell" + char(10) + "Mouse: Click to Select/Edit")
		oLblEditHint.nTextColor = GUI_COLOR_TEXT_DIM
	ok

	# Status bar
	if GetTime() < nAppMessageUntil
		oStatusLabel.setText(cAppMessage)
	but oGrid.lEditing
		oStatusLabel.setText("EDIT MODE - Cell R" + oGrid.nCurrentRow + ":C" + oGrid.nCurrentCol +
			" (" + oGrid.aColumns[oGrid.nCurrentCol][1] + ")")
	else
		editStr = "No"
		if oGrid.lEditable editStr = "Yes" ok
		oStatusLabel.setText("NAVIGATE - Use arrows or mouse  |  " + nRows + " rows  |  Editable: " + editStr)
	ok

# ============================================
# Build Application
# ============================================

func buildApp

	# ---- Menu Bar ----
	buildMenuBar()
	oAppEventManager.addWidget(oAppMenuBar)

	# ---- Title ----
	oLblTitle = new GUILabel(oAppKernel, 20, 32, 500, 24)
	oLblTitle.setText("Employee Database - Editable Grid")
	oLblTitle.nFontSize = 20
	oLblTitle.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	oAppEventManager.addWidget(oLblTitle)

	# ---- Grid ----
	oGrid = new GUIGrid(oAppKernel, 20, 60, 700, 410)
	oGrid.lEditable = true
	oGrid.lShowRowNumbers = true
	oGrid.nRowNumWidth = 36

	# Columns
	oGrid.addColumn("ID", 50)
	oGrid.addColumn("Name", 130)
	oGrid.addColumn("Email", 180)
	oGrid.addColumn("Department", 110)
	oGrid.addColumn("City", 100)
	oGrid.addColumn("Salary", 80)

	# Sample employee data
	loadSampleData()

	oAppEventManager.addWidget(oGrid)

	# ---- Right Panel: Info ----
	oPanelInfo = new GUIFrame(oAppKernel, 732, 60, 276, 200)
	oPanelInfo.nBgColor = RAYLIBColor(30, 34, 48, 255)
	oPanelInfo.nCornerRadius = 6
	oAppEventManager.addWidget(oPanelInfo)

	oLblInfoTitle = new GUILabel(oAppKernel, 745, 70, 250, 20)
	oLblInfoTitle.setText("Cell Information")
	oLblInfoTitle.nFontSize = 16
	oLblInfoTitle.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	oAppEventManager.addWidget(oLblInfoTitle)

	oLblRowCount = new GUILabel(oAppKernel, 745, 98, 250, 18)
	oLblRowCount.nFontSize = 13
	oLblRowCount.nTextColor = GUI_COLOR_TEXT_DIM
	oAppEventManager.addWidget(oLblRowCount)

	oLblCellInfo = new GUILabel(oAppKernel, 745, 120, 250, 18)
	oLblCellInfo.nFontSize = 13
	oLblCellInfo.nTextColor = GUI_COLOR_TEXT
	oAppEventManager.addWidget(oLblCellInfo)

	oLblCellValue = new GUILabel(oAppKernel, 745, 142, 250, 18)
	oLblCellValue.nFontSize = 13
	oLblCellValue.nTextColor = GUI_COLOR_TEXT
	oAppEventManager.addWidget(oLblCellValue)

	# Separator
	oSepInfoFrame = new GUIFrame(oAppKernel, 745, 168, 250, 1)
	oSepInfoFrame.nBgColor = GUI_COLOR_BORDER
	oAppEventManager.addWidget(oSepInfoFrame)

	oLblEditHint = new GUILabel(oAppKernel, 745, 178, 250, 36)
	oLblEditHint.nFontSize = 12
	oLblEditHint.nTextColor = GUI_COLOR_TEXT_DIM
	oAppEventManager.addWidget(oLblEditHint)

	# ---- Right Panel: Actions ----
	oPanelActions = new GUIFrame(oAppKernel, 732, 272, 276, 198)
	oPanelActions.nBgColor = RAYLIBColor(30, 34, 48, 255)
	oPanelActions.nCornerRadius = 6
	oAppEventManager.addWidget(oPanelActions)

	oLblActionsTitle = new GUILabel(oAppKernel, 745, 282, 250, 20)
	oLblActionsTitle.setText("Actions")
	oLblActionsTitle.nFontSize = 16
	oLblActionsTitle.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	oAppEventManager.addWidget(oLblActionsTitle)

	# Add Row button
	oBtnAddRow = new GUIButton(oAppKernel, 745, 310, 122, 30)
	oBtnAddRow.setText("+ Add Row")
	oBtnAddRow.nBtnColor = RAYLIBColor(40, 170, 90, 255)
	oBtnAddRow.nBtnHoverColor = RAYLIBColor(60, 200, 120, 255)
	oBtnAddRow.nTextColor = WHITE
	oBtnAddRow.setOnClick(:onAddRow)
	oAppEventManager.addWidget(oBtnAddRow)

	# Delete Row button
	oBtnDeleteRow = new GUIButton(oAppKernel, 877, 310, 122, 30)
	oBtnDeleteRow.setText("- Delete Row")
	oBtnDeleteRow.nBtnColor = GUI_COLOR_DANGER
	oBtnDeleteRow.nBtnHoverColor = RAYLIBColor(240, 90, 90, 255)
	oBtnDeleteRow.nTextColor = WHITE
	oBtnDeleteRow.setOnClick(:onDeleteRow)
	oAppEventManager.addWidget(oBtnDeleteRow)

	# Toggle Edit button
	oBtnToggleEdit = new GUIButton(oAppKernel, 745, 348, 122, 30)
	oBtnToggleEdit.setText("Toggle Edit")
	oBtnToggleEdit.setOnClick(:onToggleEdit)
	oAppEventManager.addWidget(oBtnToggleEdit)

	# Toggle Row Numbers
	oBtnToggleRowNums = new GUIButton(oAppKernel, 877, 348, 122, 30)
	oBtnToggleRowNums.setText("Row Numbers")
	oBtnToggleRowNums.setOnClick(:onToggleRowNumbers)
	oAppEventManager.addWidget(oBtnToggleRowNums)

	# Reset Data button
	oBtnResetData = new GUIButton(oAppKernel, 745, 386, 122, 30)
	oBtnResetData.setText("Reset Data")
	oBtnResetData.nBtnColor = RAYLIBColor(100, 100, 180, 255)
	oBtnResetData.nBtnHoverColor = RAYLIBColor(120, 120, 200, 255)
	oBtnResetData.nTextColor = WHITE
	oBtnResetData.setOnClick(:onResetData)
	oAppEventManager.addWidget(oBtnResetData)

	# Clear All button
	oBtnClearAll = new GUIButton(oAppKernel, 877, 386, 122, 30)
	oBtnClearAll.setText("Clear All")
	oBtnClearAll.nBtnColor = RAYLIBColor(150, 100, 50, 255)
	oBtnClearAll.nBtnHoverColor = RAYLIBColor(180, 120, 60, 255)
	oBtnClearAll.nTextColor = WHITE
	oBtnClearAll.setOnClick(:onClearAll)
	oAppEventManager.addWidget(oBtnClearAll)

	# ---- Keyboard Legend (bottom) ----
	oPanelLegend = new GUIFrame(oAppKernel, 20, 478, 700, 70)
	oPanelLegend.nBgColor = RAYLIBColor(30, 34, 48, 255)
	oPanelLegend.nCornerRadius = 6
	oAppEventManager.addWidget(oPanelLegend)

	shortcuts = [
		["Arrow Keys", "Navigate cells"],
		["ENTER / F2", "Start editing"],
		["ENTER (edit)", "Save changes"],
		["ESC", "Cancel editing"],
		["TAB", "Next cell (edit)"],
		["Shift+TAB", "Prev cell (edit)"],
		["PgUp/PgDn", "Scroll page"],
		["Home/End", "First/last col"],
		["Mouse Click", "Select cell"],
		["Click again", "Edit cell"]
	]

	aShortcutLabels = []
	sx = 35
	sy = 488
	for i = 1 to len(shortcuts)
		sKey = new GUILabel(oAppKernel, sx, sy, 130, 16)
		sKey.setText(shortcuts[i][1])
		sKey.nFontSize = 11
		sKey.nTextColor = RAYLIBColor(130, 180, 240, 255)
		oAppEventManager.addWidget(sKey)
		add(aShortcutLabels, sKey)

		sDesc = new GUILabel(oAppKernel, sx, sy + 14, 130, 16)
		sDesc.setText(shortcuts[i][2])
		sDesc.nFontSize = 11
		sDesc.nTextColor = GUI_COLOR_TEXT_DIM
		oAppEventManager.addWidget(sDesc)
		add(aShortcutLabels, sDesc)

		sx += 136
		if i = 5
			sx = 35
			sy += 32
		ok
	next

	# ---- Status Bar ----
	oStatusLabel = new GUIStatusBar(oAppKernel, 0, GUI_SCREEN_H - 28, GUI_SCREEN_W, 28)
	oStatusLabel.setText("Grid Cell Editing Demo - Navigate with arrows, press ENTER or F2 to edit cells")
	oAppEventManager.addWidget(oStatusLabel)

	# Set initial focus to grid
	oAppEventManager.setFocusByIndex(3)  # grid is 3rd widget (after menubar and title label)

# ============================================
# Load Sample Data
# ============================================

func loadSampleData
	data = [
		["001", "User 1",            "user1@example.com",     "Engineering",   "City A",     "95000"],
		["002", "User 2",            "user2@example.com",     "Marketing",     "City B",     "82000"],
		["003", "User 3",            "user3@example.com",     "Engineering",   "City C",     "91000"],
		["004", "User 4",            "user4@example.com",     "Design",        "City D",     "88000"],
		["005", "User 5",            "user5@example.com",     "Sales",         "City E",     "78000"],
		["006", "User 6",            "user6@example.com",     "HR",            "City F",     "76000"],
		["007", "User 7",            "user7@example.com",     "Engineering",   "City G",     "85000"],
		["008", "User 8",            "user8@example.com",     "Design",        "City H",     "90000"],
		["009", "User 9",            "user9@example.com",     "Marketing",     "City I",     "72000"],
		["010", "User 10",           "user10@example.com",    "Sales",         "City J",     "81000"],
		["011", "User 11",           "user11@example.com",    "HR",            "City K",     "68000"],
		["012", "User 12",           "user12@example.com",    "Engineering",   "City L",     "93000"],
		["013", "User 13",           "user13@example.com",    "Finance",       "City M",     "79000"],
		["014", "User 14",           "user14@example.com",    "Engineering",   "City N",     "84000"],
		["015", "User 15",           "user15@example.com",    "Design",        "City O",     "87000"],
		["016", "User 16",           "user16@example.com",    "Sales",         "City P",     "74000"],
		["017", "User 17",           "user17@example.com",    "Finance",       "City Q",     "86000"],
		["018", "User 18",           "user18@example.com",    "Marketing",     "City R",     "71000"],
		["019", "User 19",           "user19@example.com",    "HR",            "City S",     "77000"],
		["020", "User 20",           "user20@example.com",    "Engineering",   "City T",     "80000"]
	]
	for i = 1 to len(data)
		oGrid.addRow(data[i])
	next

# ============================================
# Build Menu Bar
# ============================================

func buildMenuBar
	oAppMenuBar = new GUIMenuBar(oAppKernel, 0, 0, GUI_SCREEN_W, 28)

	# File menu
	mnuFile = oAppMenuBar.createMenu("File")
	fIdx = len(oAppMenuBar.aMenus)
	oAppMenuBar.addMenuItem(fIdx, "Add Row", :onAddRow)
	oAppMenuBar.addMenuItem(fIdx, "Delete Row", :onDeleteRow)
	oAppMenuBar.addMenuSeparator(fIdx)
	oAppMenuBar.addMenuItem(fIdx, "Reset Data", :onResetData)
	oAppMenuBar.addMenuItem(fIdx, "Clear All", :onClearAll)
	oAppMenuBar.addMenuSeparator(fIdx)
	oAppMenuBar.addMenuItem(fIdx, "Exit", :onExit)

	# Edit menu
	mnuEdit = oAppMenuBar.createMenu("Edit")
	eIdx = len(oAppMenuBar.aMenus)
	nEditMenu = eIdx
	oAppMenuBar.addMenuItem(eIdx, "Edit Cell", :onEditCell)
	oAppMenuBar.addMenuItem(eIdx, "Cancel Edit", :onCancelEdit)
	oAppMenuBar.addMenuSeparator(eIdx)
	oAppMenuBar.addMenuCheckbox(eIdx, "Toggle Editable", true, :onToggleEdit)
	oAppMenuBar.addMenuCheckbox(eIdx, "Show Row Numbers", true, :onToggleRowNumbers)

	# View menu
	mnuView = oAppMenuBar.createMenu("View")
	vIdx = len(oAppMenuBar.aMenus)
	oAppMenuBar.addMenuItem(vIdx, "Go to First Row", :onFirstRow)
	oAppMenuBar.addMenuItem(vIdx, "Go to Last Row", :onLastRow)
	oAppMenuBar.addMenuSeparator(vIdx)
	oAppMenuBar.addMenuItem(vIdx, "Page Up", :onPageUp)
	oAppMenuBar.addMenuItem(vIdx, "Page Down", :onPageDown)

	# Help menu
	mnuHelp = oAppMenuBar.createMenu("Help")
	hIdx = len(oAppMenuBar.aMenus)
	oAppMenuBar.addMenuItem(hIdx, "Keyboard Shortcuts", :onShortcuts)
	oAppMenuBar.addMenuItem(hIdx, "About Grid Demo", :onAbout)

# ============================================
# Actions (buttons and menu items)
# ============================================

func showMessage cMessage
	cAppMessage = cMessage
	nAppMessageUntil = GetTime() + 3

func focusGrid
	oAppEventManager.setFocus(oGrid)

func syncMenuChecks
	# Keep the Edit menu checkbox items in step with the grid settings
	oAppMenuBar.aMenus[nEditMenu].aItems[4].lChecked = oGrid.lEditable
	oAppMenuBar.aMenus[nEditMenu].aItems[5].lChecked = oGrid.lShowRowNumbers

func nextRowID
	nMaxID = 0
	nRowsLen = len(oGrid.aRows)
	for nRow = 1 to nRowsLen
		nMaxID = max(nMaxID, number("0" + oGrid.getCell(nRow, 1)))
	next
	cID = "" + (nMaxID + 1)
	while len(cID) < 3 cID = "0" + cID end
	return cID

func onAddRow
	oGrid.addRow([nextRowID(), "", "", "", "", ""])
	nNewRow = len(oGrid.aRows)
	oGrid.selectCell(nNewRow, 2)
	focusGrid()
	oGrid.startEditing()
	showMessage("Row " + nNewRow + " added - type the name and press TAB to move to the next cell")

func onDeleteRow
	if len(oGrid.aRows) = 0
		showMessage("No rows to delete")
		return
	ok
	nRow = oGrid.nCurrentRow
	cID = oGrid.getCell(nRow, 1)
	oGrid.deleteRow(nRow)
	focusGrid()
	showMessage("Row " + nRow + " (ID " + cID + ") deleted")

func onEditCell
	if len(oGrid.aRows) = 0 return ok
	focusGrid()
	oGrid.startEditing()

func onCancelEdit
	oGrid.cancelEdit()
	focusGrid()

func onToggleEdit
	oGrid.lEditable = !oGrid.lEditable
	if !oGrid.lEditable oGrid.cancelEdit() ok
	syncMenuChecks()
	focusGrid()

func onToggleRowNumbers
	oGrid.lShowRowNumbers = !oGrid.lShowRowNumbers
	syncMenuChecks()
	focusGrid()

func onResetData
	oGrid.clearData()
	loadSampleData()
	focusGrid()
	showMessage("Sample data restored")

func onClearAll
	oGrid.clearData()
	focusGrid()
	showMessage("All rows removed - use Add Row to add new data")

func onFirstRow
	oGrid.selectCell(1, oGrid.nCurrentCol)
	focusGrid()

func onLastRow
	oGrid.selectCell(len(oGrid.aRows), oGrid.nCurrentCol)
	focusGrid()

func onPageUp
	if len(oGrid.aRows) = 0 return ok
	oGrid.selectCell(max(1, oGrid.nCurrentRow - oGrid.visibleRows()), oGrid.nCurrentCol)
	focusGrid()

func onPageDown
	if len(oGrid.aRows) = 0 return ok
	nRow = min(len(oGrid.aRows), oGrid.nCurrentRow + oGrid.visibleRows())
	oGrid.selectCell(nRow, oGrid.nCurrentCol)
	focusGrid()

func onShortcuts
	showMessage("Arrows: move | ENTER/F2: edit | ESC: cancel | TAB: next cell | PgUp/PgDn: page")

func onAbout
	showMessage("Grid Demo - RayLibGUI package for the Ring programming language")

func onExit
	lAppExit = true
