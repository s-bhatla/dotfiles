// Runs agent-diff around each omp run on Windows. Install: copy to ~/.omp/agent/extensions/
// Windows cannot run the sh script of agent-diff, so this runs its Node port, ~/.local/bin/agent-diff.mjs.
import { execFileSync } from "node:child_process";
import { homedir } from "node:os";
import { join } from "node:path";
import type { ExtensionAPI } from "@oh-my-pi/pi-coding-agent";

const script = join(homedir(), ".local", "bin", "agent-diff.mjs");

function run(cmd: string, ctx: { cwd: string; agent?: { kind?: string } }) {
	// Subagents load extensions too. Skip them so they do not reset the snapshot mid-run.
	if (ctx.agent?.kind === "sub") return;
	// Sync: omp does not wait for agent_end handlers, and `omp -p` exits right after it.
	try {
		execFileSync("node", [script, cmd, ctx.cwd], { stdio: "ignore", windowsHide: true });
	} catch {} // a review is optional: never break the agent run
}

export default function (pi: ExtensionAPI) {
	pi.on("before_agent_start", (_e, ctx) => run("snapshot", ctx));
	pi.on("agent_end", (_e, ctx) => run("done", ctx));
}
