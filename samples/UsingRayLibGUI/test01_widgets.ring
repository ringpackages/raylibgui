/*
**  RayLibGUI Demo
**  ==============================
**  Demonstrates all GUI widgets from the raylibgui.ring library.
**
**  Controls:
**    TAB          - Navigate between widgets
**    ENTER/SPACE  - Activate buttons/checkboxes
**    Arrow Keys   - Navigate lists, spinners, sliders
**    Mouse        - Click any widget to focus and interact
**    CAPS LOCK    - Toggle uppercase letters
**    ESC          - Exit
*/

load "raylibgui.ring"

# ============================================
# Global Demo Variables (for callback access)
# ============================================

oAppKernel = null
oStatusLabel = null
oTxtName = null
oTxtEmail = null
oChk1 = null
oChk2 = null
oLstCountries = null
oCmbLang = null
oProgress1 = null
oSpinner1 = null
oSlider1 = null
oGrid = null
oTabs = null

# ============================================
# Main Program
# ============================================

InitWindow(GUI_SCREEN_W, GUI_SCREEN_H, "RayLibGUI Demo")
SetTargetFPS(60)

# Initialize color palette
guiInitColors()

# Create Kernel
oAppKernel = new GUIKernel()

# Create EventManager
oAppEventManager = new GUIEventManager(oAppKernel)

# Build the demo form
buildFormDemo()

# Main Loop
while !WindowShouldClose()
	dt = GetFrameTime()

	# Process events
	oAppEventManager.processInput()

	# Draw
	BeginDrawing()
		ClearBackground(GUI_COLOR_BG)
		oAppEventManager.drawAll()
	EndDrawing()
end

CloseWindow()

# ============================================
# Build Demo Form
# ============================================

func buildFormDemo
	# Title bar area
	titleLbl = new GUILabel(oAppKernel, 20, 15, 500, 30)
	titleLbl.setText("RayLibGUI - Widget Demo")
	titleLbl.nFontSize = 24
	titleLbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	oAppEventManager.addWidget(titleLbl)

	subtitleLbl = new GUILabel(oAppKernel, 20, 48, 600, 20)
	subtitleLbl.setText("TAB: Navigate | ENTER/SPACE: Activate | Arrows: Adjust | Mouse: Click")
	subtitleLbl.nFontSize = 14
	subtitleLbl.nTextColor = GUI_COLOR_TEXT_DIM
	oAppEventManager.addWidget(subtitleLbl)

	# ---- LEFT PANEL: Form ----
	panelLeft = new GUIFrame(oAppKernel, 15, 80, 480, 430)
	panelLeft.nBgColor = GUI_COLOR_PANEL
	panelLeft.nCornerRadius = 8
	oAppEventManager.addWidget(panelLeft)

	formTitle = new GUILabel(oAppKernel, 30, 90, 200, 25)
	formTitle.setText("User Registration")
	formTitle.nFontSize = 20
	formTitle.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	oAppEventManager.addWidget(formTitle)

	# Name
	lblName = new GUILabel(oAppKernel, 30, 130, 80, 20)
	lblName.setText("Name:")
	oAppEventManager.addWidget(lblName)

	oTxtName = new GUITextBox(oAppKernel, 120, 126, 240, 28)
	oTxtName.setText("Sample User")
	oAppEventManager.addWidget(oTxtName)

	# Email
	lblEmail = new GUILabel(oAppKernel, 30, 170, 80, 20)
	lblEmail.setText("Email:")
	oAppEventManager.addWidget(lblEmail)

	oTxtEmail = new GUITextBox(oAppKernel, 120, 166, 240, 28)
	oTxtEmail.setText("user@example.com")
	oAppEventManager.addWidget(oTxtEmail)

	# Checkboxes
	oChk1 = new GUICheckBox(oAppKernel, 30, 210, 200, 24)
	oChk1.setText("Subscribe to newsletter")
	oChk1.lChecked = true
	oAppEventManager.addWidget(oChk1)

	oChk2 = new GUICheckBox(oAppKernel, 30, 240, 200, 24)
	oChk2.setText("Accept terms and conditions")
	oAppEventManager.addWidget(oChk2)

	# Spinner
	lblSpinner = new GUILabel(oAppKernel, 30, 285, 80, 20)
	lblSpinner.setText("Age:")
	oAppEventManager.addWidget(lblSpinner)

	oSpinner1 = new GUISpinner(oAppKernel, 120, 280, 120, 28)
	oSpinner1.setValue(25)
	oSpinner1.nMinValue = 1
	oSpinner1.nMaxValue = 120
	oAppEventManager.addWidget(oSpinner1)

	# Slider
	lblSlider = new GUILabel(oAppKernel, 30, 330, 80, 20)
	lblSlider.setText("Volume:")
	oAppEventManager.addWidget(lblSlider)

	oSlider1 = new GUISlider(oAppKernel, 120, 328, 200, 24)
	oSlider1.setValue(50)
	oAppEventManager.addWidget(oSlider1)

	# Progress Bar
	lblProg = new GUILabel(oAppKernel, 30, 370, 80, 20)
	lblProg.setText("Progress:")
	oAppEventManager.addWidget(lblProg)

	oProgress1 = new GUIProgressBar(oAppKernel, 120, 368, 200, 20)
	oProgress1.setValue(65)
	oAppEventManager.addWidget(oProgress1)

	# Buttons
	btnSubmit = new GUIButton(oAppKernel, 30, 410, 100, 34)
	btnSubmit.setText("Submit")
	btnSubmit.nBtnColor = GUI_COLOR_PRIMARY
	btnSubmit.nBtnHoverColor = GUI_COLOR_PRIMARY_LIGHT
	btnSubmit.nBtnPressColor = GUI_COLOR_PRIMARY_DARK
	btnSubmit.nTextColor = WHITE
	btnSubmit.cOnClick = func {
		oStatusLabel.setText("Submitted! Name: " + oTxtName.cText + ", Email: " + oTxtEmail.cText)
	}
	oAppEventManager.addWidget(btnSubmit)

	btnReset = new GUIButton(oAppKernel, 145, 410, 100, 34)
	btnReset.setText("Reset")
	btnReset.cOnClick = func {
		oTxtName.setText("")
		oTxtEmail.setText("")
		oChk1.lChecked = false
		oChk2.lChecked = false
		oSpinner1.setValue(25)
		oSlider1.setValue(50)
		oProgress1.setValue(0)
		oStatusLabel.setText("Form reset!")
	}
	oAppEventManager.addWidget(btnReset)

	btnCancel = new GUIButton(oAppKernel, 260, 410, 100, 34)
	btnCancel.setText("Cancel")
	btnCancel.nBtnColor = GUI_COLOR_DANGER
	btnCancel.nBtnHoverColor = RAYLIBColor(240, 90, 90, 255)
	btnCancel.nBtnPressColor = RAYLIBColor(180, 50, 50, 255)
	btnCancel.nTextColor = WHITE
	btnCancel.cOnClick = func {
		oStatusLabel.setText("Cancelled!")
	}
	oAppEventManager.addWidget(btnCancel)

	# ---- RIGHT PANEL: Lists & Tabs ----
	panelRight = new GUIFrame(oAppKernel, 510, 80, 500, 430)
	panelRight.nBgColor = GUI_COLOR_PANEL
	panelRight.nCornerRadius = 8
	oAppEventManager.addWidget(panelRight)

	listTitle = new GUILabel(oAppKernel, 525, 90, 200, 25)
	listTitle.setText("Selection Controls")
	listTitle.nFontSize = 20
	listTitle.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	oAppEventManager.addWidget(listTitle)

	# ListBox
	lblList = new GUILabel(oAppKernel, 525, 130, 80, 20)
	lblList.setText("Country:")
	oAppEventManager.addWidget(lblList)

	oLstCountries = new GUIListBox(oAppKernel, 525, 148, 220, 145)
	oLstCountries.addItem("United States")
	oLstCountries.addItem("United Kingdom")
	oLstCountries.addItem("Canada")
	oLstCountries.addItem("Australia")
	oLstCountries.addItem("Germany")
	oLstCountries.addItem("France")
	oLstCountries.addItem("Japan")
	oLstCountries.addItem("Brazil")
	oLstCountries.addItem("South Korea")
	oLstCountries.addItem("Saudi Arabia")
	oLstCountries.nSelectedIndex = 1
	oAppEventManager.addWidget(oLstCountries)

	# ComboBox
	lblCombo = new GUILabel(oAppKernel, 525, 305, 80, 20)
	lblCombo.setText("Language:")
	oAppEventManager.addWidget(lblCombo)

	oCmbLang = new GUIComboBox(oAppKernel, 525, 328, 180, 28)
	oCmbLang.addItem("English")
	oCmbLang.addItem("Spanish")
	oCmbLang.addItem("French")
	oCmbLang.addItem("German")
	oCmbLang.addItem("Arabic")
	oCmbLang.addItem("Chinese")
	oCmbLang.addItem("Japanese")
	oAppEventManager.addWidget(oCmbLang)

	# TabControl
	oTabs = new GUITabControl(oAppKernel, 525, 385, 470, 115)
	page1 = oTabs.addPage("Info")
	page2 = oTabs.addPage("Settings")
	page3 = oTabs.addPage("About")

	oTabs.aPageLabels = []
	add(oTabs.aPageLabels, "This framework mirrors the Ring TUI Library architecture.")
	add(oTabs.aPageLabels, "Customize colors, fonts, and behavior via class properties.")
	add(oTabs.aPageLabels, "Built with Ring + RayLib. Inspired by the TUI framework.")
	oAppEventManager.addWidget(oTabs)

	# ---- BOTTOM: Grid ----
	panelBottom = new GUIFrame(oAppKernel, 15, 520, 995, 135)
	panelBottom.nBgColor = GUI_COLOR_PANEL
	panelBottom.nCornerRadius = 8
	oAppEventManager.addWidget(panelBottom)

	gridTitle = new GUILabel(oAppKernel, 30, 528, 200, 20)
	gridTitle.setText("Data Grid")
	gridTitle.nFontSize = 18
	gridTitle.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	oAppEventManager.addWidget(gridTitle)

	oGrid = new GUIGrid(oAppKernel, 30, 552, 965, 95)
	oGrid.addColumn("ID", 60)
	oGrid.addColumn("Name", 180)
	oGrid.addColumn("Email", 260)
	oGrid.addColumn("Country", 140)
	oGrid.addColumn("Age", 60)
	oGrid.addColumn("Status", 120)
	oGrid.addRow(["001", "User 1", "user1@example.com", "Country A", "21", "Active"])
	oGrid.addRow(["002", "User 2", "user2@example.com", "Country B", "22", "Active"])
	oGrid.addRow(["003", "User 3", "user3@example.com", "Country C", "23", "Pending"])
	oGrid.addRow(["004", "User 4", "user4@example.com", "Country D", "24", "Active"])
	oAppEventManager.addWidget(oGrid)

	# ---- Status Bar ----
	oStatusLabel = new GUIStatusBar(oAppKernel, 0, GUI_SCREEN_H - 28, GUI_SCREEN_W, 28)
	oStatusLabel.setText("Ready - Click widgets or press TAB to navigate")
	oAppEventManager.addWidget(oStatusLabel)

	# Set initial focus
	oAppEventManager.setFocus(oTxtName)

	# Connect status bar to event manager for auto-updates
	oAppEventManager.setStatusBar(oStatusLabel)
