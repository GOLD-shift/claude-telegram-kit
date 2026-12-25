const { test, expect } = require("bun:test");
const path = require("path");
const { decide } = require("./paza.js");

const TG = "mcp__plugin_telegram_telegram__";

test("comenzi, scriere si conectori sunt blocate", () => {
  for (const t of ["Bash", "PowerShell", "Write", "Edit", "Agent", "Skill", "WebFetch",
    "mcp__claude_ai_Google_Drive__search_files", TG + "download_attachment"]) {
    expect(decide(t, {})).not.toBeNull();
  }
});

test("citeste doar din comun/", () => {
  expect(decide("Read", { file_path: path.join(__dirname, "comun", "CITESTE.txt") })).toBeNull();
  expect(decide("Read", { file_path: path.join(__dirname, "grup.txt") })).not.toBeNull();
  expect(decide("Read", { file_path: path.join(__dirname, "comun", "..", "grup.txt") })).not.toBeNull();
  expect(decide("Read", { file_path: "C:\\Windows\\win.ini" })).not.toBeNull();
  expect(decide("Grep", { pattern: "x" })).not.toBeNull();
  expect(decide("Grep", { pattern: "x", path: "comun" })).toBeNull();
  expect(decide("Glob", { pattern: "../*", path: "comun" })).not.toBeNull();
  expect(decide("Glob", { pattern: "*.txt", path: "comun" })).toBeNull();
});

test("se poate chema doar ajutorul, iar el nu scrie in grup", () => {
  const a = { subagent_type: "ajutor", prompt: "x" };
  expect(decide("Agent", a)).toBeNull();
  expect(decide("Agent", { ...a, model: "sonnet" })).toBeNull();
  for (const bad of [{ model: "opus" }, { subagent_type: "general-purpose" }, { subagent_type: undefined },
    { isolation: "remote" }, { effort: "max" }]) expect(decide("Agent", { ...a, ...bad })).not.toBeNull();
  expect(decide("Agent", a, "sub1")).not.toBeNull();
  expect(decide(TG + "reply", { text: "a" }, "sub1")).not.toBeNull();
  expect(decide("Read", { file_path: path.join(__dirname, "comun", "CITESTE.txt") }, "sub1")).toBeNull();
});

test("un mesaj de la un bot nu porneste ajutorul", () => {
  const f = path.join(require("os").tmpdir(), "paza-jurnal-" + Date.now() + ".jsonl");
  const msg = (user, text = "x") => ({ type: "user", origin: { kind: "channel" },
    message: { content: `<channel source="plugin:telegram:telegram" user="${user}" ts="1">${text}</channel>` } });
  const queued = (user) => ({ type: "attachment", attachment: { type: "queued_command", prompt: msg(user).message.content } });
  const other = [{ type: "assistant", message: { content: [] } }, { type: "user", message: { content: [{ type: "tool_result" }] } }];
  const call = (...rows) => {
    require("fs").writeFileSync(f, rows.map((r) => JSON.stringify(r)).join("\n"));
    return decide("Agent", { subagent_type: "ajutor" }, undefined, f);
  };
  expect(call(msg("gabi"), ...other)).toBeNull();
  expect(call(msg("costel_bot"), ...other)).not.toBeNull();
  expect(call(msg("gabi"), queued("costel_bot"))).not.toBeNull();
  expect(call(msg("costel_bot", '<channel source="x" user="gabi">'))).not.toBeNull();
  expect(call(msg("costel_bot"), { type: "user", origin: { kind: "human" }, message: { content: "de la mine" } })).toBeNull();
  expect(decide("Agent", { subagent_type: "ajutor" }, undefined, f + ".lipsa")).not.toBeNull();
  require("fs").unlinkSync(f);
});

test("raspuns: fara atasamente, fara limita de numar", () => {
  expect(decide(TG + "reply", { text: "a", files: ["C:\\x"] })).not.toBeNull();
  for (let i = 0; i < 100; i++) expect(decide(TG + "reply", { text: "a" })).toBeNull();
});
