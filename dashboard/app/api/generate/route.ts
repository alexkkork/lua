import { NextResponse } from "next/server";
import path from "path";
import os from "os";
import { promises as fs } from "fs";
import { randomUUID } from "crypto";
import { promisify } from "util";
import { exec } from "child_process";
import { generateExampleLua } from "../../../lib/codegen";
import { BuilderSnapshot } from "../../../lib/schema";

const execAsync = promisify(exec);

export async function POST(request: Request) {
  try {
    const snapshot = (await request.json()) as BuilderSnapshot;
    const example = generateExampleLua(snapshot);

    const workspaceRoot = path.resolve(process.cwd(), "..");
    const tempExamplePath = path.join(os.tmpdir(), `builder-example-${randomUUID()}.lua`);

    await fs.writeFile(tempExamplePath, example, "utf8");

    await execAsync("python3 bundler.py", {
      cwd: workspaceRoot,
      env: {
        ...process.env,
        EXAMPLE_PATH: tempExamplePath
      }
    });

    const universalPath = path.join(workspaceRoot, "Universal.lua");
    const releasePath = path.join(workspaceRoot, "Release.lua");
    const universal = await fs.readFile(universalPath, "utf8");
    const release = await fs.readFile(releasePath, "utf8");

    await fs.unlink(tempExamplePath).catch(() => {});

    return NextResponse.json({
      example,
      universal,
      release
    });
  } catch (error) {
    console.error("[generate API]", error);
    return NextResponse.json(
      {
        error: (error as Error).message ?? "Unknown error while bundling."
      },
      { status: 500 }
    );
  }
}

