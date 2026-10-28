# Hierarchical tree control

class GUITreeView from GUIWidget

	aRootNodes = []
	aVisibleNodes = []
	nSelectedIndex = 1
	nScrollOffset = 0
	nItemHeight = 24
	nIndentWidth = 20
	nCornerRadius = 4

	nNodeColor = NULL
	nSelectedBgColor = NULL
	nSelectedTextColor = NULL
	nExpanderColor = NULL

	func init oGUIKernel, nPosX, nPosY, nSizeW, nSizeH
		super.init(oGUIKernel, nPosX, nPosY, nSizeW, nSizeH)
		aRootNodes = []
		aVisibleNodes = []
		nNodeColor = GUI_COLOR_TEXT
		nSelectedBgColor = GUI_COLOR_SELECT
		nSelectedTextColor = GUI_COLOR_SELECT_TEXT
		nExpanderColor = GUI_COLOR_PRIMARY_LIGHT
		return self

	func addRootNode oNode
		oNode.nLevel = 0
		add(aRootNodes, ref(oNode))
		updateVisibleNodes()
		return oNode

	func addRootText cNodeText
		oNode = new GUITreeNode(cNodeText)
		return addRootNode(oNode)

	func updateVisibleNodes
		# Call it after expanding/collapsing nodes or adding children
		aVisibleNodes = []
		nRootsLen = len(aRootNodes)
		for nRoot = 1 to nRootsLen
			addNodeToVisible(aRootNodes[nRoot])
		next
		nVisibleLen = len(aVisibleNodes)
		if nSelectedIndex > nVisibleLen
			nSelectedIndex = nVisibleLen
		ok
		if nSelectedIndex < 1 and nVisibleLen > 0
			nSelectedIndex = 1
		ok

	func addNodeToVisible oNode
		add(aVisibleNodes, ref(oNode))
		if oNode.lExpanded
			nChildrenLen = len(oNode.aChildren)
			for nChild = 1 to nChildrenLen
				addNodeToVisible(oNode.aChildren[nChild])
			next
		ok

	func pageSize
		return floor((nHeight - 4) / nItemHeight)

	func draw
		if !lVisible return ok
		drawInputFrame(nCornerRadius)

		oKernel.guiScissorBegin(nX + 2, nY + 2, nWidth - 4, nHeight - 4)
		nVisCount = pageSize()
		adjustScroll(nVisCount)
		nVisibleLen = len(aVisibleNodes)
		for nRow = 1 to nVisCount
			nNode = nScrollOffset + nRow
			if nNode > nVisibleLen exit ok
			drawNode(aVisibleNodes[nNode], nY + 2 + (nRow - 1) * nItemHeight, nNode = nSelectedIndex)
		next
		oKernel.guiScissorEnd()

	func drawNode oNode, nNodeY, lSelected
		if lSelected
			oKernel.guiDrawRect(nX + 2, nNodeY, nWidth - 4, nItemHeight, nSelectedBgColor)
		ok

		nExpanderX = expanderX(oNode)
		if oNode.hasChildren()
			cExpander = "[+]"
			if oNode.lExpanded cExpander = "[-]" ok
			oKernel.guiDrawText(cExpander, nExpanderX, nNodeY + 4, 14, nExpanderColor)
		ok

		nColor = nNodeColor
		if lSelected nColor = nSelectedTextColor ok

		# Icon and text after the expander (on its left side for right-to-left tree views)
		nOffset = oNode.nLevel * nIndentWidth + 8 + 28
		if len(oNode.cIcon) > 0
			oKernel.guiDrawText(oNode.cIcon, partX(nOffset, 20), nNodeY + 4, 14, nColor)
			nOffset += 20
		ok
		nTextWidth = oKernel.guiMeasureText(oNode.cText, 14)
		oKernel.guiDrawText(oNode.cText, partX(nOffset, nTextWidth), nNodeY + 4, 14, nColor)

	func expanderX oNode
		# X of the [+]/[-] expander of a node
		return partX(oNode.nLevel * nIndentWidth + 8, 24)

	func adjustScroll nVisCount
		if nSelectedIndex > nScrollOffset + nVisCount
			nScrollOffset = nSelectedIndex - nVisCount
		ok
		if nSelectedIndex <= nScrollOffset
			nScrollOffset = nSelectedIndex - 1
		ok
		if nScrollOffset > len(aVisibleNodes) - nVisCount
			nScrollOffset = len(aVisibleNodes) - nVisCount
		ok
		if nScrollOffset < 0 nScrollOffset = 0 ok

	func handleEvent oEvent
		nVisibleLen = len(aVisibleNodes)
		if nVisibleLen = 0 return ok

		if oEvent.nType = GUI_EVT_KEY
			nKey = visualKey(oEvent.nKey)
			if nKey = KEY_UP and nSelectedIndex > 1
				nSelectedIndex -= 1
			ok
			if nKey = KEY_DOWN and nSelectedIndex < nVisibleLen
				nSelectedIndex += 1
			ok
			if nKey = KEY_HOME
				nSelectedIndex = 1
			ok
			if nKey = KEY_END
				nSelectedIndex = nVisibleLen
			ok
			if nKey = KEY_PAGE_UP
				nSelectedIndex = guiClamp(nSelectedIndex - pageSize(), 1, nVisibleLen)
			ok
			if nKey = KEY_PAGE_DOWN
				nSelectedIndex = guiClamp(nSelectedIndex + pageSize(), 1, nVisibleLen)
			ok
			if nKey = KEY_LEFT
				# Collapse the node or go to the parent
				oNode = ref(aVisibleNodes[nSelectedIndex])
				if oNode.lExpanded and oNode.hasChildren()
					oNode.collapse()
					updateVisibleNodes()
				but oNode.oParent != NULL
					selectNode(oNode.oParent)
				ok
			ok
			if nKey = KEY_RIGHT
				# Expand the node or go to the first child
				oNode = ref(aVisibleNodes[nSelectedIndex])
				if oNode.hasChildren()
					if !oNode.lExpanded
						oNode.expand()
						updateVisibleNodes()
					else
						nSelectedIndex += 1
					ok
				ok
			ok
			if guiIsActivateKey(nKey)
				oNode = ref(aVisibleNodes[nSelectedIndex])
				if oNode.hasChildren()
					oNode.toggle()
					updateVisibleNodes()
				ok
			ok
		ok

		if oEvent.nType = GUI_EVT_MOUSE
			nClickIndex = nScrollOffset + floor((oEvent.nMouseY - nY - 2) / nItemHeight) + 1
			if nClickIndex >= 1 and nClickIndex <= nVisibleLen
				oNode = ref(aVisibleNodes[nClickIndex])
				nExpanderX = expanderX(oNode)
				if oEvent.nMouseX >= nExpanderX and oEvent.nMouseX < nExpanderX + 24 and
				   oNode.hasChildren()
					oNode.toggle()
					updateVisibleNodes()
					selectNode(oNode)
					return
				ok
				nSelectedIndex = nClickIndex
			ok
		ok

	func handleWheel nDelta
		if nDelta > 0 and nSelectedIndex > 1
			nSelectedIndex -= 1
		but nDelta < 0 and nSelectedIndex < len(aVisibleNodes)
			nSelectedIndex += 1
		ok

	func getSelectedNode
		if nSelectedIndex >= 1 and nSelectedIndex <= len(aVisibleNodes)
			return ref(aVisibleNodes[nSelectedIndex])
		ok
		return NULL

	func selectNode oNode
		nVisibleLen = len(aVisibleNodes)
		for nNode = 1 to nVisibleLen
			if aVisibleNodes[nNode] = oNode
				nSelectedIndex = nNode
				return
			ok
		next

	func expandAll
		nRootsLen = len(aRootNodes)
		for nRoot = 1 to nRootsLen
			aRootNodes[nRoot].expandAll()
		next
		updateVisibleNodes()

	func collapseAll
		nRootsLen = len(aRootNodes)
		for nRoot = 1 to nRootsLen
			aRootNodes[nRoot].collapseAll()
		next
		updateVisibleNodes()
