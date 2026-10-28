/*
**  RayLibGUI MenuBar Demo
**  ============================
**  Demonstrates MenuBar, Menu, and MenuItem widgets.
**
**  Controls:
**    F2           - Activate menu bar
**    Left/Right   - Navigate between menus
**    Up/Down      - Navigate menu items
**    ENTER        - Select menu item
**    ESC          - Close menu
**    Mouse        - Click menus and items
*/

load "raylibgui.ring"

# ============================================
# Global Variables
# ============================================

oAppMenuBar = null
oStatusLabel = null
oContentLabel = null
lAppExit = false

# ============================================
# Main Program
# ============================================

InitWindow(GUI_SCREEN_W, GUI_SCREEN_H, "RayLibGUI - MenuBar Demo")
SetTargetFPS(60)

guiInitColors()

oAppKernel = new GUIKernel()
oAppEventManager = new GUIEventManager(oAppKernel)

buildMenuDemo()

# Main Loop
while !WindowShouldClose() and !lAppExit
	# Process keyboard for menu
	keyCode = GetKeyPressed()
	while keyCode != 0
		oAppMenuBar.handleKeyboard(keyCode)
		keyCode = GetKeyPressed()
	end

	# Process mouse - menu bar has priority
	mx = GetMouseX()
	my = GetMouseY()

	if IsMouseButtonPressed(MOUSE_LEFT_BUTTON)
		# Always let menu bar handle clicks first
		oAppMenuBar.handleMouse(mx, my)
	ok

	# Draw
	BeginDrawing()
		ClearBackground(GUI_COLOR_BG)
		oAppEventManager.drawAll()
		oAppMenuBar.draw()
	EndDrawing()
end

CloseWindow()

# ============================================
# Build Menu Demo Function
# ============================================

func buildMenuDemo
	# Title
	titleLbl = new GUILabel(oAppKernel, 20, 50, 500, 30)
	titleLbl.setText("MenuBar Demo - Press F2 or click menus")
	titleLbl.nFontSize = 24
	titleLbl.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	oAppEventManager.addWidget(titleLbl)

	# Menu Bar
	oAppMenuBar = new GUIMenuBar(oAppKernel, 0, 0, GUI_SCREEN_W, 28)

	# File Menu (index 1)
	oAppMenuBar.createMenu("File")
	oAppMenuBar.addMenuItemWithShortcut(1, "New", func { setStatus("New file created") }, "Ctrl+N")
	oAppMenuBar.addMenuItemWithShortcut(1, "Open...", func { setStatus("Open dialog") }, "Ctrl+O")

	# Recent Files submenu (level 2)
	recentIdx = oAppMenuBar.addSubmenu(1, "Recent Files")
	oAppMenuBar.addMenuItem(recentIdx, "Document1.txt", func { setStatus("Opening Document1.txt") })
	oAppMenuBar.addMenuItem(recentIdx, "Document2.txt", func { setStatus("Opening Document2.txt") })
	oAppMenuBar.addMenuItem(recentIdx, "Project.ring", func { setStatus("Opening Project.ring") })
	oAppMenuBar.addMenuSeparator(recentIdx)
	oAppMenuBar.addMenuItem(recentIdx, "Clear Recent", func { setStatus("Recent files cleared") })

	oAppMenuBar.addMenuSeparator(1)
	oAppMenuBar.addMenuItemWithShortcut(1, "Save", func { setStatus("File saved") }, "Ctrl+S")
	oAppMenuBar.addMenuItem(1, "Save As...", func { setStatus("Save As dialog") })

	# Export submenu (level 2)
	exportIdx = oAppMenuBar.addSubmenu(1, "Export")
	oAppMenuBar.addMenuItem(exportIdx, "Export as PDF", func { setStatus("Exporting as PDF...") })
	oAppMenuBar.addMenuItem(exportIdx, "Export as HTML", func { setStatus("Exporting as HTML...") })
	oAppMenuBar.addMenuItem(exportIdx, "Export as Text", func { setStatus("Exporting as Text...") })

	# Export > Image Formats submenu (level 3)
	imgFmtIdx = oAppMenuBar.addSubmenu(exportIdx, "Image Formats")
	oAppMenuBar.addMenuItem(imgFmtIdx, "PNG", func { setStatus("Export as PNG") })
	oAppMenuBar.addMenuItem(imgFmtIdx, "JPEG", func { setStatus("Export as JPEG") })
	oAppMenuBar.addMenuItem(imgFmtIdx, "SVG", func { setStatus("Export as SVG") })
	oAppMenuBar.addMenuItem(imgFmtIdx, "BMP", func { setStatus("Export as BMP") })

	# Export > Image Formats > Advanced submenu (level 4)
	advImgIdx = oAppMenuBar.addSubmenu(imgFmtIdx, "Advanced")
	oAppMenuBar.addMenuItem(advImgIdx, "TIFF (lossless)", func { setStatus("Export as TIFF") })
	oAppMenuBar.addMenuItem(advImgIdx, "WebP (web)", func { setStatus("Export as WebP") })
	oAppMenuBar.addMenuItem(advImgIdx, "ICO (icon)", func { setStatus("Export as ICO") })
	oAppMenuBar.addMenuItem(advImgIdx, "AVIF (modern)", func { setStatus("Export as AVIF") })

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

	# Edit > Paste Special submenu (level 2)
	pasteIdx = oAppMenuBar.addSubmenu(editIdx, "Paste Special")
	oAppMenuBar.addMenuItemWithShortcut(pasteIdx, "Paste", func { setStatus("Paste") }, "Ctrl+V")
	oAppMenuBar.addMenuItem(pasteIdx, "Paste as Plain Text", func { setStatus("Paste plain text") })
	oAppMenuBar.addMenuItem(pasteIdx, "Paste as HTML", func { setStatus("Paste HTML") })

	# Edit > Paste Special > From Clipboard submenu (level 3)
	clipIdx = oAppMenuBar.addSubmenu(pasteIdx, "From Clipboard")
	oAppMenuBar.addMenuItem(clipIdx, "Text Content", func { setStatus("Paste text from clipboard") })
	oAppMenuBar.addMenuItem(clipIdx, "Image Content", func { setStatus("Paste image from clipboard") })
	oAppMenuBar.addMenuItem(clipIdx, "File Path", func { setStatus("Paste file path from clipboard") })

	oAppMenuBar.addMenuSeparator(editIdx)

	# Edit > Find & Replace submenu (level 2)
	findIdx = oAppMenuBar.addSubmenu(editIdx, "Find & Replace")
	oAppMenuBar.addMenuItemWithShortcut(findIdx, "Find...", func { setStatus("Find dialog") }, "Ctrl+F")
	oAppMenuBar.addMenuItemWithShortcut(findIdx, "Replace...", func { setStatus("Replace dialog") }, "Ctrl+H")
	oAppMenuBar.addMenuItem(findIdx, "Find Next", func { setStatus("Find next") })
	oAppMenuBar.addMenuItem(findIdx, "Find Previous", func { setStatus("Find previous") })
	oAppMenuBar.addMenuSeparator(findIdx)
	oAppMenuBar.addMenuCheckbox(findIdx, "Case Sensitive", false, func { checkStatus("Case Sensitive") })
	oAppMenuBar.addMenuCheckbox(findIdx, "Whole Word", false, func { checkStatus("Whole Word") })
	oAppMenuBar.addMenuCheckbox(findIdx, "Use Regex", false, func { checkStatus("Use Regex") })
	oAppMenuBar.addMenuSeparator(findIdx)

	# Edit > Find & Replace > Search Scope submenu (level 3)
	scopeIdx = oAppMenuBar.addSubmenu(findIdx, "Search Scope")
	oAppMenuBar.addMenuItem(scopeIdx, "Current File", func { setStatus("Search: Current File") })
	oAppMenuBar.addMenuItem(scopeIdx, "All Open Files", func { setStatus("Search: All Open Files") })
	oAppMenuBar.addMenuItem(scopeIdx, "Entire Project", func { setStatus("Search: Entire Project") })
	oAppMenuBar.addMenuSeparator(scopeIdx)
	oAppMenuBar.addMenuCheckbox(scopeIdx, "Include Hidden", false, func { checkStatus("Include Hidden") })
	oAppMenuBar.addMenuCheckbox(scopeIdx, "Follow Symlinks", true, func { checkStatus("Follow Symlinks") })

	# Edit > Find & Replace > Search Scope > Filter By submenu (level 4)
	filterIdx = oAppMenuBar.addSubmenu(scopeIdx, "Filter By")
	oAppMenuBar.addMenuCheckbox(filterIdx, "File Extension", true, func { checkStatus("File Extension") })
	oAppMenuBar.addMenuCheckbox(filterIdx, "Modified Date", false, func { checkStatus("Modified Date") })
	oAppMenuBar.addMenuCheckbox(filterIdx, "File Size", false, func { checkStatus("File Size") })
	oAppMenuBar.addMenuCheckbox(filterIdx, "Content Type", true, func { checkStatus("Content Type") })

	oAppMenuBar.addMenuSeparator(editIdx)
	oAppMenuBar.addMenuItemWithShortcut(editIdx, "Select All", func { setStatus("Select All") }, "Ctrl+A")

	# View Menu
	oAppMenuBar.createMenu("View")
	viewIdx = oAppMenuBar.getMenuCount()
	oAppMenuBar.addMenuCheckbox(viewIdx, "Toolbar", true, func { checkStatus("Toolbar") })
	oAppMenuBar.addMenuCheckbox(viewIdx, "Status Bar", true, func { toggleStatusBar() })
	oAppMenuBar.addMenuCheckbox(viewIdx, "Line Numbers", false, func { checkStatus("Line Numbers") })
	oAppMenuBar.addMenuSeparator(viewIdx)

	# View > Zoom submenu (level 2)
	zoomIdx = oAppMenuBar.addSubmenu(viewIdx, "Zoom")
	oAppMenuBar.addMenuItemWithShortcut(zoomIdx, "Zoom In", func { setStatus("Zoom In") }, "Ctrl++")
	oAppMenuBar.addMenuItemWithShortcut(zoomIdx, "Zoom Out", func { setStatus("Zoom Out") }, "Ctrl+-")
	oAppMenuBar.addMenuSeparator(zoomIdx)
	oAppMenuBar.addMenuItem(zoomIdx, "50%", func { setStatus("Zoom: 50%") })
	oAppMenuBar.addMenuItem(zoomIdx, "100%", func { setStatus("Zoom: 100%") })
	oAppMenuBar.addMenuItem(zoomIdx, "150%", func { setStatus("Zoom: 150%") })
	oAppMenuBar.addMenuItem(zoomIdx, "200%", func { setStatus("Zoom: 200%") })

	oAppMenuBar.addMenuSeparator(viewIdx)

	# View > Layout submenu (level 2)
	layoutIdx = oAppMenuBar.addSubmenu(viewIdx, "Layout")
	oAppMenuBar.addMenuItem(layoutIdx, "Single Column", func { setStatus("Layout: Single Column") })
	oAppMenuBar.addMenuItem(layoutIdx, "Two Columns", func { setStatus("Layout: Two Columns") })
	oAppMenuBar.addMenuItem(layoutIdx, "Grid View", func { setStatus("Layout: Grid View") })
	oAppMenuBar.addMenuSeparator(layoutIdx)

	# View > Layout > Sidebar submenu (level 3)
	sidebarIdx = oAppMenuBar.addSubmenu(layoutIdx, "Sidebar")
	oAppMenuBar.addMenuItem(sidebarIdx, "Left", func { setStatus("Sidebar: Left") })
	oAppMenuBar.addMenuItem(sidebarIdx, "Right", func { setStatus("Sidebar: Right") })
	oAppMenuBar.addMenuItem(sidebarIdx, "Both", func { setStatus("Sidebar: Both") })
	oAppMenuBar.addMenuItem(sidebarIdx, "Hidden", func { setStatus("Sidebar: Hidden") })

	# View > Layout > Sidebar > Panels submenu (level 4)
	panelsIdx = oAppMenuBar.addSubmenu(sidebarIdx, "Panels")
	oAppMenuBar.addMenuCheckbox(panelsIdx, "Explorer", true, func { checkStatus("Explorer") })
	oAppMenuBar.addMenuCheckbox(panelsIdx, "Search", true, func { checkStatus("Search") })
	oAppMenuBar.addMenuCheckbox(panelsIdx, "Git", false, func { checkStatus("Git") })
	oAppMenuBar.addMenuCheckbox(panelsIdx, "Extensions", false, func { checkStatus("Extensions") })
	oAppMenuBar.addMenuCheckbox(panelsIdx, "Debug", false, func { checkStatus("Debug") })

	# Tools Menu
	oAppMenuBar.createMenu("Tools")
	toolsIdx = oAppMenuBar.getMenuCount()
	oAppMenuBar.addMenuItem(toolsIdx, "Terminal", func { setStatus("Open Terminal") })
	oAppMenuBar.addMenuItem(toolsIdx, "Build Project", func { setStatus("Building project...") })
	oAppMenuBar.addMenuSeparator(toolsIdx)

	# Tools > Preferences submenu (level 2)
	prefsIdx = oAppMenuBar.addSubmenu(toolsIdx, "Preferences")

	# Tools > Preferences > Theme submenu (level 3)
	themeIdx = oAppMenuBar.addSubmenu(prefsIdx, "Theme")
	oAppMenuBar.addMenuItem(themeIdx, "Dark (Default)", func { setStatus("Theme: Dark") })
	oAppMenuBar.addMenuItem(themeIdx, "Light", func { setStatus("Theme: Light") })
	oAppMenuBar.addMenuItem(themeIdx, "High Contrast", func { setStatus("Theme: High Contrast") })

	# Tools > Preferences > Theme > Custom Colors submenu (level 4)
	colorsIdx = oAppMenuBar.addSubmenu(themeIdx, "Custom Colors")
	oAppMenuBar.addMenuItem(colorsIdx, "Background...", func { setStatus("Set background color") })
	oAppMenuBar.addMenuItem(colorsIdx, "Foreground...", func { setStatus("Set foreground color") })
	oAppMenuBar.addMenuItem(colorsIdx, "Accent...", func { setStatus("Set accent color") })
	oAppMenuBar.addMenuItem(colorsIdx, "Reset to Default", func { setStatus("Colors reset") })

	# Tools > Preferences > Font submenu (level 3)
	fontIdx = oAppMenuBar.addSubmenu(prefsIdx, "Font")
	oAppMenuBar.addMenuItem(fontIdx, "Consolas", func { setStatus("Font: Consolas") })
	oAppMenuBar.addMenuItem(fontIdx, "Fira Code", func { setStatus("Font: Fira Code") })
	oAppMenuBar.addMenuItem(fontIdx, "JetBrains Mono", func { setStatus("Font: JetBrains Mono") })
	oAppMenuBar.addMenuItem(fontIdx, "Source Code Pro", func { setStatus("Font: Source Code Pro") })

	oAppMenuBar.addMenuCheckbox(prefsIdx, "Auto-Save", true, func { checkStatus("Auto-Save") })
	oAppMenuBar.addMenuCheckbox(prefsIdx, "Word Wrap", false, func { checkStatus("Word Wrap") })

	# Help Menu
	oAppMenuBar.createMenu("Help")
	helpIdx = oAppMenuBar.getMenuCount()
	oAppMenuBar.addMenuItemWithShortcut(helpIdx, "Documentation", func { setStatus("Opening documentation...") }, "F1")
	oAppMenuBar.addMenuItem(helpIdx, "Keyboard Shortcuts", func { setStatus("Showing shortcuts...") })
	oAppMenuBar.addMenuSeparator(helpIdx)
	oAppMenuBar.addMenuItem(helpIdx, "About", func { setStatus("RayLibGUI package for the Ring programming language") })

	# Content area
	contentFrame = new GUIFrame(oAppKernel, 20, 100, GUI_SCREEN_W - 40, GUI_SCREEN_H - 180)
	contentFrame.nBgColor = GUI_COLOR_PANEL
	contentFrame.nCornerRadius = 8
	oAppEventManager.addWidget(contentFrame)

	oContentLabel = new GUILabel(oAppKernel, 40, 120, 500, 30)
	oContentLabel.setText("Select a menu item to see its action")
	oContentLabel.nFontSize = 16
	oAppEventManager.addWidget(oContentLabel)

	instructionsLbl = new GUILabel(oAppKernel, 40, 160, 600, 20)
	instructionsLbl.setText("F2: Activate menu | Arrow keys: Navigate | Enter: Select | ESC: Close")
	instructionsLbl.nFontSize = 14
	instructionsLbl.nTextColor = GUI_COLOR_TEXT_DIM
	oAppEventManager.addWidget(instructionsLbl)

	# Status Bar
	oStatusLabel = new GUIStatusBar(oAppKernel, 0, GUI_SCREEN_H - 28, GUI_SCREEN_W, 28)
	oStatusLabel.setText("Ready")
	oAppEventManager.addWidget(oStatusLabel)

func setStatus msg
	oStatusLabel.setText(msg)
	oContentLabel.setText("Action: " + msg)

func checkStatus cName
	# Show the new state of the activated checkbox item
	cState = "Off"
	if oAppMenuBar.getLastItem().lChecked cState = "On" ok
	setStatus(cName + ": " + cState)

func toggleStatusBar
	oStatusLabel.lVisible = oAppMenuBar.getLastItem().lChecked
	checkStatus("Status Bar")
