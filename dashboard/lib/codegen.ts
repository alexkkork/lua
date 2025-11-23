import { BuilderSnapshot, ElementSchema, ElementType } from "./schema";

const escapeLuaString = (value: string) => value.replace(/\\/g, "\\\\").replace(/"/g, '\\"');

const formatOptions = (items: string[] = []) => `{ ${items.map((item) => `"${escapeLuaString(item)}"`).join(", ")} }`;

const resolver = (action?: string) =>
  action && action.trim().length > 0
    ? `ActionBinder:Resolve("${escapeLuaString(action)}")`
    : "function(...) --[[ TODO: implement ]] end";

const elementWriters: Record<ElementType, (element: ElementSchema) => string> = {
  Button: (element) =>
    `section:AddButton({ Text = "${escapeLuaString(element.text)}", Callback = ${resolver(element.action)} })`,
  Toggle: (element) =>
    `section:AddToggle({ Text = "${escapeLuaString(element.text)}", Default = ${
      element.defaultValue ?? false
    }, Callback = ${resolver(element.action)} })`,
  Slider: (element) =>
    `section:AddSlider({ Text = "${escapeLuaString(element.text)}", Min = ${element.min ?? 0}, Max = ${
      element.max ?? 100
    }, Default = ${element.defaultValue ?? element.min ?? 0}, Callback = ${resolver(element.action)} })`,
  Dropdown: (element) =>
    `section:AddDropdown({ Text = "${escapeLuaString(element.text)}", Options = ${formatOptions(
      element.options
    )}, Default = "${escapeLuaString(String(element.defaultValue ?? element.options?.[0] ?? ""))}", Callback = ${resolver(
      element.action
    )} })`,
  ColorPicker: (element) =>
    `section:AddColorPicker({ Text = "${escapeLuaString(element.text)}", Callback = ${resolver(element.action)} })`,
  TextBox: (element) =>
    `section:AddTextBox({ Text = "${escapeLuaString(element.text)}", Placeholder = "${escapeLuaString(
      element.placeholder ?? "Input..."
    )}", Callback = ${resolver(element.action)} })`,
  Keybind: (element) =>
    `section:AddKeybind({ Text = "${escapeLuaString(element.text)}", Default = Enum.KeyCode.${
      element.defaultValue ?? "K"
    }, Callback = ${resolver(element.action)} })`
};

export const generateExampleLua = (snapshot: BuilderSnapshot) => {
  const lines: string[] = [];

  lines.push('local Library = LibraryBundle()');
  lines.push('local ActionBinder = Library.ActionBinder');
  lines.push("");
  lines.push(
    `local Window = Library.Window.new({ Title = "${escapeLuaString(snapshot.metadata.title)}", Author = "${escapeLuaString(
      snapshot.metadata.author
    )}", Folder = "${escapeLuaString(snapshot.metadata.folder)}" })`
  );
  lines.push("");
  lines.push("-- Register your callbacks here using ActionBinder:Register(name, function(value) ... end)");
  lines.push("");

  snapshot.tabs.forEach((tab) => {
    lines.push("do");
    const iconClause = tab.icon ? `, "${escapeLuaString(tab.icon)}"` : "";
    lines.push(`    local tab = Window:AddTab("${escapeLuaString(tab.name)}"${iconClause})`);
    tab.sections.forEach((section) => {
      lines.push(`    do`);
      lines.push(`        local section = tab:AddSection("${escapeLuaString(section.title)}")`);
      section.elements.forEach((element) => {
        const writer = elementWriters[element.type];
        if (writer) {
          lines.push("        " + writer(element));
        }
      });
      lines.push("    end");
    });
    lines.push("end");
    lines.push("");
  });

  return lines.join("\n");
};

