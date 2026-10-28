# Screen size (Define them again before creating the kernel to use another size)
GUI_SCREEN_W = 1024
GUI_SCREEN_H = 700

# Event types
GUI_EVT_NONE  = 0
GUI_EVT_KEY   = 1
GUI_EVT_MOUSE = 2
GUI_EVT_CHAR  = 3

# Menu item types
GUI_MENUITEM_NORMAL    = "normal"
GUI_MENUITEM_SEPARATOR = "separator"
GUI_MENUITEM_CHECKBOX  = "checkbox"
GUI_MENUITEM_SUBMENU   = "submenu"

# Movable window content items
GUI_CONTENT_LABEL    = "label"
GUI_CONTENT_BUTTON   = "button"
GUI_CONTENT_CHECKBOX = "checkbox"
GUI_CONTENT_TEXTBOX  = "textbox"

# Content item fields: [cType, nRelX, nRelY, nWidth, nHeight, cText, extra...]
#   label    extra: nFontSize, nColor
#   button   extra: cHandler
#   checkbox extra: lChecked
GUI_ITEM_TYPE   = 1
GUI_ITEM_X      = 2
GUI_ITEM_Y      = 3
GUI_ITEM_WIDTH  = 4
GUI_ITEM_HEIGHT = 5
GUI_ITEM_TEXT   = 6
GUI_ITEM_EXTRA  = 7
GUI_ITEM_COLOR  = 8

# Resize edges
GUI_RESIZE_NONE   = 0
GUI_RESIZE_RIGHT  = 1
GUI_RESIZE_BOTTOM = 2
GUI_RESIZE_CORNER = 3

# Color palette (Dark theme) - guiInitColors() restores these values
GUI_COLOR_BG            = RAYLIBColor(30, 33, 40, 255)
GUI_COLOR_PANEL         = RAYLIBColor(42, 46, 56, 255)
GUI_COLOR_PANEL_LIGHT   = RAYLIBColor(52, 57, 70, 255)
GUI_COLOR_BORDER        = RAYLIBColor(60, 65, 80, 255)
GUI_COLOR_BORDER_FOCUS  = RAYLIBColor(100, 149, 237, 255)
GUI_COLOR_TEXT          = RAYLIBColor(220, 223, 228, 255)
GUI_COLOR_TEXT_DIM      = RAYLIBColor(140, 145, 155, 255)
GUI_COLOR_PRIMARY       = RAYLIBColor(66, 133, 244, 255)
GUI_COLOR_PRIMARY_LIGHT = RAYLIBColor(100, 165, 255, 255)
GUI_COLOR_PRIMARY_DARK  = RAYLIBColor(45, 100, 200, 255)
GUI_COLOR_ACCENT        = RAYLIBColor(52, 199, 89, 255)
GUI_COLOR_DANGER        = RAYLIBColor(220, 70, 70, 255)
GUI_COLOR_INPUT_BG      = RAYLIBColor(35, 38, 47, 255)
GUI_COLOR_INPUT_BORDER  = RAYLIBColor(70, 75, 90, 255)
GUI_COLOR_BUTTON        = RAYLIBColor(55, 60, 75, 255)
GUI_COLOR_BUTTON_HOVER  = RAYLIBColor(70, 78, 98, 255)
GUI_COLOR_BUTTON_PRESS  = RAYLIBColor(45, 50, 62, 255)
GUI_COLOR_SELECT        = RAYLIBColor(66, 133, 244, 200)
GUI_COLOR_SELECT_TEXT   = RAYLIBColor(255, 255, 255, 255)

# Arabic letter forms (Unicode presentation forms) for U+0621 ... U+064A
# [nFinal, nInitial, nMedial] - 0 means no such form (the letter doesn't join on that side)
# The isolated form is the letter itself
GUI_ARABIC_FORMS = [
	[0, 0, 0],		# U+0621
	[65154, 0, 0],		# U+0622
	[65156, 0, 0],		# U+0623
	[65158, 0, 0],		# U+0624
	[65160, 0, 0],		# U+0625
	[65162, 65163, 65164],		# U+0626
	[65166, 0, 0],		# U+0627
	[65168, 65169, 65170],		# U+0628
	[65172, 0, 0],		# U+0629
	[65174, 65175, 65176],		# U+062A
	[65178, 65179, 65180],		# U+062B
	[65182, 65183, 65184],		# U+062C
	[65186, 65187, 65188],		# U+062D
	[65190, 65191, 65192],		# U+062E
	[65194, 0, 0],		# U+062F
	[65196, 0, 0],		# U+0630
	[65198, 0, 0],		# U+0631
	[65200, 0, 0],		# U+0632
	[65202, 65203, 65204],		# U+0633
	[65206, 65207, 65208],		# U+0634
	[65210, 65211, 65212],		# U+0635
	[65214, 65215, 65216],		# U+0636
	[65218, 65219, 65220],		# U+0637
	[65222, 65223, 65224],		# U+0638
	[65226, 65227, 65228],		# U+0639
	[65230, 65231, 65232],		# U+063A
	[0, 0, 0],		# U+063B
	[0, 0, 0],		# U+063C
	[0, 0, 0],		# U+063D
	[0, 0, 0],		# U+063E
	[0, 0, 0],		# U+063F
	[1600, 1600, 1600],		# U+0640
	[65234, 65235, 65236],		# U+0641
	[65238, 65239, 65240],		# U+0642
	[65242, 65243, 65244],		# U+0643
	[65246, 65247, 65248],		# U+0644
	[65250, 65251, 65252],		# U+0645
	[65254, 65255, 65256],		# U+0646
	[65258, 65259, 65260],		# U+0647
	[65262, 0, 0],		# U+0648
	[65264, 0, 0],		# U+0649
	[65266, 65267, 65268] 		# U+064A
]

# Lam-Alef ligatures: [nAlef, nIsolated, nFinal]
GUI_ARABIC_LAMALEF = [
	[1570, 65269, 65270],		# Alef with Madda
	[1571, 65271, 65272],		# Alef with Hamza above
	[1573, 65273, 65274],		# Alef with Hamza below
	[1575, 65275, 65276]		# Alef
]
