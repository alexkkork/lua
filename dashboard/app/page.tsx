import { MetadataPanel } from "../components/MetadataPanel";
import { TabDesigner } from "../components/TabDesigner";
import { CodePreview } from "../components/CodePreview";

export default function Home() {
  return (
    <main className="relative flex flex-col gap-8 px-6 py-8 md:px-12">
      <div className="absolute inset-0 bg-gradient-to-br from-accent/20 via-transparent to-purple-500/10 blur-3xl pointer-events-none"></div>
      <section className="relative z-10 space-y-4">
        <p className="text-sm uppercase tracking-widest text-accent">Premium Hub Builder</p>
        <h1 className="text-4xl font-semibold leading-tight">
          Visually compose Roblox UI tabs, sections, and scripted elements.
        </h1>
        <p className="text-lg text-white/70 max-w-3xl">
          Use the designer below to define metadata, tabs, and element actions. We&apos;ll export schema JSON and
          ready-to-drop Roblox snippets that plug into the updated ActionBinder system.
        </p>
      </section>

      <section className="relative z-10 grid gap-6 md:grid-cols-2">
        <MetadataPanel />
        <CodePreview />
      </section>

      <section className="relative z-10">
        <TabDesigner />
      </section>
    </main>
  );
}

