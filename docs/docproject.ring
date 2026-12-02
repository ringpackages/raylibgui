# The documentation of RayLibGUI, made with ringdoc:
#
#     cd docs
#     ringdoc build
#     ringdoc pdf
#     ringdoc check

aDocProject = [
	:name = "RayLibGUI",
	:tagline = "GUI widgets using RayLib",
	:logo = "R",
	:description = "A dark-themed GUI widget toolkit written in Ring on top of RayLib: buttons, text boxes, lists, grids, menus, tree views and movable windows, with Arabic and right-to-left support",
	:footer = "RayLibGUI - GUI widgets for Ring, made with ringdoc.",
	:source = "src",
	:output = "site",
	:root = "..",
	:pages = [
		["index","Overview","Start"],
		["getting-started","Getting started","Start"],
		["fonts-rtl","Fonts and right-to-left","Start"],
		["samples","Samples","Start"],
		["api-core","Kernel, events and functions","API reference"],
		["api-widgets","Widgets, grid, menus and trees","API reference"],
		["api-windows","Movable windows","API reference"]
	]
]
