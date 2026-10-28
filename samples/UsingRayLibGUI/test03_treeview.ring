/*
**  RayLibGUI TreeView Demo
**  ==============================
**  Demonstrates TreeView and TreeNode widgets.
**
**  Controls:
**    Up/Down      - Navigate nodes
**    Left         - Collapse node / go to parent
**    Right        - Expand node / go to first child
**    ENTER/SPACE  - Toggle expand/collapse
**    Home/End     - Jump to first/last visible node
**    Mouse        - Click to select, click +/- to expand/collapse
*/

load "raylibgui.ring"

# ============================================
# Global Variables
# ============================================

oTreeView = null
oTreeView2 = null
oStatusLabel = null
oInfoLabel = null
oActiveTree = null		# The tree view that has (or last had) the focus

# ============================================
# Main Program
# ============================================

InitWindow(GUI_SCREEN_W, GUI_SCREEN_H, "RayLibGUI - TreeView Demo")
SetTargetFPS(60)

guiInitColors()

oAppKernel = new GUIKernel()
oAppEventManager = new GUIEventManager(oAppKernel)

buildTreeDemo()

# Main Loop
while !WindowShouldClose()
	oAppEventManager.processInput()

	# Update info label with the selected node of the active tree
	oFocusedWidget = oAppEventManager.getFocused()
	if oFocusedWidget != null
		if classname(oFocusedWidget) = "guitreeview"
			oActiveTree = oFocusedWidget
		ok
	ok
	cTreeName = "File System"
	if oActiveTree.nX = oTreeView2.nX cTreeName = "Organization Chart" ok
	node = oActiveTree.getSelectedNode()
	if node != null
		oInfoLabel.setText(cTreeName + ": " + node.cText + " (Level " + node.nLevel + ")")
	else
		oInfoLabel.setText(cTreeName + ": No selection")
	ok

	BeginDrawing()
		ClearBackground(GUI_COLOR_BG)
		oAppEventManager.drawAll()
	EndDrawing()
end

CloseWindow()

# ============================================
# Build Tree Demo Function
# ============================================

func buildTreeDemo
	# Title
	titleLbl = new GUILabel(oAppKernel, 20, 15, 500, 30)
	titleLbl.setText("TreeView Demo - Hierarchical Data Display")
	titleLbl.nFontSize = 24
	titleLbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	oAppEventManager.addWidget(titleLbl)

	instructionsLbl = new GUILabel(oAppKernel, 20, 48, 700, 20)
	instructionsLbl.setText("Up/Down: Navigate | Left/Right: Collapse/Expand | Enter: Toggle | Click +/- to expand")
	instructionsLbl.nFontSize = 14
	instructionsLbl.nTextColor = GUI_COLOR_TEXT_DIM
	oAppEventManager.addWidget(instructionsLbl)

	# Left panel - File System Tree
	leftPanel = new GUIFrame(oAppKernel, 15, 80, 480, 530)
	leftPanel.nBgColor = GUI_COLOR_PANEL
	leftPanel.nCornerRadius = 8
	oAppEventManager.addWidget(leftPanel)

	leftTitle = new GUILabel(oAppKernel, 30, 90, 200, 25)
	leftTitle.setText("File System")
	leftTitle.nFontSize = 18
	leftTitle.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	oAppEventManager.addWidget(leftTitle)

	oTreeView = new GUITreeView(oAppKernel, 30, 120, 450, 400)

	# Build file system tree
	root = oTreeView.addRootText("My Computer")
	root.cIcon = "[C]"
	root.expand()

	# Documents folder
	docs = root.addChildText("Documents")
	docs.cIcon = "[D]"
	docs.expand()
	work = docs.addChildText("Work")
	work.addChildText("Project A")
	work.addChildText("Project B")
	work.addChildText("Reports")
	personal = docs.addChildText("Personal")
	personal.addChildText("Photos")
	personal.addChildText("Music")
	personal.addChildText("Videos")

	# Programs folder
	progs = root.addChildText("Programs")
	progs.cIcon = "[P]"
	dev = progs.addChildText("Development")
	dev.addChildText("Ring")
	dev.addChildText("RayLib")
	dev.addChildText("VS Code")
	office = progs.addChildText("Office")
	office.addChildText("Word")
	office.addChildText("Excel")
	office.addChildText("PowerPoint")

	# System folder
	sys = root.addChildText("System")
	sys.cIcon = "[S]"
	sys.addChildText("Windows")
	sys.addChildText("Drivers")
	sys.addChildText("Config")

	oTreeView.updateVisibleNodes()
	oAppEventManager.addWidget(oTreeView)

	# Buttons for tree operations
	btnExpandAll = new GUIButton(oAppKernel, 30, 530, 100, 30)
	btnExpandAll.setText("Expand All")
	btnExpandAll.setOnClick(func {
		oTreeView.expandAll()
		oStatusLabel.setText("All nodes expanded")
	})
	oAppEventManager.addWidget(btnExpandAll)

	btnCollapseAll = new GUIButton(oAppKernel, 140, 530, 110, 30)
	btnCollapseAll.setText("Collapse All")
	btnCollapseAll.setOnClick(func {
		oTreeView.collapseAll()
		oStatusLabel.setText("All nodes collapsed")
	})
	oAppEventManager.addWidget(btnCollapseAll)

	# Right panel - Organization Tree
	rightPanel = new GUIFrame(oAppKernel, 510, 80, 500, 530)
	rightPanel.nBgColor = GUI_COLOR_PANEL
	rightPanel.nCornerRadius = 8
	oAppEventManager.addWidget(rightPanel)

	rightTitle = new GUILabel(oAppKernel, 525, 90, 200, 25)
	rightTitle.setText("Organization Chart")
	rightTitle.nFontSize = 18
	rightTitle.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	oAppEventManager.addWidget(rightTitle)

	oTreeView2 = new GUITreeView(oAppKernel, 525, 120, 470, 400)

	# Build organization tree
	ceo = oTreeView2.addRootText("CEO - Person 1")
	ceo.expand()

	cto = ceo.addChildText("CTO - Person 2")
	cto.expand()
	dev1 = cto.addChildText("Dev Lead - Person 3")
	dev1.addChildText("Developer - Person 4")
	dev1.addChildText("Developer - Person 5")
	dev1.addChildText("Developer - Person 6")
	qa = cto.addChildText("QA Lead - Person 7")
	qa.addChildText("Tester - Person 8")
	qa.addChildText("Tester - Person 9")

	cfo = ceo.addChildText("CFO - Person 10")
	cfo.addChildText("Accountant - Person 11")
	cfo.addChildText("Accountant - Person 12")

	coo = ceo.addChildText("COO - Person 13")
	coo.expand()
	hr = coo.addChildText("HR Manager - Person 14")
	hr.addChildText("Recruiter - Person 15")
	ops = coo.addChildText("Operations - Person 16")
	ops.addChildText("Support - Person 17")
	ops.addChildText("Support - Person 18")

	oTreeView2.updateVisibleNodes()
	oAppEventManager.addWidget(oTreeView2)

	# Info label
	oInfoLabel = new GUILabel(oAppKernel, 525, 530, 400, 25)
	oInfoLabel.setText("Selected: None")
	oInfoLabel.nFontSize = 14
	oAppEventManager.addWidget(oInfoLabel)

	# Status Bar
	oStatusLabel = new GUIStatusBar(oAppKernel, 0, GUI_SCREEN_H - 28, GUI_SCREEN_W, 28)
	oStatusLabel.setText("Ready - Navigate tree using keyboard or mouse")
	oAppEventManager.addWidget(oStatusLabel)

	# Set initial focus
	oAppEventManager.setFocus(oTreeView)
	oActiveTree = oAppEventManager.getFocused()
