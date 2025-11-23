"use client";

import { ElementType } from "../lib/schema";
import { useBuilderStore } from "../store/use-builder-store";

const elementTypes: ElementType[] = ["Button", "Toggle", "Slider", "Dropdown", "ColorPicker", "TextBox", "Keybind"];

export function TabDesigner() {
  const tabs = useBuilderStore((state) => state.tabs);
  const addTab = useBuilderStore((state) => state.addTab);
  const updateTab = useBuilderStore((state) => state.updateTab);
  const addSection = useBuilderStore((state) => state.addSection);
  const addElement = useBuilderStore((state) => state.addElement);
  const updateElement = useBuilderStore((state) => state.updateElement);

  return (
    <div className="space-y-4 rounded-3xl border border-white/10 bg-panel/70 p-5">
      <div className="flex items-center justify-between">
        <div>
          <p className="text-sm uppercase tracking-wide text-accent">Builder</p>
          <h2 className="text-xl font-semibold">Tabs & Sections</h2>
        </div>
        <button
          onClick={addTab}
          className="rounded-xl border border-accent/60 px-4 py-2 text-sm font-medium text-accent transition hover:bg-accent/10"
        >
          + Add Tab
        </button>
      </div>

      {tabs.length === 0 && <p className="text-sm text-white/50">No tabs yet. Click “Add Tab” to begin.</p>}

      <div className="space-y-6">
        {tabs.map((tab) => (
          <div key={tab.id} className="rounded-2xl border border-white/10 bg-background/40 p-4 space-y-4">
            <div className="flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
              <input
                value={tab.name}
                onChange={(event) => updateTab(tab.id, { name: event.target.value })}
                className="flex-1 rounded-xl border border-white/10 bg-panel/80 px-3 py-2 text-sm outline-none focus:border-accent"
                placeholder="Tab name"
              />
              <input
                value={tab.icon ?? ""}
                onChange={(event) => updateTab(tab.id, { icon: event.target.value })}
                className="flex-1 rounded-xl border border-white/10 bg-panel/80 px-3 py-2 text-sm outline-none focus:border-accent"
                placeholder="Icon asset id (optional)"
              />
              <button
                onClick={() => addSection(tab.id)}
                className="rounded-lg border border-white/10 px-3 py-2 text-xs text-white/80 transition hover:border-accent/60"
              >
                + Section
              </button>
            </div>

            {tab.sections.length === 0 && <p className="text-xs text-white/50">No sections configured.</p>}

            <div className="space-y-4">
              {tab.sections.map((section) => (
                <div key={section.id} className="rounded-xl border border-white/10 bg-panel/80 p-3 space-y-3">
                  <input
                    value={section.title}
                    onChange={(event) =>
                      useBuilderStore.setState((state) => ({
                        tabs: state.tabs.map((innerTab) =>
                          innerTab.id === tab.id
                            ? {
                                ...innerTab,
                                sections: innerTab.sections.map((innerSection) =>
                                  innerSection.id === section.id
                                    ? { ...innerSection, title: event.target.value }
                                    : innerSection
                                )
                              }
                            : innerTab
                        )
                      }))
                    }
                    className="w-full rounded-lg border border-white/10 bg-background/80 px-3 py-2 text-sm outline-none focus:border-accent"
                    placeholder="Section title"
                  />

                  {section.elements.length === 0 && (
                    <p className="text-xs text-white/50">Add an element to this section.</p>
                  )}

                  <div className="space-y-3">
                    {section.elements.map((element) => (
                      <div
                        key={element.id}
                        className="rounded-lg border border-white/10 bg-background/60 p-3 grid gap-3 md:grid-cols-3"
                      >
                        <div>
                          <label className="text-xs uppercase tracking-wide text-white/50">Type</label>
                          <p className="text-sm font-semibold">{element.type}</p>
                        </div>

                        <label className="text-xs text-white/70 space-y-1">
                          Label
                          <input
                            value={element.text}
                            onChange={(event) => updateElement(element.id, { text: event.target.value })}
                            className="w-full rounded-lg border border-white/10 bg-panel/80 px-3 py-2 text-sm outline-none focus:border-accent"
                          />
                        </label>

                        <label className="text-xs text-white/70 space-y-1">
                          Action (optional)
                          <input
                            value={element.action ?? ""}
                            onChange={(event) => updateElement(element.id, { action: event.target.value })}
                            className="w-full rounded-lg border border-white/10 bg-panel/80 px-3 py-2 text-sm outline-none focus:border-accent"
                            placeholder="Binder action name"
                          />
                        </label>

                        <label className="md:col-span-3 text-xs text-white/70 space-y-1">
                          Inline Script
                          <textarea
                            value={element.script ?? ""}
                            onChange={(event) => updateElement(element.id, { script: event.target.value })}
                            className="w-full rounded-lg border border-white/10 bg-panel/80 px-3 py-2 text-sm outline-none focus:border-accent min-h-[120px]"
                            placeholder="Paste Lua code to run inside the callback..."
                          />
                        </label>
                      </div>
                    ))}
                  </div>

                  <div className="flex flex-wrap gap-2">
                    {elementTypes.map((type) => (
                      <button
                        key={type}
                        onClick={() => addElement(tab.id, section.id, type)}
                        className="rounded-lg border border-white/10 px-3 py-1 text-xs text-white/70 transition hover:border-accent/60"
                      >
                        + {type}
                      </button>
                    ))}
                  </div>
                </div>
              ))}
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}

