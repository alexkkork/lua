"use client";

import { create } from "zustand";
import { nanoid } from "nanoid";
import { BuilderMetadata, BuilderSnapshot, ElementSchema, ElementType, TabSchema } from "../lib/schema";

interface BuilderState extends BuilderSnapshot {
  addTab: () => void;
  updateTab: (id: string, data: Partial<TabSchema>) => void;
  removeTab: (id: string) => void;
  addSection: (tabId: string) => void;
  addElement: (tabId: string, sectionId: string, type: ElementType) => void;
  updateElement: (elementId: string, data: Partial<ElementSchema>) => void;
  setMetadata: (data: Partial<BuilderMetadata>) => void;
}

const createElement = (type: ElementType): ElementSchema => {
  const base: ElementSchema = {
    id: nanoid(),
    type,
    text: `${type} Label`,
    action: "",
    script: "",
    options: undefined,
    min: undefined,
    max: undefined,
    defaultValue: undefined,
    placeholder: undefined
  };

  if (type === "Toggle") {
    base.defaultValue = false;
  } else if (type === "Slider") {
    base.min = 0;
    base.max = 100;
    base.defaultValue = 0;
  } else if (type === "Dropdown") {
    base.options = ["Option A", "Option B"];
    base.defaultValue = "Option A";
  } else if (type === "ColorPicker") {
    base.defaultValue = "#ffffff";
  } else if (type === "TextBox") {
    base.placeholder = "Placeholder...";
  }

  return base;
};

export const useBuilderStore = create<BuilderState>((set, get) => ({
  metadata: {
    title: "Premium Hub",
    author: "ScriptUser",
    folder: "PremiumHub",
    keybind: "K"
  },
  tabs: [],
  addTab: () =>
    set((state) => ({
      tabs: [
        ...state.tabs,
        {
          id: nanoid(),
          name: `Tab ${state.tabs.length + 1}`,
          sections: []
        }
      ]
    })),
  updateTab: (id, data) =>
    set((state) => ({
      tabs: state.tabs.map((tab) => (tab.id === id ? { ...tab, ...data } : tab))
    })),
  removeTab: (id) =>
    set((state) => ({
      tabs: state.tabs.filter((tab) => tab.id !== id)
    })),
  addSection: (tabId) =>
    set((state) => ({
      tabs: state.tabs.map((tab) =>
        tab.id === tabId
          ? {
              ...tab,
              sections: [
                ...tab.sections,
                {
                  id: nanoid(),
                  title: `Section ${tab.sections.length + 1}`,
                  elements: []
                }
              ]
            }
          : tab
      )
    })),
  addElement: (tabId, sectionId, type) =>
    set((state) => ({
      tabs: state.tabs.map((tab) =>
        tab.id === tabId
          ? {
              ...tab,
              sections: tab.sections.map((section) =>
                section.id === sectionId
                  ? {
                      ...section,
                      elements: [...section.elements, createElement(type)]
                    }
                  : section
              )
            }
          : tab
      )
    })),
  updateElement: (elementId, data) =>
    set((state) => ({
      tabs: state.tabs.map((tab) => ({
        ...tab,
        sections: tab.sections.map((section) => ({
          ...section,
          elements: section.elements.map((element) =>
            element.id === elementId ? { ...element, ...data } : element
          )
        }))
      }))
    })),
  setMetadata: (data) =>
    set((state) => ({
      metadata: { ...state.metadata, ...data }
    }))
}));

