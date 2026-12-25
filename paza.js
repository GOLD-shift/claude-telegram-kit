// Paza (hook PreToolUse): Claude-ul din grup poate doar sa raspunda pe Telegram
// si sa citeasca din folderul comun/. Orice altceva este refuzat.
const fs = require("fs");
const path = require("path");

const ROOT = __dirname;
const SHARED = path.join(ROOT, "comun");
const COUNTER = path.join(ROOT, "state", "raspunsuri.json");
const MAX_PER_HOUR = 20;
// frana pentru doi-trei Claude care isi raspund unul altuia
const MAX_PER_10_MIN = 6;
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
function decide(tool, args = {}, now = Date.now(), counter = COUNTER) {
  if (tool === "ToolSearch" || tool === TG + "react") return null;

  if (tool === TG + "reply") {
    if (args.files && args.files.length) return "Atasamentele sunt blocate. Raspunde doar cu text.";
    let sent = [];
    try { sent = JSON.parse(fs.readFileSync(counter, "utf8")); } catch {}
    sent = sent.filter((t) => now - t < 3600000);
    if (sent.length >= MAX_PER_HOUR) return `Limita de ${MAX_PER_HOUR} raspunsuri pe ora a fost atinsa. Nu mai raspunde.`;
    if (sent.filter((t) => now - t < 600000).length >= MAX_PER_10_MIN) return `Limita de ${MAX_PER_10_MIN} raspunsuri in 10 minute a fost atinsa. Nu mai raspunde acum.`;
    sent.push(now);
    fs.mkdirSync(path.dirname(counter), { recursive: true });
    fs.writeFileSync(counter, JSON.stringify(sent));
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

module.exports = { decide, MAX_PER_HOUR, MAX_PER_10_MIN };
