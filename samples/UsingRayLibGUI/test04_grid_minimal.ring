/*
	RayLibGUI Demo 4 - Minimal grid
*/

load "raylibgui.ring"

GUI_SCREEN_W = 800
GUI_SCREEN_H = 500

func main

	InitWindow(GUI_SCREEN_W, GUI_SCREEN_H, "RayLibGUI - Minimal Grid")
	SetTargetFPS(60)

	oKernel = new GUIKernel()
	oEventManager = new GUIEventManager(oKernel)

	# Simple label
	oLabel = new GUILabel(oKernel, 20, 20, 300, 24)
	oLabel.setText("Grid Test - Can you see this?")
	oLabel.nFontSize = 18
	oLabel.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	oEventManager.addWidget(oLabel)

	# Grid
	oGrid = new GUIGrid(oKernel, 20, 60, 500, 350)
	oGrid.lEditable = true
	oGrid.lShowRowNumbers = true
	oGrid.addColumn("Name", 150)
	oGrid.addColumn("Age", 60)
	oGrid.addColumn("City", 150)
	oGrid.addRow(["User 1", "30", "City A"])
	oGrid.addRow(["User 2", "25", "City B"])
	oGrid.addRow(["User 3", "35", "City C"])
	oEventManager.addWidget(oGrid)

	# Status bar
	oStatus = new GUIStatusBar(oKernel, 0, GUI_SCREEN_H - 28, GUI_SCREEN_W, 28)
	oStatus.setText("Minimal Grid Test - Arrows: Navigate | ENTER: Edit")
	oEventManager.addWidget(oStatus)

	oEventManager.setFocus(oGrid)

	while !WindowShouldClose()
		oEventManager.processInput()
		BeginDrawing()
			ClearBackground(GUI_COLOR_BG)
			oEventManager.drawAll()
		EndDrawing()
	end

	CloseWindow()
