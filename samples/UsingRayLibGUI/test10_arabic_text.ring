/*
	RayLibGUI Demo 10 - Arabic text using a font file

	The kernel loads the Changa font (Arabic and Latin) for all the widgets
	Arabic letters are joined and right-to-left text is displayed in the right order
	The widgets use the right-to-left layout (oEventManager.setRightToLeft(true))
	Press F1 to switch between the font file and the RayLib default font
	Press F2 to switch between the right-to-left and the left-to-right layouts
*/

load "raylibgui.ring"

GUI_SCREEN_W = 900
GUI_SCREEN_H = 560

oAppKernel = null
oAppEventManager = null
oStatusLabel = null
oTxtName = null
oTxtCity = null
oGrid = null
lUseFont = true
lAppRightToLeft = true
cAppFontFile = ""

func main

	InitWindow(GUI_SCREEN_W, GUI_SCREEN_H, "RayLibGUI - Arabic Text")
	SetTargetFPS(60)

	oAppKernel = new GUIKernel()
	cAppFontFile = guiFontFile("Changa.ttf")
	if !oAppKernel.loadFont(cAppFontFile)
		? "Font file not found: Changa.ttf"
	ok
	oAppKernel.nFontScale = 1.6
	oAppEventManager = new GUIEventManager(oAppKernel)

	buildForm()

	# The positions in buildForm() are for the left-to-right layout, they are mirrored
	oAppEventManager.setRightToLeft(lAppRightToLeft)

	while !WindowShouldClose()
		if IsKeyPressed(KEY_F1)
			toggleFont()
		ok
		if IsKeyPressed(KEY_F2)
			lAppRightToLeft = !lAppRightToLeft
			oAppEventManager.setRightToLeft(lAppRightToLeft)
			oStatusLabel.setText("Right-to-left: " + lAppRightToLeft)
		ok
		oAppEventManager.processInput()
		BeginDrawing()
			ClearBackground(GUI_COLOR_BG)
			oAppEventManager.drawAll()
		EndDrawing()
	end

	oAppKernel.unloadFonts()
	CloseWindow()

func buildForm

	oTitle = new GUILabel(oAppKernel, 20, 15, 600, 30)
	oTitle.setText("RayLibGUI - " + "نص عربي")		# Arabic text
	oTitle.nFontSize = 24
	oTitle.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	oAppEventManager.addWidget(oTitle)

	oHint = new GUILabel(oAppKernel, 20, 50, 800, 20)
	oHint.setText("F1: Font file / Default font | F2: Right-to-left / Left-to-right | Type in the text boxes")
	oHint.nFontSize = 14
	oHint.nTextColor = GUI_COLOR_TEXT_DIM
	oAppEventManager.addWidget(oHint)

	oPanel = new GUIFrame(oAppKernel, 15, 80, 420, 250)
	oPanel.nCornerRadius = 8
	oAppEventManager.addWidget(oPanel)

	oLblName = new GUILabel(oAppKernel, 30, 100, 90, 24)
	oLblName.setText("الاسم")			# Name
	oAppEventManager.addWidget(oLblName)

	oTxtName = new GUITextBox(oAppKernel, 120, 96, 290, 30)
	oTxtName.setText("مستخدم 1")			# User 1
	oAppEventManager.addWidget(oTxtName)

	oLblCity = new GUILabel(oAppKernel, 30, 145, 90, 24)
	oLblCity.setText("المدينة")			# City
	oAppEventManager.addWidget(oLblCity)

	oTxtCity = new GUITextBox(oAppKernel, 120, 141, 290, 30)
	oTxtCity.setText("مدينة أ")			# City A
	oAppEventManager.addWidget(oTxtCity)

	oChk = new GUICheckBox(oAppKernel, 30, 190, 300, 26)
	oChk.setText("تفعيل الإشعارات")		# Enable notifications
	oChk.lChecked = true
	oAppEventManager.addWidget(oChk)

	oBtnAdd = new GUIButton(oAppKernel, 30, 240, 120, 36)
	oBtnAdd.setText("إضافة")			# Add
	oBtnAdd.nBtnColor = GUI_COLOR_PRIMARY
	oBtnAdd.nTextColor = WHITE
	oBtnAdd.setOnClick(func { addRow() })
	oAppEventManager.addWidget(oBtnAdd)

	oBtnClear = new GUIButton(oAppKernel, 160, 240, 120, 36)
	oBtnClear.setText("مسح")			# Clear
	oBtnClear.setOnClick(func {
		oTxtName.setText("")
		oTxtCity.setText("")
		oStatusLabel.setText("Cleared")
	})
	oAppEventManager.addWidget(oBtnClear)

	oList = new GUIListBox(oAppKernel, 455, 80, 425, 120)
	oList.addItem("Ring " + "لغة برمجة")		# Ring programming language
	oList.addItem("مكتبة RayLib")			# RayLib library
	oList.addItem("الإصدار 1.0")			# Version 1.0
	oList.addItem("English text")
	oAppEventManager.addWidget(oList)

	oCombo = new GUIComboBox(oAppKernel, 455, 215, 425, 30)
	oCombo.addItem("العربية")			# Arabic
	oCombo.addItem("English")
	oCombo.addItem("Français")
	oAppEventManager.addWidget(oCombo)

	oGrid = new GUIGrid(oAppKernel, 15, 345, 865, 170)
	oGrid.addColumn("#", 50)
	oGrid.addColumn("الاسم", 250)			# Name
	oGrid.addColumn("المدينة", 250)			# City
	oGrid.addColumn("Notes", 260)
	oGrid.addRow(["1", "مستخدم 1", "مدينة أ", "Ring 1.28"])
	oGrid.addRow(["2", "مستخدم 2", "مدينة ب", "مثال"])	# Example
	oAppEventManager.addWidget(oGrid)

	oStatusLabel = new GUIStatusBar(oAppKernel, 0, GUI_SCREEN_H - 30, GUI_SCREEN_W, 30)
	oStatusLabel.setText("Ready")
	oAppEventManager.addWidget(oStatusLabel)
	oAppEventManager.setStatusBar(oStatusLabel)

	oAppEventManager.setFocus(oTxtName)

func addRow
	if trim(oTxtName.cText) = ""
		oStatusLabel.setText("Enter the name first")
		return
	ok
	oGrid.addRow(["" + (oGrid.rowCount() + 1), oTxtName.cText, oTxtCity.cText, ""])
	oGrid.selectCell(oGrid.rowCount(), 2)
	oStatusLabel.setText("Added: " + oTxtName.cText)

func toggleFont
	lUseFont = !lUseFont
	if lUseFont
		oAppKernel.loadFont(cAppFontFile)
		oStatusLabel.setText("Font file: Changa.ttf")
	else
		oAppKernel.useDefaultFont()
		oStatusLabel.setText("RayLib default font (Latin characters only)")
	ok
