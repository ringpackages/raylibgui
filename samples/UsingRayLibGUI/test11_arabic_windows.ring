/*
	RayLibGUI Demo 11 - Arabic movable windows and menus (right-to-left layout)

	The menu bar and the movable windows use the right-to-left layout
	F2  : Open the menu bar (keyboard)
	F3  : Switch between the right-to-left and the left-to-right layouts
	F5  : Cycle the windows
	TAB : Move the focus inside the active window
*/

load "raylibgui.ring"

GUI_SCREEN_W = 1000
GUI_SCREEN_H = 640

oAppKernel = null
oAppEventManager = null
oAppMenuBar = null
oWindowManager = null
oStatusLabel = null
lAppExit = false
lAppRightToLeft = true
aFormItems = []			# Name, Email and Notifications items of the form window

func main

	InitWindow(GUI_SCREEN_W, GUI_SCREEN_H, "RayLibGUI - Arabic Windows")
	SetTargetFPS(60)

	oAppKernel = new GUIKernel()
	if !oAppKernel.loadFont(guiFontFile("Changa.ttf"))
		? "Font file not found: Changa.ttf"
	ok
	oAppKernel.nFontScale = 1.6
	oAppEventManager = new GUIEventManager(oAppKernel)
	oWindowManager = new GUIWindowManager(oAppKernel)

	buildApp()

	# The positions are for the left-to-right layout, they are mirrored
	oAppEventManager.setRightToLeft(lAppRightToLeft)
	oWindowManager.setRightToLeft(lAppRightToLeft)
	oAppMenuBar.setRightToLeft(lAppRightToLeft)

	while !WindowShouldClose() and !lAppExit
		handleInput()
		BeginDrawing()
			ClearBackground(GUI_COLOR_BG)
			oAppEventManager.drawAll()
			oWindowManager.draw()
			oAppMenuBar.draw()
		EndDrawing()
	end

	oAppKernel.unloadFonts()
	CloseWindow()

func handleInput
	nMouseX = GetMouseX()
	nMouseY = GetMouseY()

	# Keyboard: the menu bar first, then the active window
	nKey = GetKeyPressed()
	while nKey != 0
		if nKey = KEY_F3
			switchLayout()
		but oAppMenuBar.handleKeyboard(nKey)
			# Handled by the menu bar
		but !oWindowManager.handleKeyboard(nKey)
			if nKey = KEY_F5
				oWindowManager.cycleWindows()
			ok
		ok
		nKey = GetKeyPressed()
	end

	# Typed characters for the window text boxes
	nCharCode = GetCharPressed()
	while nCharCode != 0
		if !oAppMenuBar.lMenuOpen
			oWindowManager.handleCharInput(nCharCode)
		ok
		nCharCode = GetCharPressed()
	end

	# Mouse: the menu bar, then the windows
	if IsMouseButtonPressed(MOUSE_LEFT_BUTTON)
		if !oAppMenuBar.handleMouse(nMouseX, nMouseY)
			oWindowManager.handleMouseDown(nMouseX, nMouseY)
		ok
	but IsMouseButtonDown(MOUSE_LEFT_BUTTON)
		oWindowManager.handleMouseDrag(nMouseX, nMouseY)
	ok
	if IsMouseButtonReleased(MOUSE_LEFT_BUTTON)
		oWindowManager.handleMouseUp()
	ok

func buildApp
	# Menu bar (drawn after the windows, so it isn't added to the event manager)
	oAppMenuBar = new GUIMenuBar(oAppKernel, 0, 0, GUI_SCREEN_W, 30)
	oAppMenuBar.createMenu("ملف")						# File
	oAppMenuBar.addMenuItemWithShortcut(1, "نافذة جديدة", func { createNotesWindow() }, "Ctrl+N")	# New window
	oAppMenuBar.addMenuSeparator(1)
	oAppMenuBar.addMenuItem(1, "خروج", func { lAppExit = true })		# Exit
	oAppMenuBar.createMenu("عرض")						# View
	nViewMenu = oAppMenuBar.getMenuCount()
	oAppMenuBar.addMenuItem(nViewMenu, "تبديل الاتجاه", func { switchLayout() })	# Switch the direction
	oAppMenuBar.addMenuCheckbox(nViewMenu, "شريط الحالة", true, func {		# Status bar
		oStatusLabel.lVisible = oAppMenuBar.getLastItem().lChecked
	})
	nSizeMenu = oAppMenuBar.addSubmenu(nViewMenu, "حجم الخط")		# Font size
	oAppMenuBar.addMenuItem(nSizeMenu, "صغير", func { setFontScale(1.4) })	# Small
	oAppMenuBar.addMenuItem(nSizeMenu, "متوسط", func { setFontScale(1.6) })	# Medium
	oAppMenuBar.addMenuItem(nSizeMenu, "كبير", func { setFontScale(1.8) })	# Large
	oAppMenuBar.createMenu("مساعدة")					# Help
	nHelpMenu = oAppMenuBar.getMenuCount()
	oAppMenuBar.addMenuItem(nHelpMenu, "حول", func {				# About
		setStatus("RayLibGUI - " + "مكتبة واجهات رسومية بلغة رنج")	# A GUI library in the Ring language
	})

	oLabel = new GUILabel(oAppKernel, 20, 40, 900, 22)
	oLabel.setText("F2: القوائم | F3: تبديل الاتجاه | F5: تبديل النوافذ | TAB: التنقل")	# Menus, switch direction, cycle windows, navigate
	oLabel.nFontSize = 14
	oLabel.nTextColor = GUI_COLOR_TEXT_DIM
	oAppEventManager.addWidget(oLabel)

	oStatusLabel = new GUIStatusBar(oAppKernel, 0, GUI_SCREEN_H - 30, GUI_SCREEN_W, 30)
	oStatusLabel.setText("جاهز")						# Ready
	oAppEventManager.addWidget(oStatusLabel)

	createFormWindow()
	createSettingsWindow()
	createNotesWindow()

func createFormWindow
	win = new GUIMovableWindow(oAppKernel, 20, 160, 430, 260, "بيانات المستخدم")	# User data
	win.nMaxBoundsY = 30
	win.nMaxBoundsB = 30
	win.addLabelEx(10, 8, "المعلومات الشخصية", 16, GUI_COLOR_PRIMARY_LIGHT)	# Personal information
	win.addLabel(10, 44, "الاسم")						# Name
	win.addTextBox(110, 40, 290, 28, "مستخدم 1")				# User 1
	aFormItems = [win.contentCount()]
	win.addLabel(10, 82, "البريد")						# Email
	win.addTextBox(110, 78, 290, 28, "user1@example.com")
	aFormItems + win.contentCount()
	win.addCheckbox(10, 124, "تفعيل الإشعارات", true)			# Enable notifications
	aFormItems + win.contentCount()
	win.addButton(10, 170, 110, 32, "حفظ", func { saveForm() })		# Save
	win.addButton(130, 170, 110, 32, "إغلاق", func { closeActiveWindow() })	# Close
	oWindowManager.addWindow(win)

func createSettingsWindow
	win = new GUIMovableWindow(oAppKernel, 470, 160, 300, 230, "الإعدادات")	# Settings
	win.nMaxBoundsY = 30
	win.nMaxBoundsB = 30
	win.addLabelEx(10, 8, "المظهر", 16, GUI_COLOR_PRIMARY_LIGHT)		# Appearance
	win.addCheckbox(10, 40, "الوضع الداكن", true)				# Dark mode
	win.addCheckbox(10, 66, "إظهار الشبكة", false)				# Show grid
	win.addCheckbox(10, 92, "الحفظ التلقائي", true)				# Auto save
	win.addButton(10, 140, 110, 32, "تطبيق", func { setStatus("تم تطبيق الإعدادات") })	# Apply / Settings applied
	oWindowManager.addWindow(win)

func createNotesWindow
	nCount = oWindowManager.count()
	win = new GUIMovableWindow(oAppKernel, 300 + (nCount % 5) * 30, 360 + (nCount % 5) * 20, 360, 210,
		"ملاحظات " + nCount)						# Notes
	win.nMaxBoundsY = 30
	win.nMaxBoundsB = 30
	win.addLabel(10, 10, "اكتب ملاحظاتك هنا")				# Write your notes here
	win.addTextBox(10, 40, 320, 28, "")
	win.addTextBox(10, 76, 320, 28, "")
	win.addButton(10, 120, 110, 32, "إغلاق", func { closeActiveWindow() })	# Close
	oWindowManager.addWindow(win)

func saveForm
	win = oWindowManager.getActiveWindow()
	cNotify = "لا"								# No
	if win.itemChecked(aFormItems[3]) cNotify = "نعم" ok			# Yes
	setStatus("تم الحفظ: " + win.itemText(aFormItems[1]) + " | " + win.itemText(aFormItems[2]) +
		" | الإشعارات: " + cNotify)						# Saved ... Notifications

func closeActiveWindow
	win = oWindowManager.getActiveWindow()
	if win = null return ok
	win.close()
	oWindowManager.removeWindow(win)

func switchLayout
	lAppRightToLeft = !lAppRightToLeft
	oAppEventManager.setRightToLeft(lAppRightToLeft)
	oWindowManager.setRightToLeft(lAppRightToLeft)
	oAppMenuBar.setRightToLeft(lAppRightToLeft)
	if lAppRightToLeft
		setStatus("من اليمين إلى اليسار")					# Right-to-left
	else
		setStatus("من اليسار إلى اليمين")					# Left-to-right
	ok

func setFontScale nScale
	oAppKernel.nFontScale = nScale
	oAppKernel.unloadFonts()

func setStatus cText
	oStatusLabel.setText(cText)
