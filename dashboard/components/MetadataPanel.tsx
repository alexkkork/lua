"use client";

import { useBuilderStore } from "../store/use-builder-store";

export function MetadataPanel() {
  const metadata = useBuilderStore((state) => state.metadata);
  const setMetadata = useBuilderStore((state) => state.setMetadata);

  const fields: Array<{ label: string; key: keyof typeof metadata; type?: string }> = [
    { label: "Hub Title", key: "title" },
    { label: "Author", key: "author" },
    { label: "Config Folder", key: "folder" },
    { label: "Toggle Keybind", key: "keybind" }
  ];

  return (
    <div className="rounded-3xl border border-white/10 bg-panel/70 p-5">
      <p className="text-sm uppercase tracking-wide text-accent">Project</p>
      <h2 className="text-xl font-semibold">Metadata</h2>
      <div className="mt-4 grid gap-4">
        {fields.map((field) => (
          <label key={field.key} className="text-sm text-white/70 space-y-1">
            <span>{field.label}</span>
            <input
              value={metadata[field.key]}
              onChange={(event) => setMetadata({ [field.key]: event.target.value })}
              className="w-full rounded-xl border border-white/10 bg-background/60 px-3 py-2 text-sm outline-none focus:border-accent"
            />
          </label>
        ))}
      </div>
    </div>
  );
}


