const { test, expect, afterAll } = require("bun:test");
const fs = require("fs");
const os = require("os");
const path = require("path");

// Copie intr-un folder temporar, ca testele sa nu scrie in comun/ adevarat
const dir = fs.mkdtempSync(path.join(os.tmpdir(), "memorie-"));
fs.copyFileSync(path.join(__dirname, "memorie.js"), path.join(dir, "memorie.js"));
const { parse, onStop, onStart } = require(path.join(dir, "memorie.js"));
afterAll(() => fs.rmSync(dir, { recursive: true, force: true }));

const tg = (id, user, text) => `<channel source="plugin:telegram:telegram" chat_id="-1" message_id="${id}" user="${user}" ts="2026-12-25T10:00:00.000Z">\n${text}\n</channel>`;
const user = (c) => ({ type: "user", message: { content: c } });
const reply = (id, text, ctx) => ({ type: "assistant", timestamp: "2026-12-25T10:00:05.000Z", message: {
  usage: { input_tokens: 2, cache_read_input_tokens: ctx, cache_creation_input_tokens: 0 },
  content: [{ type: "tool_use", id, name: "mcp__plugin_telegram_telegram__reply", input: { text } }] } });
const write = (name, rows) => {
  const f = path.join(dir, name);
  fs.writeFileSync(f, rows.map((r) => JSON.stringify(r)).join("\n"));
  return f;
};
const mem = (f) => fs.readFileSync(path.join(dir, "comun", "memorie", f), "utf8");

test("mesajele din coada apar o singura data, ajutorul e ignorat", () => {
  const f = write("a.jsonl", [
    user(tg(1, "gabi", "salut")),
    { type: "queue-operation", operation: "remove", content: tg(2, "costel_bot", "eu zic nu") },
    { type: "attachment", attachment: { type: "queued_command", prompt: tg(2, "costel_bot", "eu zic nu") } },
    { ...reply("x", "de la ajutor", 999999), isSidechain: true },
    reply("t1", "salut si tie", 1000),
  ]);
  const { events, ctx } = parse(f);
  expect(events.map((e) => e.who)).toEqual(["gabi", "costel_bot", "Claude (eu)"]);
  expect(events.map((e) => e.bot)).toEqual([false, true, true]);
  expect(ctx).toBe(1002);
});

test("jurnal, notite la 50k, sesiune noua la 200k dupa ce ajutorul termina", () => {
  const state = {};
  const rows = [user(tg(1, "gabi", "ce facem intai?")), reply("t1", "calaritul", 1000)];
  const stop = (extra) => onStop({ session_id: "s1", transcript_path: write("s1.jsonl", rows), ...extra }, state);

  expect(stop()).toEqual({});
  expect(stop()).toEqual({});
  expect(mem("ultimele.md").match(/calaritul/g).length).toBe(1);
  expect(mem("jurnal/grup-2026-12-25.md")).toContain("**gabi**: ce facem intai?");

  rows.push(reply("t2", "ok", 60000));
  expect(stop().block).toContain("## Roadmap");
  expect(stop({ stop_hook_active: true, last_assistant_message: "## Ce s-a facut si decis\nx\n## Roadmap\ncalarit" })).toEqual({});
  expect(mem("roadmap-grup.md")).toContain("calarit");

  rows.push(reply("t3", "ok", 80000));
  expect(stop()).toEqual({}); // sub urmatorul prag de notite

  rows.push(reply("t4", "ok", 201000));
  expect(stop().block).toBeDefined();
  // notite lipsa: nu sterge ce era si mai incearca o data
  expect(stop({ last_assistant_message: "nu stiu" })).toEqual({});
  expect(mem("roadmap-grup.md")).toContain("calarit");
  expect(stop().block).toBeDefined();
  expect(stop({ last_assistant_message: "## Roadmap\nnetcode", background_tasks: [{ id: "a" }] })).toEqual({});
  expect(stop({ background_tasks: [{ id: "a" }] })).toEqual({});
  expect(stop({ background_tasks: [] })).toEqual({ restart: true });
  expect(mem("roadmap-grup-anterior.md")).toContain("calarit");

  expect(onStart()).toContain("netcode");
  expect(onStart()).toContain("Ultimele mesaje");
});

test("hook-ul ignora un al doilea Stop blocat de altcineva", () => {
  const f = write("s2.jsonl", [reply("t9", "a", 90000)]);
  expect(onStop({ session_id: "s2", transcript_path: f, stop_hook_active: true }, {})).toEqual({});
});
