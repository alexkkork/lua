# Premium Hub Roblox UI Library

This repository contains the Lua UI library (`Universal.lua`) plus a Next.js dashboard that helps you compose
metadata (tabs/sections/elements) and export ready-to-run example scripts.

## Roblox Library

- `Universal.lua` bundles everything (Window, Tabs, Sections, Elements, Theme/Save/Loader modules).
- `Library.ActionBinder` is the new way to register reusable callbacks. Example:

```lua
local Library = LibraryBundle()
local ActionBinder = Library.ActionBinder

ActionBinder:Register("KillAura", function()
    -- your logic here
end)
```

- In `example.lua` we define helper builders (`addScriptedButton`, etc.) and demonstrate metadata-driven tabs plus
  automatic ActionBinder resolution.

## Web Dashboard (Next.js)

Located in [`dashboard/`](dashboard/):

1. Install dependencies:
   ```bash
   cd dashboard
   npm install
   ```
2. Start the dev server:
   ```bash
   npm run dev
   ```
3. Open `http://localhost:3000`. You can:
   - Edit hub metadata (title, folder, keybind).
   - Add tabs → sections → elements, specifying action names.
   - Copy the JSON schema or generated `example.lua` snippet (already wired to `ActionBinder:Resolve`).

The dashboard currently ships with metadata + schema preview. Upcoming iterations will support downloading a
fully bundled `Universal.lua` with your schema baked in.

## Adding Actions

Whether you build the UI manually or via the dashboard:

```lua
ActionBinder:Register("TeleportTo", function(destination)
    print("Teleport to:", destination)
end)
```

Elements referencing `Action = "TeleportTo"` will automatically invoke that callback (with any slider/dropdown/text
arguments passed through).

## Development Notes

- After editing Lua modules, run the bundler from the repo root:
  ```bash
  python3 bundler.py
  ```
- Tailwind config/content lives under `dashboard/`.
- The builder uses Zustand for schema state and `lib/codegen.ts` to produce Lua snippets.

Feel free to expand the dashboard forms or the ActionBinder registry with your own workflows. PRs welcome!


