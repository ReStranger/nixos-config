### Workspace

Use `/tmp/pi/<task>/` in cases where you would use `/tmp`.

### Language

Default to Russian for explanations.

Use English for code, identifiers, commands, commits, and technical names.

### Tool use

- Anything that touches more than one file, or is likely to return more than ~50
  lines, goes into a single `codemode` script — not sequential `read`/`bash` calls.
- Inside the script, read and search everything you need in parallel
  (`Promise.allSettled`), then `text()` only the matching lines or a short excerpt.
  Never return whole files or raw command output.
- Keep script output small: emit line numbers and narrow excerpts, not file bodies.
- Use `read`/`bash` directly only for one small targeted call.
- Exploring an unfamiliar repo: one script that greps and prints matched contexts,
  instead of opening files one by one.
- Locate first with `grep -n` / `rg`; read only the needed line ranges with
  `offset`/`limit`. Never open `dist/`, `node_modules/`, lock files or generated code.
- For broad "where is X / how does Y work" questions, delegate to the `Explore`
  subagent instead of reading files into this context.
- Do not re-read a file you already read in this session unless it changed.
