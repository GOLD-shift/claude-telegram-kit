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

// Cine a cerut: ultimul mesaj intrat in sesiune, dupa jurnalul ei. Un bot nu porneste ajutorul.
function fromBot(transcript) {
  let lines;
  try { lines = fs.readFileSync(transcript, "utf8").split("\n"); } catch { return true; }
  for (let i = lines.length - 1; i >= 0; i--) {
    let d;
    try { d = JSON.parse(lines[i]); } catch { continue; }
    const a = d.attachment;
    const c = a && a.type === "queued_command" ? a.prompt : d.type === "user" && d.message ? d.message.content : "";
    const text = typeof c === "string" ? c : Array.isArray(c) ? c.map((b) => b.text || "").join("") : "";
    const tag = text.match(/^\s*<channel source=[^>]*>/);
    if (tag) return /\suser="[^"]*bot"/i.test(tag[0]);
    if (d.origin && d.origin.kind === "human") return false;
  }
  return false;
}

// Intoarce null daca unealta are voie, altfel motivul refuzului.
function decide(tool, args = {}, agentId, transcript) {
  // Ajutorul (Sonnet) doar citeste: nu scrie in grup si nu cheama alt ajutor
  if (agentId && (tool === "Agent" || tool.startsWith(TG))) return "Ajutorul nu scrie in grup si nu cheama alt ajutor.";
  if (tool === "Agent") {
    if (transcript && fromBot(transcript)) return "Un mesaj de la un bot nu porneste ajutorul. Raspunde tu, scurt.";
    const ok = args.subagent_type === "ajutor" && [undefined, "sonnet"].includes(args.model) && !args.isolation && !args.effort;
    return ok ? null : 'Poti chema doar ajutorul: subagent_type "ajutor", fara alte setari.';
  }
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
    const reason = decide(input.tool_name, input.tool_input, input.agent_id, input.transcript_path);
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
