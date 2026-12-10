# Cappricano / DEX RE UI Lib: How-To

This is a reference for the `Lib` module from the DEX RE code. I checked the API against the source, but I haven't run every function, so the "unverified" notes at the end matter.

## What it is

`Lib.lua` is the internal UI toolkit that DEX uses. It provides windows, buttons, labels, a code editor, scroll bars, checkboxes, dropdowns, color pickers, context menus, and prompt dialogs. It's built on normal Roblox GUI objects, so anything you make with it is still a `Frame`, `TextButton`, and so on underneath.

It is not a standalone library. The file returns a loader table with three functions:

| Field | What it does |
|---|---|
| `InitDeps(data)` | Passes in the core objects the library reads (services, settings, theme, and so on) |
| `Main()` | Builds and returns the `Lib` table with all the widgets |
| `InitAfterMain()` | Used by the full DEX app. You don't need it for a small script |

## Setup

Every script needs these steps, in this order:

1. **Load the file** with `loadstring(game:HttpGet(URL))()`. Use the **raw** GitHub URL, not the blob page.
2. **Build the `Settings` table** with the theme (copy the one from the demo script).
3. **Call `Mod.InitDeps({...})`** with `Main`, `Apps`, `Settings`, `API`, `RMD`, `env`, `service`, `plr`, `create`, and `createSimple`. The demo has a working version of each one.
4. **Call `Lib = Mod.Main()`** to get the widget table.
5. **Call `Lib.Window.Init()`** once, before creating any windows.

If you skip step 3 or leave out `Main.DisplayOrders`, you'll get nil-index errors.

## Windows

```lua
local win = Lib.Window.new()
win:SetTitle("My Window")
win:Resize(560, 380)
win:Add(someWidget, "Name")   -- parents the widget into the window; the name is optional
win:Show()
```

| Method | Purpose |
|---|---|
| `SetTitle(text)` | Sets the title bar text |
| `Resize(w, h)` | Sets the size in pixels |
| `Add(obj, name)` | Adds a widget or Roblox GUI object. If you give a name, it's stored in `win.Elements[name]` |
| `GetElement(obj, name)` | Looks up a stored element |
| `Show()` / `Close()` | Opens or closes the window |
| `SetMinimized(bool)` | Minimizes or restores the window |
| `IsVisible()` | Returns whether the window is open |

The window has built-in minimize and close buttons.

## Widgets

Each widget is created with `Lib.<Name>.new()` and then configured like a normal Roblox object. Property writes are forwarded to the underlying GUI object, so `button.Text = "x"` sets `TextButton.Text`.

**Button**
```lua
local b = Lib.Button.new()
b.Text = "Click"
b.Size = UDim2.new(1, -20, 0, 30)
b.Position = UDim2.fromOffset(10, 10)
b.Parent = somePage          -- or win:Add(b)
b.OnClick:Connect(function() print("clicked") end)
b:SetDisabled(true)           -- greys it out
```
Events: `OnClick`, `OnDown`, `OnUp`. They fire for mouse buttons 1 by default. `AllowedButtons` controls which mouse buttons count.

**Label**
```lua
local l = Lib.Label.new()
l.Text = "Hello"
l.Size = UDim2.new(1, -20, 0, 24)
l.Position = UDim2.fromOffset(10, 10)
l.Parent = somePage
```

**Frame**
A plain container: `Lib.Frame.new()`, with the same property forwarding as the others.

**CodeFrame** (the editor)
```lua
local editor = Lib.CodeFrame.new()
editor.Frame.Parent = somePage
editor.Frame.Size = UDim2.new(1, -10, 1, -66)
editor:SetText("print('hi')")
local code = editor:GetText()
```
It has syntax highlighting, search, and selection. The actual GUI object is `editor.Frame`, which is what you parent and size.

**Other widgets in the list:** `Checkbox`, `DropDown`, `ColorPicker`, `ColorSequenceEditor`, `NumberSequenceEditor`, `BrickColorPicker`, `ViewportTextBox`, `ScrollBar`, `ContextMenu`, `Set`, `Signal`, `IconMap`. The names are confirmed in the key list, but I haven't checked their constructor arguments, so look them up in the source before using them.

**Helper functions:** `Lib.ShowInputPrompt`, `Lib.SaveAsPrompt`, `Lib.ShowModifyValueDialog`, `Lib.ViewTableDetail`, `Lib.ViewFunctionDetail`, `Lib.ReadFile`, `Lib.LoadCustomAsset`, `Lib.FastWait`, `Lib.CheckMouseInGui`.

## Theme

The library reads colors from `Settings.Theme`. Any widget you create will use these values:

- `Main1`, `Main2`: window and panel backgrounds
- `Button`, `ButtonHover`, `ButtonPress`: button states
- `Text`, `PlaceholderText`: text colors
- `Outline1`, `Outline2`, `Outline3`, `TextBox`, `Menu`, `Highlight`, `ListSelection`, `Important`
- `Syntax`: a sub-table of colors for `CodeFrame` (Keyword, String, Comment, and so on)

Missing keys cause errors, so copy the full theme from the demo script and change only the colors you want.

## Tabs

The library has no tab widget. The demo builds tabs from `Lib.Button` and plain `Frame`s:

1. Make one button per tab across the top.
2. Make one page `Frame` per tab, and `Visible = false` for all but the first.
3. In each button's `OnClick`, hide every page and show the one you want.

## Gotchas

- **Load order:** `Lib.Window.Init()` must come before any `Window.new()`.
- **Raw URL only.** The GitHub page URL returns HTML, not Lua.
- **`loadstring` and `HttpGet` need an executor.** Plain Studio doesn't have them.
- **Missing theme keys** raise errors inside widgets, not at load time.
- **Don't rely on `FindFirstChildWhichIsA`** to locate a specific widget. Keep the returned object, as the demo does.

## What I haven't verified

- The constructor arguments for `Checkbox`, `DropDown`, `ColorPicker`, `ViewportTextBox`, and `ScrollBar`
- Whether `Lib.Window.new()` accepts any options
- Any `Set` or `IconMap` usage beyond the constructor names

For any of these, the fastest way to check is to find `Lib.<Name> = (function()` in the source and read the `new` function.
