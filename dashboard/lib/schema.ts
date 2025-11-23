export type ElementType =
  | "Button"
  | "Toggle"
  | "Slider"
  | "Dropdown"
  | "ColorPicker"
  | "TextBox"
  | "Keybind";

export interface ElementSchema {
  id: string;
  type: ElementType;
  text: string;
  action?: string;
  script?: string;
  options?: string[];
  defaultValue?: string | number | boolean;
  min?: number;
  max?: number;
  placeholder?: string;
}

export interface SectionSchema {
  id: string;
  title: string;
  elements: ElementSchema[];
}

export interface TabSchema {
  id: string;
  name: string;
  icon?: string;
  sections: SectionSchema[];
}

export interface BuilderMetadata {
  title: string;
  author: string;
  folder: string;
  keybind: string;
}

export interface BuilderSnapshot {
  metadata: BuilderMetadata;
  tabs: TabSchema[];
}

