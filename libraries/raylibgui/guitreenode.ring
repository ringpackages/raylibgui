# Tree node data

class GUITreeNode

	cText = ""
	aChildren = []
	lExpanded = false
	oParent = NULL
	vData = NULL		# User data (any value)
	nLevel = 0
	cIcon = ""

	func init cNodeText
		cText = cNodeText
		aChildren = []
		return self

	func addChild oNode
		oNode.oParent = ref(self)
		oNode.nLevel = nLevel + 1
		add(aChildren, ref(oNode))
		return oNode

	func addChildText cNodeText
		# Use a local variable (ref() of a temporary object passed as a parameter isn't shared)
		oNode = new GUITreeNode(cNodeText)
		return addChild(oNode)

	func text
		return cText

	func hasChildren
		return len(aChildren) > 0

	func childCount
		return len(aChildren)

	func toggle
		lExpanded = !lExpanded

	func expand
		lExpanded = true

	func collapse
		lExpanded = false

	func expandAll
		lExpanded = true
		nChildrenLen = len(aChildren)
		for nChild = 1 to nChildrenLen
			aChildren[nChild].expandAll()
		next

	func collapseAll
		lExpanded = false
		nChildrenLen = len(aChildren)
		for nChild = 1 to nChildrenLen
			aChildren[nChild].collapseAll()
		next
