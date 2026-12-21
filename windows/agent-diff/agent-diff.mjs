// agent-diff for Windows: record the work tree before an agent run, signal VS Code after.
// Usage: node agent-diff.mjs snapshot|done [dir]
// A Node port of bin/agent-diff from https://github.com/s-bhatla/agent-diff.
// Windows cannot run that sh script: Git's sh is not on PATH, and a CRLF checkout breaks it.
// dir is a git repo, or a folder that holds git repos one level down.
// Writes only inside .git/agent-diff. Makes no commits, refs or index changes.
// Prints nothing on stdout: Claude Code adds hook stdout to the prompt.
import { execFile } from 'node:child_process';
import fs from 'node:fs/promises';
import path from 'node:path';
import { promisify } from 'node:util';

const exec = promisify(execFile);

const [cmd, dir = '.'] = process.argv.slice(2);
if (cmd !== 'snapshot' && cmd !== 'done') {
  console.error('usage: agent-diff snapshot|done [dir]');
  process.exit(2);
}

// windowsHide: the VS Code and Claude Code hosts have no console, so git would flash a window.
const git = async (cwd, args, env) =>
  (await exec('git', args, { cwd, env: env && { ...process.env, ...env }, maxBuffer: 1 << 30, windowsHide: true })).stdout.trim();

// Writes through a temp file, so the VS Code watcher never reads half a file.
async function put(file, text) {
  await fs.writeFile(`${file}.tmp`, text);
  await fs.rename(`${file}.tmp`, file);
}

// Returns false if dir is not in a git repo.
async function repo(dir) {
  let gd, top;
  try {
    [gd, top] = (await git(dir, ['rev-parse', '--absolute-git-dir', '--show-toplevel'])).split('\n');
  } catch {
    return false;
  }
  const d = path.join(gd, 'agent-diff');
  await fs.mkdir(d, { recursive: true });

  // Tree hash of the work tree: tracked + untracked, without ignored files.
  // A private index keeps the real index (your staged changes) untouched.
  const index = path.join(d, 'index');
  async function tree() {
    await fs.copyFile(path.join(gd, 'index'), index).catch(() => fs.rm(index, { force: true })); // reuse stat cache
    await git(top, ['add', '-A'], { GIT_INDEX_FILE: index });
    return git(top, ['write-tree'], { GIT_INDEX_FILE: index });
  }

  if (cmd === 'snapshot') {
    await put(path.join(d, 'base'), `${await tree()}\n`);
  } else {
    const base = (await fs.readFile(path.join(d, 'base'), 'utf8').catch(() => '')).trim();
    if (!base) return true;
    const cur = await tree();
    if (cur !== base) await put(path.join(d, 'review'), `${base} ${cur}\n`); // no changes: no review
  }
  return true;
}

// Each repo fails alone, and the script always exits 0, like the sh version.
if (!(await repo(dir).catch(() => true))) {
  // ponytail: one level down only. Deeper repos need a walk, add when asked.
  const entries = await fs.readdir(dir, { withFileTypes: true }).catch(() => []);
  await Promise.all(
    entries
      .filter((e) => e.isDirectory())
      .map((e) => path.join(dir, e.name))
      .map((sub) => fs.access(path.join(sub, '.git')).then(() => repo(sub)).catch(() => {})),
  );
}
