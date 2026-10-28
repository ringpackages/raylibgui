# Menu item data

class GUIMenuItem

	cText = ""
	cItemType = GUI_MENUITEM_NORMAL
	lEnabled = true
	lChecked = false
	cShortcut = ""
	cOnClick = NULL
	oSubmenu = NULL
	nSubmenuIndex = 0		# Index into the menus list (for submenu items)

	func init cItemText, cType
		cText = cItemText
		cItemType = cType
		return self

	func setOnClick cHandler
		cOnClick = cHandler
		return self

	func setChecked lValue
		lChecked = lValue
		return self

	func setShortcut cKeys
		cShortcut = cKeys
		return self

	func setSubmenu oMenu
		oSubmenu = oMenu
		return self

	func setSubmenuIndex nIndex
		nSubmenuIndex = nIndex
		return self

	func isSeparator
		return cItemType = GUI_MENUITEM_SEPARATOR

	func displayHeight
		# Height used by the menus (separators are thinner)
		if isSeparator() return 10 ok
		return 26

	func getDisplayWidth
		# Width in characters
		if isSeparator() return 4 ok
		nChars = len(cText)
		if cItemType = GUI_MENUITEM_CHECKBOX
			nChars += 4		# [x] prefix
		ok
		if cItemType = GUI_MENUITEM_SUBMENU
			nChars += 3		# Arrow suffix
		ok
		if len(cShortcut) > 0
			nChars += len(cShortcut) + 4
		ok
		return nChars
