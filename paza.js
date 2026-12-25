// Paza (hook PreToolUse): Claude-ul din grup poate doar sa raspunda pe Telegram
// si sa citeasca din folderul comun/. Orice altceva este refuzat.
const fs = require("fs");
const path = require("path");

const ROOT = __dirname;
const SHARED = path.join(ROOT, "comun");
const TG = "mcp__plugin_telegram_telegram__";

function inShared(p) {
  if (typeof p !== "string" || !p) return false;
  try {
    const real = fs.realpathSync(path.resolve(ROOT, p)).toLowerCase();
    const base = fs.realpathSync(SHARED).toLowerCase();
    const rel = path.relative(base, real);
    return rel === "" || (!rel.startsWith("..") && !path.isAbsolute(rel));
  } catch {
    return false;
  }
}

// Intoarce null daca unealta are voie, altfel motivul refuzului.
function decide(tool, args = {}) {
  if (tool === "ToolSearch" || tool === TG + "react") return null;

  if (tool === TG + "reply") {
    if (args.files && args.files.length) return "Atasamentele sunt blocate. Raspunde doar cu text.";
    return null;
  }

  const only = "Poti citi doar din folderul comun/ (da calea lui la path).";
  if (tool === "Read") return inShared(args.file_path) ? null : only;
  if (tool === "Grep") return inShared(args.path) ? null : only;
  if (tool === "Glob") {
    const pattern = String(args.pattern || "");
    if (pattern.includes("..") || path.isAbsolute(pattern)) return only;
    return inShared(args.path) ? null : only;
  }
  return "Unealta blocata in sesiunea de grup.";
}

if (require.main === module) {
  try {
    const input = JSON.parse(fs.readFileSync(0, "utf8").replace(/^\uFEFF/, ""));
    const reason = decide(input.tool_name, input.tool_input);
    if (reason) {
      console.log(JSON.stringify({ hookSpecificOutput: {
        hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: reason } }));
    }
  } catch (e) {
    console.error("paza: eroare, unealta blocata: " + e.message);
    process.exit(2);
  }
}

module.exports = { decide };
