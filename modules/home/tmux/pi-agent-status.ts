// Reports pi's state to tmux, like the Claude Code hooks in
// modules/home/tmux/default.nix: "working" while a run is in progress,
// "waiting" while a dialog needs you, and a bell when either finishes or a
// dialog opens. tmux shows it on the window's tab. Does nothing outside tmux.
//
// Installed by Home Manager, which fills in agentStatus with the script's path.
import { spawn } from "node:child_process";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const agentStatus = "@agentStatus@";

export default function (pi: ExtensionAPI) {
  if (!process.env.TMUX_PANE) return;

  let running = false;
  const report = (...args: string[]) => {
    spawn(agentStatus, args, { stdio: "ignore" }).on("error", () => {});
  };

  pi.on("agent_start", async () => {
    running = true;
    report("working");
  });
  // agent_end can be followed by a retry or queued messages; agent_settled is final.
  pi.on("agent_settled", async (event) => {
    running = false;
    report("idle", ...(event.aborted ? [] : ["--bell"]));
  });
  pi.on("ui_prompt_start", async () => report("waiting", "--bell"));
  pi.on("ui_prompt_end", async () => report(running ? "working" : "idle"));
  pi.on("session_shutdown", async () => {
    running = false;
    report("idle");
  });
}
