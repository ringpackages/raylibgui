---
title: Getting started
lead: Install the package, see what it makes and write the first program.
---

## Install

Install the package with **RingPM**, the Ring package manager, in one step:

```bash
ringpm install raylibgui from ringpackages
```

## Screen shots

![Screen Shot 1](img/raylibgui_shot1.png)

![Screen Shot 2](img/raylibgui_shot2.png)

### Arabic samples

Arabic text and the right-to-left layout (`test10_arabic_text.ring`):

![Screen Shot 3](img/raylibgui_shot3.png)

Arabic menus and movable windows in the right-to-left layout (`test11_arabic_windows.ring`):

![Screen Shot 4](img/raylibgui_shot4.png)

## Quick start

```ring
load "raylibgui.ring"

func main

	InitWindow(GUI_SCREEN_W, GUI_SCREEN_H, "RayLibGUI")
	SetTargetFPS(60)

	oKernel = new GUIKernel()
	oEventManager = new GUIEventManager(oKernel)

	oName = new GUITextBox(oKernel, 20, 20, 240, 28)
	oName.setText("Ring")
	oEventManager.addWidget(oName)

	oButton = new GUIButton(oKernel, 20, 60, 100, 34)
	oButton.setText("Hello")
	oButton.setOnClick(func { ? "Clicked!" })
	oEventManager.addWidget(oButton)

	while !WindowShouldClose()
		oEventManager.processInput()
		BeginDrawing()
			ClearBackground(GUI_COLOR_BG)
			oEventManager.drawAll()
		EndDrawing()
	end

	CloseWindow()
```

## Notes

- To use another screen size, define `GUI_SCREEN_W` and `GUI_SCREEN_H` after loading the library and before creating the kernel.
- Event handlers (`setOnClick()`, menu items, window buttons) are anonymous functions (or function names). Use global variables (for example `oStatusLabel`) to access widgets from these handlers.
- `addWidget()`, `addWindow()`, `addChild()` and `addRootNode()` keep a reference to the object, so pass a variable (not a `new` expression) and you can change the widget later using the same variable.
- Widgets are drawn in the order they are added (add frames/panels before the widgets on top of them).
- Text is stored as UTF-8 and the cursor moves by whole characters. The RayLib default font draws Latin characters only: use `oKernel.loadFont()` with a font file to display other characters (see Fonts below).
- If you read the keyboard yourself (like `test06` and `test07`), send `GetCharPressed()` codepoints to `GUIWindowManager.handleCharInput()`.

