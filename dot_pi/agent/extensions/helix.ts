import { readFileSync, rmSync } from "node:fs";
import { isAbsolute, relative, resolve } from "node:path";
import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";

// Context that the ~/.sh/pi-helix* scripts write to a JSON file for pi.
type HelixContext =
	| { mode: "project"; file: string; start: number; end: number; lang: string; text: string }
	| { mode: "scratch"; lang: string; text: string };

type Mode = HelixContext["mode"];

const WIDGET_KEY = "helix";

const COMMANDS: Record<Mode, { name: string; description: string }> = {
	project: { name: "helix", description: "Work on the place in the project that Helix sent" },
	scratch: { name: "helix-scratch", description: "Change the selection that Helix sent, without project context" },
};

export default function helixExtension(pi: ExtensionAPI) {
	let context: HelixContext | undefined;

	pi.registerFlag("helix-context", {
		description: "JSON file with the Helix context (written by ~/.sh/pi-helix* scripts)",
		type: "string",
	});

	pi.on("session_start", (event, ctx) => {
		if (event.reason !== "startup") return;
		const path = pi.getFlag("helix-context");
		if (typeof path !== "string" || path === "") return;

		try {
			context = JSON.parse(readFileSync(path, "utf8")) as HelixContext;
		} catch (err) {
			ctx.ui.notify(`helix: cannot read ${path}: ${(err as Error).message}`, "error");
			return;
		} finally {
			rmSync(path, { force: true });
		}

		ctx.ui.setWidget(WIDGET_KEY, [`helix: ${describe(context)}`]);
		ctx.ui.setEditorText(`/${COMMANDS[context.mode].name} `);
	});

	pi.on("tool_call", (event, ctx) => {
		if (context?.mode !== "scratch") return;
		if (event.toolName !== "write" && event.toolName !== "edit") return;
		const path = (event.input as { path?: unknown }).path;
		if (typeof path !== "string" || isInside(ctx.cwd, path)) return;
		return { block: true, reason: `Write only inside ${ctx.cwd}.` };
	});

	for (const mode of Object.keys(COMMANDS) as Mode[]) {
		pi.registerCommand(COMMANDS[mode].name, {
			description: COMMANDS[mode].description,
			handler: async (args, ctx) => {
				const task = args.trim();
				if (!checkCommand(ctx, context, mode, task)) return;
				pi.sendUserMessage(buildPrompt(context!, task));
			},
		});
	}
}

function checkCommand(ctx: ExtensionContext, context: HelixContext | undefined, mode: Mode, task: string): boolean {
	if (!context) {
		ctx.ui.notify("helix: no Helix context. Start pi from Helix.", "error");
		return false;
	}
	if (context.mode !== mode) {
		ctx.ui.notify(`helix: this session is for /${COMMANDS[context.mode].name}.`, "error");
		return false;
	}
	if (task === "") {
		ctx.ui.notify("helix: write the task after the command.", "warning");
		return false;
	}
	return true;
}

// A selection of one character is only the Helix cursor.
function isCursor(text: string): boolean {
	return [...text].length <= 1;
}

function location(context: Extract<HelixContext, { mode: "project" }>): string {
	if (isCursor(context.text)) return `${context.file}:${context.start}`;
	return `${context.file}:${context.start}-${context.end}`;
}

function describe(context: HelixContext): string {
	switch (context.mode) {
		case "project":
			return `${location(context)} (${context.lang})`;
		case "scratch":
			return `selection (${context.lang}), no project context`;
	}
}

function buildPrompt(context: HelixContext, task: string): string {
	switch (context.mode) {
		case "project":
			return [
				...(isCursor(context.text)
					? [`I opened pi from Helix. The cursor is at \`${location(context)}\`.`]
					: [
							`I opened pi from Helix with lines ${context.start}-${context.end} of \`${context.file}\` selected:`,
							"",
							codeBlock(context.lang, context.text),
						]),
				"",
				"This place is the focus of the task.",
				"Read the file first, because the line numbers can be different now.",
				"If the task asks for a change, edit the files directly.",
				"Keep the change close to this place unless the task asks for more.",
				"At the end, give a short summary of what you changed.",
				"",
				`Task: ${task}`,
			].join("\n");
		case "scratch":
			return [
				`Here is a piece of ${context.lang} text. You have no project context.`,
				"",
				codeBlock(context.lang, context.text),
				"",
				"Do the task below on this text.",
				"Write only the final replacement text to `./result` with the `write` tool.",
				"Do not put code fences or comments about the change in that file.",
				"Then explain the change in a few sentences.",
				"",
				`Task: ${task}`,
			].join("\n");
	}
}

function codeBlock(lang: string, text: string): string {
	const longest = Math.max(2, ...[...text.matchAll(/`+/g)].map((m) => m[0].length));
	const fence = "`".repeat(longest + 1);
	return `${fence}${lang}\n${text.replace(/\n$/, "")}\n${fence}`;
}

function isInside(cwd: string, path: string): boolean {
	const rel = relative(cwd, resolve(cwd, path));
	return rel !== "" && !rel.startsWith("..") && !isAbsolute(rel);
}
