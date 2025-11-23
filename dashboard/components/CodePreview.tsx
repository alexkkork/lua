"use client";

import { useMemo, useState } from "react";
import { useBuilderStore } from "../store/use-builder-store";
import { generateExampleLua } from "../lib/codegen";

type StatusBanner = {
  tone: "success" | "error";
  text: string;
};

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
  const [universal, setUniversal] = useState("");
  const [isGenerating, setIsGenerating] = useState(false);
  const [status, setStatus] = useState<StatusBanner | null>(null);

  const triggerUniversalGeneration = async () => {
    setIsGenerating(true);
    setStatus(null);
    try {
      const response = await fetch("/api/generate", {
        method: "POST",
        headers: {
          "Content-Type": "application/json"
        },
        body: JSON.stringify(schema)
      });

      if (!response.ok) {
        const body = await response.text();
        throw new Error(body || "Failed to generate Universal.lua");
      }

      const payload = await response.json();
      const universalBody = payload.universal ?? "";
      setUniversal(universalBody);
      if (universalBody.length > 0) {
        navigator.clipboard.writeText(universalBody).catch(() => {});
        setStatus({ tone: "success", text: "Fresh Universal.lua copied to clipboard." });
      }
    } catch (error) {
      setStatus({
        tone: "error",
        text: (error as Error).message || "Unable to bundle Universal.lua"
      });
    } finally {
      setIsGenerating(false);
    }
  };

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

      <section>
        <div className="flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
          <h2 className="text-xl font-semibold">Universal.lua Builder</h2>
          <button
            onClick={triggerUniversalGeneration}
            disabled={isGenerating}
            className="rounded-lg border border-accent/50 px-4 py-2 text-xs font-semibold text-accent transition hover:bg-accent/10 disabled:cursor-not-allowed disabled:opacity-60"
          >
            {isGenerating ? "Bundling..." : "Generate + Copy Universal.lua"}
          </button>
        </div>
        {status && (
          <p className={`mt-2 text-xs ${status.tone === "success" ? "text-emerald-300" : "text-red-300"}`}>
            {status.text}
          </p>
        )}
        <pre className="mt-4 max-h-64 overflow-auto rounded-2xl bg-black/60 p-4 text-[11px] leading-tight text-white/80">
          {universal.length > 0 ? universal : "-- Run the generator to preview the bundled Universal.lua output --"}
        </pre>
      </section>
    </div>
  );
}

