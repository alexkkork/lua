"use client";

import { useMemo } from "react";
import { useBuilderStore } from "../store/use-builder-store";
import { generateExampleLua } from "../lib/codegen";

export function CodePreview() {
  const metadata = useBuilderStore((state) => state.metadata);
  const tabs = useBuilderStore((state) => state.tabs);

  const schema = useMemo(
    () => ({
      metadata,
      tabs
    }),
    [metadata, tabs]
  );

  const luaScript = useMemo(() => generateExampleLua(schema), [schema]);

  return (
    <div className="space-y-6 rounded-3xl border border-white/10 bg-panel/70 p-5">
      <section>
        <div className="flex items-center justify-between">
          <div>
            <p className="text-sm uppercase tracking-wide text-accent">Preview</p>
            <h2 className="text-xl font-semibold">Schema JSON</h2>
          </div>
          <button
            onClick={() => navigator.clipboard.writeText(JSON.stringify(schema, null, 2))}
            className="rounded-lg border border-white/10 px-3 py-1 text-xs text-white/80 hover:border-accent/60"
          >
            Copy JSON
          </button>
        </div>
        <pre className="mt-4 max-h-64 overflow-auto rounded-2xl bg-black/40 p-4 text-xs text-emerald-200">
          {JSON.stringify(schema, null, 2)}
        </pre>
      </section>

      <section>
        <div className="flex items-center justify-between">
          <h2 className="text-xl font-semibold">Generated example.lua</h2>
          <button
            onClick={() => navigator.clipboard.writeText(luaScript)}
            className="rounded-lg border border-white/10 px-3 py-1 text-xs text-white/80 hover:border-accent/60"
          >
            Copy Lua
          </button>
        </div>
        <pre className="mt-4 max-h-64 overflow-auto rounded-2xl bg-black/50 p-4 text-xs text-amber-100">
          {luaScript}
        </pre>
      </section>
    </div>
  );
}

