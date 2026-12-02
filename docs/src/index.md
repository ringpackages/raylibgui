---
title: Overview
lead: A dark-themed widget toolkit for Ring on top of RayLib, with Arabic and right-to-left support.
---

## Introduction

RayLibGUI is a GUI widgets library written in Ring on top of RayLib (the RingRayLib extension).

It provides a dark-themed widget toolkit (buttons, text boxes, lists, grids, menus, tree views, movable windows, etc.) with keyboard and mouse support, while keeping full access to RayLib drawing functions in the same window.

## Features

- Event manager with focus management (TAB / Shift+TAB), hover tracking, mouse clicks, drag and wheel
- Widgets: Frame, Window, Label, Button, TextBox, CheckBox, ListBox, ComboBox, ProgressBar, Spinner, Slider, TabControl, Grid, StatusBar
- Menu bar with dropdown menus, nested submenus, checkbox items, separators and shortcuts (keyboard: F2)
- Tree view with expandable nodes
- Data grid with row numbers, scrolling and inline cell editing
- Movable windows (drag, resize, minimize, maximize, close) managed by a window manager (z-order)
- Customizable colors (theme) using the `GUI_COLOR_*` globals and the widget color attributes
- Text input using the system keyboard layout (Shift and CAPS LOCK included), stored as UTF-8
- Font files (TTF/OTF) for all the widgets, with Arabic support: joined letters and right-to-left text (the Changa font is included)
- Right-to-left layout for the widgets (mirrored positions, right-aligned text, menus and grids from the right)

## Where to go next

- [Getting started](getting-started.html): install, screenshots, the first program and notes.
- [Fonts and right-to-left](fonts-rtl.html): font files, Arabic text and the right-to-left layout.
- [Samples](samples.html): the 11 programs of the package.
- API reference: [Kernel, events and functions](api-core.html), [Widgets, grid, menus and trees](api-widgets.html), [Movable windows](api-windows.html).

## License

MIT License. The included Changa font is licensed under the SIL Open Font License 1.1.
