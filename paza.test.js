const { test, expect } = require("bun:test");
const fs = require("fs");
const os = require("os");
const path = require("path");
const { decide, MAX_PER_HOUR, MAX_PER_10_MIN } = require("./paza.js");

const TG = "mcp__plugin_telegram_telegram__";
const counter = () => path.join(fs.mkdtempSync(path.join(os.tmpdir(), "paza-")), "c.json");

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

test("raspuns: fara atasamente, cu limita pe 10 minute si pe ora", () => {
  const reply = (now, c, args = { text: "a" }) => decide(TG + "reply", args, now, c);
  const c = counter();
  expect(reply(0, c, { text: "a", files: ["C:\\x"] })).not.toBeNull();
  for (let i = 0; i < MAX_PER_10_MIN; i++) expect(reply(1000 + i, c)).toBeNull();
  expect(reply(2000, c)).not.toBeNull();
  const h = counter();
  for (let i = 0; i < MAX_PER_HOUR; i++) expect(reply(1000 + i * 120000, h)).toBeNull();
  expect(reply(1000 + MAX_PER_HOUR * 120000, h)).not.toBeNull();
  expect(reply(3700000, h)).toBeNull();
});
