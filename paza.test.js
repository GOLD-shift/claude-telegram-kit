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

test("raspuns: fara atasamente, fara limita de numar", () => {
  expect(decide(TG + "reply", { text: "a", files: ["C:\\x"] })).not.toBeNull();
  for (let i = 0; i < 100; i++) expect(decide(TG + "reply", { text: "a" })).toBeNull();
});
