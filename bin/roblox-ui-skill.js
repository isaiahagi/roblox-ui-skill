#!/usr/bin/env node

const fs = require("fs");
const os = require("os");
const path = require("path");

const packageRoot = path.resolve(__dirname, "..");
const SKILLS = ["roblox-ui", "roblox-ui-review"];
const CRITIC = "roblox-ui-critic.md";

function printHelp() {
  console.log(`
roblox-ui-skill

Usage:
  roblox-ui-skill --claude            Install for Claude Code (~/.claude)
  roblox-ui-skill --codex             Install for Codex (~/.agents)
  roblox-ui-skill --all               Both
  roblox-ui-skill --claude-upload     Create ZIPs for claude.ai skill upload

Options:
  --project [dir]   Install into a project (dir/.claude, dir/.agents) instead
                    of your home folder. Defaults to the current folder.
  --claude-web      Alias for --claude-upload
  --help            Show this help

An existing install is moved to a "skill-backups" folder, never deleted.
`);
}

function timestamp() {
  return new Date().toISOString().replace(/[:.]/g, "-");
}

// Moves an existing file or folder out of the way, outside the skills folder so
// it is not picked up as a second copy of the skill.
function backUp(target, base) {
  if (!fs.existsSync(target)) return;
  const backups = path.join(base, "skill-backups");
  fs.mkdirSync(backups, { recursive: true });
  const destination = path.join(backups, `${path.basename(target)}-${timestamp()}`);
  fs.renameSync(target, destination);
  console.log(`  Previous copy moved to ${destination}`);
}

function installSkills(base, agentName) {
  for (const skill of SKILLS) {
    const source = path.join(packageRoot, "skills", skill);
    const target = path.join(base, "skills", skill);

    backUp(target, base);
    fs.mkdirSync(path.dirname(target), { recursive: true });
    fs.cpSync(source, target, { recursive: true });
    console.log(`✓ ${skill} installed for ${agentName}`);
    console.log(`  ${target}`);
  }
}

function installClaude(root) {
  const base = path.join(root, ".claude");
  installSkills(base, "Claude Code");

  const target = path.join(base, "agents", CRITIC);
  backUp(target, base);
  fs.mkdirSync(path.dirname(target), { recursive: true });
  fs.copyFileSync(path.join(packageRoot, "agents", CRITIC), target);
  console.log("✓ roblox-ui-critic agent installed");
  console.log(`  ${target}`);
}

function installCodex(root) {
  installSkills(path.join(root, ".agents"), "Codex");
}

function makeCrcTable() {
  const table = new Uint32Array(256);

  for (let n = 0; n < 256; n++) {
    let c = n;
    for (let k = 0; k < 8; k++) {
      c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
    }
    table[n] = c >>> 0;
  }

  return table;
}

const crcTable = makeCrcTable();

function crc32(buffer) {
  let crc = 0xffffffff;

  for (const byte of buffer) {
    crc = crcTable[(crc ^ byte) & 0xff] ^ (crc >>> 8);
  }

  return (crc ^ 0xffffffff) >>> 0;
}

function dosDateTime(date = new Date()) {
  const year = Math.max(1980, date.getFullYear());
  const time = (date.getHours() << 11) | (date.getMinutes() << 5) | Math.floor(date.getSeconds() / 2);
  const day = ((year - 1980) << 9) | ((date.getMonth() + 1) << 5) | date.getDate();

  return { time, day };
}

function collectFiles(current, zipPath, entries) {
  if (fs.statSync(current).isDirectory()) {
    for (const name of fs.readdirSync(current)) {
      collectFiles(path.join(current, name), `${zipPath}/${name}`, entries);
    }
    return entries;
  }

  entries.push({ source: current, name: zipPath });
  return entries;
}

// Stored (uncompressed) ZIP, so no dependencies are needed.
function createZip(outputPath, entries) {
  const localParts = [];
  const centralParts = [];
  let offset = 0;
  const { time, day } = dosDateTime();

  for (const entry of entries) {
    const data = fs.readFileSync(entry.source);
    const name = Buffer.from(entry.name, "utf8");
    const crc = crc32(data);

    const local = Buffer.alloc(30);
    local.writeUInt32LE(0x04034b50, 0);
    local.writeUInt16LE(20, 4);
    local.writeUInt16LE(0x0800, 6);
    local.writeUInt16LE(0, 8);
    local.writeUInt16LE(time, 10);
    local.writeUInt16LE(day, 12);
    local.writeUInt32LE(crc, 14);
    local.writeUInt32LE(data.length, 18);
    local.writeUInt32LE(data.length, 22);
    local.writeUInt16LE(name.length, 26);
    local.writeUInt16LE(0, 28);
    localParts.push(local, name, data);

    const central = Buffer.alloc(46);
    central.writeUInt32LE(0x02014b50, 0);
    central.writeUInt16LE(20, 4);
    central.writeUInt16LE(20, 6);
    central.writeUInt16LE(0x0800, 8);
    central.writeUInt16LE(0, 10);
    central.writeUInt16LE(time, 12);
    central.writeUInt16LE(day, 14);
    central.writeUInt32LE(crc, 16);
    central.writeUInt32LE(data.length, 20);
    central.writeUInt32LE(data.length, 24);
    central.writeUInt16LE(name.length, 28);
    central.writeUInt32LE(offset, 42);
    centralParts.push(central, name);

    offset += local.length + name.length + data.length;
  }

  const centralDirectory = Buffer.concat(centralParts);
  const end = Buffer.alloc(22);

  end.writeUInt32LE(0x06054b50, 0);
  end.writeUInt16LE(entries.length, 8);
  end.writeUInt16LE(entries.length, 10);
  end.writeUInt32LE(centralDirectory.length, 12);
  end.writeUInt32LE(offset, 16);

  fs.writeFileSync(outputPath, Buffer.concat([...localParts, centralDirectory, end]));
}

function buildClaudeUpload() {
  for (const skill of SKILLS) {
    const outputPath = path.resolve(process.cwd(), `${skill}.zip`);
    createZip(outputPath, collectFiles(path.join(packageRoot, "skills", skill), skill, []));
    console.log(`✓ ${outputPath}`);
  }
  console.log("");
  console.log("In claude.ai: Customize → Skills → add a skill → upload each ZIP.");
}

function parse(argv) {
  const options = { claude: false, codex: false, upload: false, project: null, help: argv.length === 0 };

  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    if (arg === "--claude") options.claude = true;
    else if (arg === "--codex") options.codex = true;
    else if (arg === "--all") options.claude = options.codex = true;
    else if (arg === "--claude-upload" || arg === "--claude-web") options.upload = true;
    else if (arg === "--help" || arg === "-h") options.help = true;
    else if (arg === "--project") {
      const next = argv[i + 1];
      if (next && !next.startsWith("--")) {
        options.project = path.resolve(next);
        i++;
      } else {
        options.project = process.cwd();
      }
    } else {
      throw new Error(`Unknown option: ${arg}`);
    }
  }

  return options;
}

function main() {
  const options = parse(process.argv.slice(2));

  if (options.help) {
    printHelp();
    return;
  }

  if (!options.claude && !options.codex && !options.upload) {
    throw new Error("Choose a target: --claude, --codex, --all or --claude-upload");
  }

  const root = options.project ?? os.homedir();

  if (options.claude) installClaude(root);
  if (options.codex) installCodex(root);
  if (options.upload) buildClaudeUpload();
}

try {
  main();
} catch (error) {
  console.error(error.message);
  process.exitCode = 1;
}
