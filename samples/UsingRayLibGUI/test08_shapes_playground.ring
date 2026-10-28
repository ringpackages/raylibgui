# ==============================================
# Shape Playground Demo
# Demonstrates mixing GUI framework widgets with
# direct RayLib drawing (shapes, colors, animation)
# ==============================================

load "raylibgui.ring"

GUI_SCREEN_W = 1024
GUI_SCREEN_H = 620

# ---- Global widgets ----
oAppKernel = null
oAppEventManager = null
oAppMenuBar = null
oStatusLabel = null

# Shape controls
oCmbShape = null
oTxtWidth = null
oTxtHeight = null
oTxtRotation = null
oSpinSides = null
oSliderRed = null
oSliderGreen = null
oSliderBlue = null
oChkFilled = null
oChkOutline = null
oChkAnimate = null
oChkShowGrid = null
oSpinThickness = null
oSpinSpeed = null
oLblColorPreview = null
oLblShapeInfo = null
oBtnDraw = null
oBtnClear = null
oBtnRandom = null
oBtnCenter = null

# Panels and labels
oPanelControls = null
oPanelCanvas = null
oLblTitle = null
oLblShape = null
oLblDimensions = null
oLblColor = null
oLblOptions = null
oLblColorR = null
oLblColorG = null
oLblColorB = null
oLblRotation = null
oLblSides = null
oLblThickness = null
oLblSpeed = null
oLblHeightDim = null
oLblWidthX = null
oSepColorFrame = null
oSepOptionsFrame = null

# Canvas state
nCanvasX = 310
nCanvasY = 36
nCanvasW = 700
nCanvasH = 546

# Shape list (drawn shapes persist)
aShapes = []

# Animation state
nAnimAngle = 0.0
nAnimScale = 1.0
nAnimScaleDir = 1

# Application state
lAppExit = false
nViewMenu = 0			# Index of the View menu (Show Grid and Animate items)
cAppMessage = ""		# Temporary status bar message
nAppMessageUntil = 0

# ============================================
# Main Program
# ============================================

InitWindow(GUI_SCREEN_W, GUI_SCREEN_H, "RayLibGUI - Shape Playground")
SetTargetFPS(60)

guiInitColors()

oAppKernel = new GUIKernel()
oAppEventManager = new GUIEventManager(oAppKernel)

buildApp()

# Main Loop
while !WindowShouldClose() and !lAppExit
	oAppEventManager.processInput()

	# Update animation
	updateAnimation()

	# Keep the View menu checkbox items in step with the option check boxes
	oAppMenuBar.aMenus[nViewMenu].aItems[1].lChecked = oChkShowGrid.lChecked
	oAppMenuBar.aMenus[nViewMenu].aItems[2].lChecked = oChkAnimate.lChecked

	# Update status and color preview
	updateStatus()
	if oLblColorPreview != null
		oLblColorPreview.nBgColor = getShapeColor()
	ok

	BeginDrawing()
		ClearBackground(GUI_COLOR_BG)

		# Draw canvas area first (behind GUI)
		drawCanvas()

		# Draw GUI widgets on top (the menu bar is drawn last)
		oAppEventManager.drawAll()

	EndDrawing()
end

CloseWindow()

# ============================================
# Animation Update
# ============================================

func updateAnimation
	if oChkAnimate = null return ok
	if oChkAnimate.lChecked
		spd = oSpinSpeed.nValue
		nAnimAngle += spd * GetFrameTime() * 60
		if nAnimAngle >= 360 nAnimAngle -= 360 ok

		nAnimScale += nAnimScaleDir * 0.005 * spd
		if nAnimScale > 1.3
			nAnimScaleDir = -1
		ok
		if nAnimScale < 0.7
			nAnimScaleDir = 1
		ok
	ok

# ============================================
# Draw Canvas Area
# ============================================

func drawCanvas
	# Canvas background
	DrawRectangle(nCanvasX, nCanvasY, nCanvasW, nCanvasH, RAYLIBColor(15, 18, 28, 255))
	DrawRectangleLines(nCanvasX, nCanvasY, nCanvasW, nCanvasH, RAYLIBColor(60, 70, 100, 255))

	# Grid overlay
	if oChkShowGrid != null
		if oChkShowGrid.lChecked
			drawCanvasGrid()
		ok
	ok

	# Scissor clip to canvas
	BeginScissorMode(nCanvasX, nCanvasY, nCanvasW, nCanvasH)

	# Draw persisted shapes
	for i = 1 to len(aShapes)
		drawShapeFromData(aShapes[i])
	next

	# Draw live preview shape
	drawLiveShape()

	EndScissorMode()

	# Canvas label
	DrawText("Canvas", nCanvasX + 8, nCanvasY + 4, 12, RAYLIBColor(60, 70, 100, 255))

	# Crosshair at center
	cx = nCanvasX + nCanvasW / 2
	cy = nCanvasY + nCanvasH / 2
	DrawLine(cx - 8, cy, cx + 8, cy, RAYLIBColor(80, 90, 120, 255))
	DrawLine(cx, cy - 8, cx, cy + 8, RAYLIBColor(80, 90, 120, 255))

# ============================================
# Draw Canvas Grid
# ============================================

func drawCanvasGrid
	gridCol = RAYLIBColor(30, 35, 50, 255)
	step = 40
	gx = nCanvasX
	while gx < nCanvasX + nCanvasW
		DrawLine(gx, nCanvasY, gx, nCanvasY + nCanvasH, gridCol)
		gx += step
	end
	gy = nCanvasY
	while gy < nCanvasY + nCanvasH
		DrawLine(nCanvasX, gy, nCanvasX + nCanvasW, gy, gridCol)
		gy += step
	end

# ============================================
# Get Shape Color from Sliders
# ============================================

func getShapeColor
	r = 100
	g = 150
	b = 255
	if oSliderRed != null r = oSliderRed.nValue ok
	if oSliderGreen != null g = oSliderGreen.nValue ok
	if oSliderBlue != null b = oSliderBlue.nValue ok
	return RAYLIBColor(r, g, b, 255)

# ============================================
# Get Current Shape Parameters
# ============================================

func getShapeParams
	params = []

	# Shape type from combo
	shapeIdx = 1
	if oCmbShape != null shapeIdx = oCmbShape.nSelectedIndex ok

	# Dimensions
	sw = 120
	sh = 80
	if oTxtWidth != null
		val = number(oTxtWidth.cText)
		if val > 0 sw = val ok
	ok
	if oTxtHeight != null
		val = number(oTxtHeight.cText)
		if val > 0 sh = val ok
	ok

	# Rotation
	rot = 0
	if oTxtRotation != null
		rot = number(oTxtRotation.cText)
	ok

	# Sides (for polygon)
	sides = 5
	if oSpinSides != null sides = oSpinSides.nValue ok

	# Thickness
	thick = 2
	if oSpinThickness != null thick = oSpinThickness.nValue ok

	# Options
	filled = true
	outline = false
	animate = false
	if oChkFilled != null filled = oChkFilled.lChecked ok
	if oChkOutline != null outline = oChkOutline.lChecked ok
	if oChkAnimate != null animate = oChkAnimate.lChecked ok

	# Color
	col = getShapeColor()

	# Center position
	cx = nCanvasX + nCanvasW / 2
	cy = nCanvasY + nCanvasH / 2

	add(params, shapeIdx)   # 1
	add(params, sw)         # 2
	add(params, sh)         # 3
	add(params, rot)        # 4
	add(params, sides)      # 5
	add(params, thick)      # 6
	add(params, filled)     # 7
	add(params, outline)    # 8
	add(params, animate)    # 9
	add(params, col)        # 10
	add(params, cx)         # 11
	add(params, cy)         # 12

	return params

# ============================================
# Draw Live Shape (preview in center)
# ============================================

func drawLiveShape
	p = getShapeParams()
	shapeIdx = p[1]
	sw = p[2]
	sh = p[3]
	rot = p[4]
	sides = p[5]
	thick = p[6]
	filled = p[7]
	outline = p[8]
	animate = p[9]
	col = p[10]
	cx = p[11]
	cy = p[12]

	# Apply animation
	if animate
		rot += nAnimAngle
		sw = floor(sw * nAnimScale)
		sh = floor(sh * nAnimScale)
	ok

	drawShapeAt(shapeIdx, cx, cy, sw, sh, rot, sides, thick, filled, outline, col)

# ============================================
# Draw a Shape at Position
# ============================================

func drawShapeAt shapeIdx, cx, cy, sw, sh, rot, sides, thick, filled, outline, col

	switch shapeIdx
	on 1   # Rectangle
		rx = cx - sw / 2
		ry = cy - sh / 2
		if filled
			DrawRectangle(rx, ry, sw, sh, col)
		ok
		if outline
			for t = 1 to thick
				DrawRectangleLines(rx - t + 1, ry - t + 1, sw + (t-1)*2, sh + (t-1)*2,
					col)
			next
		ok
		if filled = false and outline = false
			DrawRectangle(rx, ry, sw, sh, col)
		ok

	on 2   # Circle
		radius = sw / 2
		segments = 36
		angleStep = 2 * 3.14159 / segments
		if filled
			for seg = 0 to segments - 1
				a1 = seg * angleStep
				a2 = (seg + 1) * angleStep
				lx1 = cx + radius * cos(a1)
				ly1 = cy + radius * sin(a1)
				lx2 = cx + radius * cos(a2)
				ly2 = cy + radius * sin(a2)
				DrawTriangle(
					Vector2(cx, cy),
					Vector2(lx2, ly2),
					Vector2(lx1, ly1), col)
			next
		ok
		if outline
			for t = 1 to thick
				cRad = radius + t - 1
				for seg = 0 to segments - 1
					a1 = seg * angleStep
					a2 = (seg + 1) * angleStep
					lx1 = cx + cRad * cos(a1)
					ly1 = cy + cRad * sin(a1)
					lx2 = cx + cRad * cos(a2)
					ly2 = cy + cRad * sin(a2)
					DrawLine(lx1, ly1, lx2, ly2, col)
				next
			next
		ok
		if filled = false and outline = false
			for seg = 0 to segments - 1
				a1 = seg * angleStep
				a2 = (seg + 1) * angleStep
				lx1 = cx + radius * cos(a1)
				ly1 = cy + radius * sin(a1)
				lx2 = cx + radius * cos(a2)
				ly2 = cy + radius * sin(a2)
				DrawTriangle(
					Vector2(cx, cy),
					Vector2(lx2, ly2),
					Vector2(lx1, ly1), col)
			next
		ok

	on 3   # Ellipse
		rx = sw / 2
		ry = sh / 2
		segments = 36
		angleStep = 2 * 3.14159 / segments
		if filled
			# Draw filled ellipse as triangle fan using lines
			for seg = 0 to segments - 1
				a1 = seg * angleStep
				a2 = (seg + 1) * angleStep
				ex1 = cx + rx * cos(a1)
				ey1 = cy + ry * sin(a1)
				ex2 = cx + rx * cos(a2)
				ey2 = cy + ry * sin(a2)
				DrawTriangle(
					Vector2(cx, cy),
					Vector2(ex2, ey2),
					Vector2(ex1, ey1), col)
			next
		ok
		if outline
			for seg = 0 to segments - 1
				a1 = seg * angleStep
				a2 = (seg + 1) * angleStep
				ex1 = cx + rx * cos(a1)
				ey1 = cy + ry * sin(a1)
				ex2 = cx + rx * cos(a2)
				ey2 = cy + ry * sin(a2)
				DrawLineEx(Vector2(ex1, ey1), Vector2(ex2, ey2), thick, col)
			next
		ok
		if filled = false and outline = false
			for seg = 0 to segments - 1
				a1 = seg * angleStep
				a2 = (seg + 1) * angleStep
				ex1 = cx + rx * cos(a1)
				ey1 = cy + ry * sin(a1)
				ex2 = cx + rx * cos(a2)
				ey2 = cy + ry * sin(a2)
				DrawTriangle(
					Vector2(cx, cy),
					Vector2(ex2, ey2),
					Vector2(ex1, ey1), col)
			next
		ok

	on 4   # Triangle
		# Equilateral triangle fitting in sw x sh
		x1 = cx
		y1 = cy - sh / 2
		x2 = cx + sw / 2
		y2 = cy + sh / 2
		x3 = cx - sw / 2
		y3 = cy + sh / 2
		if filled
			# Fill using two winding orders to ensure visibility
			DrawTriangle(
				Vector2(x1, y1),
				Vector2(x2, y2),
				Vector2(x3, y3), col)
			DrawTriangle(
				Vector2(x1, y1),
				Vector2(x3, y3),
				Vector2(x2, y2), col)
		ok
		if outline or filled
			# Always draw outline for triangle visibility
			DrawLineEx(Vector2(x1, y1), Vector2(x2, y2), thick, col)
			DrawLineEx(Vector2(x2, y2), Vector2(x3, y3), thick, col)
			DrawLineEx(Vector2(x3, y3), Vector2(x1, y1), thick, col)
		ok
		if filled = false and outline = false
			DrawLineEx(Vector2(x1, y1), Vector2(x2, y2), 2, col)
			DrawLineEx(Vector2(x2, y2), Vector2(x3, y3), 2, col)
			DrawLineEx(Vector2(x3, y3), Vector2(x1, y1), 2, col)
		ok

	on 5   # Line
		x1 = cx - sw / 2
		y1 = cy
		x2 = cx + sw / 2
		y2 = cy
		# Apply rotation to line endpoints
		rad = rot * 3.14159 / 180
		cosA = cos(rad)
		sinA = sin(rad)
		dx1 = -sw / 2
		dy1 = 0
		dx2 = sw / 2
		dy2 = 0
		nx1 = cx + dx1 * cosA - dy1 * sinA
		ny1 = cy + dx1 * sinA + dy1 * cosA
		nx2 = cx + dx2 * cosA - dy2 * sinA
		ny2 = cy + dx2 * sinA + dy2 * cosA
		DrawLineEx(Vector2(nx1, ny1), Vector2(nx2, ny2), thick, col)

	on 6   # Polygon
		if sides < 3 sides = 3 ok
		polyRad = sw / 2
		polyAngle = 2 * 3.14159 / sides
		rotRad = rot * 3.14159 / 180
		if filled
			# Draw filled polygon as triangle fan
			for seg = 0 to sides - 1
				a1 = seg * polyAngle + rotRad - 3.14159 / 2
				a2 = (seg + 1) * polyAngle + rotRad - 3.14159 / 2
				px1 = cx + polyRad * cos(a1)
				py1 = cy + polyRad * sin(a1)
				px2 = cx + polyRad * cos(a2)
				py2 = cy + polyRad * sin(a2)
				DrawTriangle(
					Vector2(cx, cy),
					Vector2(px2, py2),
					Vector2(px1, py1), col)
			next
		ok
		if outline
			for seg = 0 to sides - 1
				a1 = seg * polyAngle + rotRad - 3.14159 / 2
				a2 = (seg + 1) * polyAngle + rotRad - 3.14159 / 2
				px1 = cx + polyRad * cos(a1)
				py1 = cy + polyRad * sin(a1)
				px2 = cx + polyRad * cos(a2)
				py2 = cy + polyRad * sin(a2)
				DrawLineEx(Vector2(px1, py1), Vector2(px2, py2), thick, col)
			next
		ok
		if filled = false and outline = false
			for seg = 0 to sides - 1
				a1 = seg * polyAngle + rotRad - 3.14159 / 2
				a2 = (seg + 1) * polyAngle + rotRad - 3.14159 / 2
				px1 = cx + polyRad * cos(a1)
				py1 = cy + polyRad * sin(a1)
				px2 = cx + polyRad * cos(a2)
				py2 = cy + polyRad * sin(a2)
				DrawTriangle(
					Vector2(cx, cy),
					Vector2(px2, py2),
					Vector2(px1, py1), col)
			next
		ok

	on 7   # Ring (donut shape) - draw as thick circle outline
		innerR = sw / 2 - thick * 3
		if innerR < 5 innerR = 5 ok
		outerR = sw / 2
		# Draw ring as many concentric circles
		segments = 48
		angleStep = 2 * 3.14159 / segments
		r = innerR
		while r <= outerR
			for seg = 0 to segments - 1
				a1 = seg * angleStep
				a2 = (seg + 1) * angleStep
				rx1 = cx + r * cos(a1)
				ry1 = cy + r * sin(a1)
				rx2 = cx + r * cos(a2)
				ry2 = cy + r * sin(a2)
				DrawLine(rx1, ry1, rx2, ry2, col)
			next
			r += 1
		end

	on 8   # Star (draw as two overlapping triangles)
		drawStar(cx, cy, sw / 2, sh / 3, 5, rot, col, filled)

	off

# ============================================
# Draw Star Shape
# ============================================

func drawStar cx, cy, outerR, innerR, points, rot, col, filled
	# Draw a star using lines between outer/inner points
	angleStep = 360.0 / points
	halfStep = angleStep / 2.0
	rad = 3.14159 / 180

	prev_x = 0
	prev_y = 0
	first_x = 0
	first_y = 0

	for i = 0 to points - 1
		# Outer point
		outerAngle = (i * angleStep + rot - 90) * rad
		ox = cx + outerR * cos(outerAngle)
		oy = cy + outerR * sin(outerAngle)

		# Inner point
		innerAngle = (i * angleStep + halfStep + rot - 90) * rad
		ix = cx + innerR * cos(innerAngle)
		iy = cy + innerR * sin(innerAngle)

		if i = 0
			first_x = ox
			first_y = oy
		else
			DrawLineEx(Vector2(prev_x, prev_y), Vector2(ox, oy), 2, col)
		ok

		DrawLineEx(Vector2(ox, oy), Vector2(ix, iy), 2, col)
		prev_x = ix
		prev_y = iy
	next

	# Close the star
	DrawLineEx(Vector2(prev_x, prev_y), Vector2(first_x, first_y), 2, col)

# ============================================
# Draw Shape from Saved Data
# ============================================

func drawShapeFromData data
	shapeIdx = data[1]
	cx = data[2]
	cy = data[3]
	sw = data[4]
	sh = data[5]
	rot = data[6]
	sides = data[7]
	thick = data[8]
	filled = data[9]
	outline = data[10]
	col = data[11]
	drawShapeAt(shapeIdx, cx, cy, sw, sh, rot, sides, thick, filled, outline, col)

# ============================================
# Update Status Info
# ============================================

func updateStatus
	if oStatusLabel = null return ok
	if oCmbShape = null return ok

	shapeNames = ["Rectangle", "Circle", "Ellipse", "Triangle", "Line", "Polygon", "Ring", "Star"]
	idx = oCmbShape.nSelectedIndex
	sName = "Rectangle"
	if idx >= 1 and idx <= len(shapeNames) sName = shapeNames[idx] ok

	col = getShapeColor()

	info = "Shape: " + sName + "  |  Size: " + oTxtWidth.cText + "x" + oTxtHeight.cText
	info += "  |  Shapes drawn: " + len(aShapes)
	if GetTime() < nAppMessageUntil
		info = cAppMessage
	ok
	oStatusLabel.setText(info)

	# Update info label
	if oLblShapeInfo != null
		oLblShapeInfo.setText(sName + " " + oTxtWidth.cText + "x" + oTxtHeight.cText)
	ok

# ============================================
# Build Application
# ============================================

func buildApp

	# ---- Menu Bar ----
	buildMenuBar()
	oAppEventManager.addWidget(oAppMenuBar)

	# ---- Left Control Panel ----
	oPanelControls = new GUIFrame(oAppKernel, 4, 36, 300, 546)
	oPanelControls.nBgColor = RAYLIBColor(24, 28, 40, 255)
	oPanelControls.nCornerRadius = 4
	oAppEventManager.addWidget(oPanelControls)

	# -- Shape Selection --
	py = 46
	oLblShape = new GUILabel(oAppKernel, 14, py, 120, 20)
	oLblShape.setText("Shape Type")
	oLblShape.nFontSize = 14
	oLblShape.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	oAppEventManager.addWidget(oLblShape)

	py += 22
	oCmbShape = new GUIComboBox(oAppKernel, 14, py, 280, 28)
	oCmbShape.addItem("Rectangle")
	oCmbShape.addItem("Circle")
	oCmbShape.addItem("Ellipse")
	oCmbShape.addItem("Triangle")
	oCmbShape.addItem("Line")
	oCmbShape.addItem("Polygon")
	oCmbShape.addItem("Ring")
	oCmbShape.addItem("Star")
	oAppEventManager.addWidget(oCmbShape)

	# -- Dimensions --
	py += 38
	oLblDimensions = new GUILabel(oAppKernel, 14, py, 120, 20)
	oLblDimensions.setText("Dimensions")
	oLblDimensions.nFontSize = 14
	oLblDimensions.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	oAppEventManager.addWidget(oLblDimensions)

	py += 22
	oLblWidthX = new GUILabel(oAppKernel, 14, py + 4, 30, 20)
	oLblWidthX.setText("W:")
	oLblWidthX.nFontSize = 13
	oLblWidthX.nTextColor = GUI_COLOR_TEXT_DIM
	oAppEventManager.addWidget(oLblWidthX)

	oTxtWidth = new GUITextBox(oAppKernel, 38, py, 80, 28)
	oTxtWidth.setText("160")
	oAppEventManager.addWidget(oTxtWidth)

	oLblHeightDim = new GUILabel(oAppKernel, 128, py + 4, 30, 20)
	oLblHeightDim.setText("H:")
	oLblHeightDim.nFontSize = 13
	oLblHeightDim.nTextColor = GUI_COLOR_TEXT_DIM
	oAppEventManager.addWidget(oLblHeightDim)

	oTxtHeight = new GUITextBox(oAppKernel, 150, py, 80, 28)
	oTxtHeight.setText("120")
	oAppEventManager.addWidget(oTxtHeight)

	# -- Rotation --
	py += 36
	oLblRotation = new GUILabel(oAppKernel, 14, py + 4, 50, 20)
	oLblRotation.setText("Rot:")
	oLblRotation.nFontSize = 13
	oLblRotation.nTextColor = GUI_COLOR_TEXT_DIM
	oAppEventManager.addWidget(oLblRotation)

	oTxtRotation = new GUITextBox(oAppKernel, 48, py, 60, 28)
	oTxtRotation.setText("0")
	oAppEventManager.addWidget(oTxtRotation)

	oLblSides = new GUILabel(oAppKernel, 120, py + 4, 50, 20)
	oLblSides.setText("Sides:")
	oLblSides.nFontSize = 13
	oLblSides.nTextColor = GUI_COLOR_TEXT_DIM
	oAppEventManager.addWidget(oLblSides)

	oSpinSides = new GUISpinner(oAppKernel, 168, py, 126, 28)
	oSpinSides.nMinValue = 3
	oSpinSides.nMaxValue = 20
	oSpinSides.setValue(5)
	oAppEventManager.addWidget(oSpinSides)

	# -- Color Section --
	py += 40
	oSepColorFrame = new GUIFrame(oAppKernel, 14, py, 280, 1)
	oSepColorFrame.nBgColor = GUI_COLOR_BORDER
	oAppEventManager.addWidget(oSepColorFrame)

	py += 8
	oLblColor = new GUILabel(oAppKernel, 14, py, 80, 20)
	oLblColor.setText("Color")
	oLblColor.nFontSize = 14
	oLblColor.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	oAppEventManager.addWidget(oLblColor)

	# Color preview box
	oLblColorPreview = new GUIFrame(oAppKernel, 260, py - 2, 34, 18)
	oLblColorPreview.nBgColor = RAYLIBColor(100, 150, 255, 255)
	oLblColorPreview.nCornerRadius = 3
	oAppEventManager.addWidget(oLblColorPreview)

	py += 24
	oLblColorR = new GUILabel(oAppKernel, 14, py + 2, 20, 16)
	oLblColorR.setText("R")
	oLblColorR.nFontSize = 12
	oLblColorR.nTextColor = RAYLIBColor(255, 100, 100, 255)
	oAppEventManager.addWidget(oLblColorR)

	oSliderRed = new GUISlider(oAppKernel, 32, py, 200, 20)
	oSliderRed.nMinValue = 0
	oSliderRed.nMaxValue = 255
	oSliderRed.setValue(100)
	oAppEventManager.addWidget(oSliderRed)

	py += 26
	oLblColorG = new GUILabel(oAppKernel, 14, py + 2, 20, 16)
	oLblColorG.setText("G")
	oLblColorG.nFontSize = 12
	oLblColorG.nTextColor = RAYLIBColor(100, 255, 100, 255)
	oAppEventManager.addWidget(oLblColorG)

	oSliderGreen = new GUISlider(oAppKernel, 32, py, 200, 20)
	oSliderGreen.nMinValue = 0
	oSliderGreen.nMaxValue = 255
	oSliderGreen.setValue(150)
	oAppEventManager.addWidget(oSliderGreen)

	py += 26
	oLblColorB = new GUILabel(oAppKernel, 14, py + 2, 20, 16)
	oLblColorB.setText("B")
	oLblColorB.nFontSize = 12
	oLblColorB.nTextColor = RAYLIBColor(100, 140, 255, 255)
	oAppEventManager.addWidget(oLblColorB)

	oSliderBlue = new GUISlider(oAppKernel, 32, py, 200, 20)
	oSliderBlue.nMinValue = 0
	oSliderBlue.nMaxValue = 255
	oSliderBlue.setValue(255)
	oAppEventManager.addWidget(oSliderBlue)

	# -- Options Section --
	py += 30
	oSepOptionsFrame = new GUIFrame(oAppKernel, 14, py, 280, 1)
	oSepOptionsFrame.nBgColor = GUI_COLOR_BORDER
	oAppEventManager.addWidget(oSepOptionsFrame)

	py += 8
	oLblOptions = new GUILabel(oAppKernel, 14, py, 80, 20)
	oLblOptions.setText("Options")
	oLblOptions.nFontSize = 14
	oLblOptions.nTextColor = GUI_COLOR_PRIMARY_LIGHT
	oAppEventManager.addWidget(oLblOptions)

	py += 24
	oChkFilled = new GUICheckBox(oAppKernel, 14, py, 130, 22)
	oChkFilled.setText("Filled")
	oChkFilled.lChecked = true
	oAppEventManager.addWidget(oChkFilled)

	oChkOutline = new GUICheckBox(oAppKernel, 150, py, 140, 22)
	oChkOutline.setText("Outline")
	oAppEventManager.addWidget(oChkOutline)

	py += 28
	oChkAnimate = new GUICheckBox(oAppKernel, 14, py, 130, 22)
	oChkAnimate.setText("Animate")
	oAppEventManager.addWidget(oChkAnimate)

	oChkShowGrid = new GUICheckBox(oAppKernel, 150, py, 140, 22)
	oChkShowGrid.setText("Show Grid")
	oChkShowGrid.lChecked = true
	oAppEventManager.addWidget(oChkShowGrid)

	py += 28
	oLblThickness = new GUILabel(oAppKernel, 14, py + 4, 60, 20)
	oLblThickness.setText("Thick:")
	oLblThickness.nFontSize = 13
	oLblThickness.nTextColor = GUI_COLOR_TEXT_DIM
	oAppEventManager.addWidget(oLblThickness)

	oSpinThickness = new GUISpinner(oAppKernel, 68, py, 100, 26)
	oSpinThickness.nMinValue = 1
	oSpinThickness.nMaxValue = 10
	oSpinThickness.setValue(2)
	oAppEventManager.addWidget(oSpinThickness)

	oLblSpeed = new GUILabel(oAppKernel, 178, py + 4, 50, 20)
	oLblSpeed.setText("Spd:")
	oLblSpeed.nFontSize = 13
	oLblSpeed.nTextColor = GUI_COLOR_TEXT_DIM
	oAppEventManager.addWidget(oLblSpeed)

	oSpinSpeed = new GUISpinner(oAppKernel, 210, py, 84, 26)
	oSpinSpeed.nMinValue = 1
	oSpinSpeed.nMaxValue = 10
	oSpinSpeed.setValue(2)
	oAppEventManager.addWidget(oSpinSpeed)

	# -- Action Buttons --
	py += 38
	oBtnDraw = new GUIButton(oAppKernel, 14, py, 136, 32)
	oBtnDraw.setText("Stamp Shape")
	oBtnDraw.nBtnColor = RAYLIBColor(40, 160, 90, 255)
	oBtnDraw.nBtnHoverColor = RAYLIBColor(60, 190, 110, 255)
	oBtnDraw.nTextColor = WHITE
	oBtnDraw.cOnClick = func {
		p = getShapeParams()
		shapeData = [p[1], p[11], p[12], p[2], p[3], p[4], p[5], p[6], p[7], p[8], p[10]]
		add(aShapes, shapeData)
		showMessage("Stamped shape! Total: " + len(aShapes))
	}
	oAppEventManager.addWidget(oBtnDraw)

	oBtnRandom = new GUIButton(oAppKernel, 158, py, 136, 32)
	oBtnRandom.setText("Random Shape")
	oBtnRandom.nBtnColor = RAYLIBColor(140, 90, 180, 255)
	oBtnRandom.nBtnHoverColor = RAYLIBColor(160, 110, 200, 255)
	oBtnRandom.nTextColor = WHITE
	oBtnRandom.cOnClick = func {
		addRandomShape()
	}
	oAppEventManager.addWidget(oBtnRandom)

	py += 38
	oBtnClear = new GUIButton(oAppKernel, 14, py, 136, 32)
	oBtnClear.setText("Clear Canvas")
	oBtnClear.nBtnColor = GUI_COLOR_DANGER
	oBtnClear.nBtnHoverColor = RAYLIBColor(240, 90, 90, 255)
	oBtnClear.nTextColor = WHITE
	oBtnClear.cOnClick = func {
		aShapes = []
		showMessage("Canvas cleared!")
	}
	oAppEventManager.addWidget(oBtnClear)

	oBtnCenter = new GUIButton(oAppKernel, 158, py, 136, 32)
	oBtnCenter.setText("Reset Values")
	oBtnCenter.nBtnColor = RAYLIBColor(90, 110, 160, 255)
	oBtnCenter.nBtnHoverColor = RAYLIBColor(110, 130, 180, 255)
	oBtnCenter.nTextColor = WHITE
	oBtnCenter.cOnClick = func { resetValues() }
	oAppEventManager.addWidget(oBtnCenter)

	# -- Shape Info --
	py += 40
	oLblShapeInfo = new GUILabel(oAppKernel, 14, py, 280, 20)
	oLblShapeInfo.nFontSize = 12
	oLblShapeInfo.nTextColor = GUI_COLOR_TEXT_DIM
	oAppEventManager.addWidget(oLblShapeInfo)

	# ---- Status Bar ----
	oStatusLabel = new GUIStatusBar(oAppKernel, 0, GUI_SCREEN_H - 28, GUI_SCREEN_W, 28)
	showMessage("Shape Playground - Select a shape, adjust parameters, see live preview!")
	oAppEventManager.addWidget(oStatusLabel)

	# Focus on shape combo
	oAppEventManager.setFocusByIndex(3)

# ============================================
# Build Menu Bar
# ============================================

func buildMenuBar
	oAppMenuBar = new GUIMenuBar(oAppKernel, 0, 0, GUI_SCREEN_W, 28)

	# File menu
	oAppMenuBar.createMenu("File")
	fIdx = len(oAppMenuBar.aMenus)
	oAppMenuBar.addMenuItem(fIdx, "Clear Canvas", func {
		aShapes = []
		showMessage("Canvas cleared!")
	})
	oAppMenuBar.addMenuItem(fIdx, "Reset Values", func { resetValues() })
	oAppMenuBar.addMenuSeparator(fIdx)
	oAppMenuBar.addMenuItem(fIdx, "Exit", func { lAppExit = true })

	# Shapes menu
	oAppMenuBar.createMenu("Shapes")
	sIdx = len(oAppMenuBar.aMenus)
	oAppMenuBar.addMenuItem(sIdx, "Rectangle", func { oCmbShape.nSelectedIndex = 1 })
	oAppMenuBar.addMenuItem(sIdx, "Circle", func { oCmbShape.nSelectedIndex = 2 })
	oAppMenuBar.addMenuItem(sIdx, "Ellipse", func { oCmbShape.nSelectedIndex = 3 })
	oAppMenuBar.addMenuItem(sIdx, "Triangle", func { oCmbShape.nSelectedIndex = 4 })
	oAppMenuBar.addMenuItem(sIdx, "Line", func { oCmbShape.nSelectedIndex = 5 })
	oAppMenuBar.addMenuItem(sIdx, "Polygon", func { oCmbShape.nSelectedIndex = 6 })
	oAppMenuBar.addMenuItem(sIdx, "Ring", func { oCmbShape.nSelectedIndex = 7 })
	oAppMenuBar.addMenuItem(sIdx, "Star", func { oCmbShape.nSelectedIndex = 8 })

	# View menu
	oAppMenuBar.createMenu("View")
	vIdx = len(oAppMenuBar.aMenus)
	nViewMenu = vIdx
	oAppMenuBar.addMenuCheckbox(vIdx, "Show Grid", true, func {
		oChkShowGrid.lChecked = oAppMenuBar.getLastItem().lChecked
	})
	oAppMenuBar.addMenuCheckbox(vIdx, "Animate", false, func {
		oChkAnimate.lChecked = oAppMenuBar.getLastItem().lChecked
	})

	# Help menu
	oAppMenuBar.createMenu("Help")
	hIdx = len(oAppMenuBar.aMenus)
	oAppMenuBar.addMenuItem(hIdx, "About Shape Playground", func {
		showMessage("Shape Playground - RayLibGUI widgets mixed with RayLib drawing")
	})

# ============================================
# Add Random Shape to Canvas
# ============================================

func addRandomShape
	shapeTypes = 8
	sIdx = (random(100) % shapeTypes) + 1

	rx = nCanvasX + 60 + (random(100) % (nCanvasW - 120))
	ry = nCanvasY + 60 + (random(100) % (nCanvasH - 120))

	sw = 40 + (random(100) % 140)
	sh = 40 + (random(100) % 100)

	rot = random(100) % 360
	sides = 3 + (random(100) % 8)
	thick = 1 + (random(100) % 4)

	r = random(100) % 256
	g = random(100) % 256
	b = random(100) % 256
	col = RAYLIBColor(r, g, b, 200)

	filled = true
	outline = false
	if random(100) % 3 = 0
		filled = false
		outline = true
	ok

	shapeData = [sIdx, rx, ry, sw, sh, rot, sides, thick, filled, outline, col]
	add(aShapes, shapeData)
	showMessage("Random shape added! Total: " + len(aShapes))

# ============================================
# Helpers
# ============================================

func showMessage cMessage
	cAppMessage = cMessage
	nAppMessageUntil = GetTime() + 3

func resetValues
	oTxtWidth.setText("160")
	oTxtHeight.setText("120")
	oTxtRotation.setText("0")
	oSpinSides.setValue(5)
	oSliderRed.setValue(100)
	oSliderGreen.setValue(150)
	oSliderBlue.setValue(255)
	oChkFilled.lChecked = true
	oChkOutline.lChecked = false
	oChkAnimate.lChecked = false
	oSpinThickness.setValue(2)
	oSpinSpeed.setValue(2)
	nAnimAngle = 0
	nAnimScale = 1.0
	showMessage("Values reset!")
