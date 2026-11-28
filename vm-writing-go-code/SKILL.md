---
name: vm-writing-go-code
description: >-
  Write or review Go code following VictoriaMetrics code style conventions.
  Use when the user asks to write, refactor, or review code in a
  VictoriaMetrics repository, check code against the style guide, or asks
  how something should be written in VictoriaMetrics code.
allowed-tools: Bash(bash *git-base.sh), Bash(git diff:*), Bash(git status:*), Bash(go build:*)
---

# Writing Go Code

Write Go code that is simple, explicit and easy to grep.
When in doubt, look at nearby code and follow its patterns.

## Rules

### Control flow

- Keep control flow simple: plain loops, `if`, `switch`, early returns.
- Avoid generics, interfaces, iterators, reflexion, recursion and goroutines/channels
  unless the task really needs them.
- Code should be grep-friendly: a reader should find every caller and
  every use of a name with a plain text search.

### Structure

- Avoid unnecessary abstraction layers. Package-level vars, flags and
  state are a fine starting point; add structure only when it pays off.
- Functions should be short and do one thing well. A function should fit
  on one or two screens (about 80x24 each).
- Keep visibility as small as possible. Prefer unexported vars, funcs,
  consts and types; export only what other packages actually use.

### Naming

- Exported names should be descriptive and spelled out, with no
  abbreviations. Local and unexported names can be short, even a few
  characters, when the scope is small.
- Be consistent: use the same name for the same thing everywhere, so it
  can be grepped. Reuse the names that existing code already uses.

### Assertions

- Use `panic` to assert impossible states: invalid function arguments,
  broken invariants, unreachable branches. Prefix the message with
  `BUG: ` or `FATAL: `, e.g. `panic(fmt.Errorf("BUG: unexpected type %T", v))`.
- Don't be over-defensive. Assert what would mean a bug in the code,
  not every value that could in theory be wrong.

### Comments

- Comments explain WHAT the code does and why, not HOW. The code shows
  how.
- Be conservative: don't comment the obvious.

### Performance

- Don't optimize unless the code is on a hot path (millions of calls
  per second). Otherwise prefer the simplest code.
- Pooled or reused objects must be fully reset before they are returned
  to the pool.

### Dependencies

- When `go.mod` or `vendor/` changes, check the size of the affected
  binaries. A binary should not exceed a few tens of MB; flag the change
  if it pushes a binary past that or grows it noticeably.


### Testing

- Test should be as close to real user flow as possible. Look at existing tests when in doubt.
- Write plain tests or f-test patter. Avoid table tests. 
- Use if conditions to assert state, reflect.DeepEqual is allowed.

```
func TestFoo(t *testing.T) {
  f := func(a, b, res int) {
    t.Helper()

    if a*b != res {
     t.Fail("TODO: check how existing tests in VictoriaMetrics strcture message")
}
  }
}
```
- For full test run `make test && make apptest && make check-all`.  

## Review workflow

- Find the base: run `bash ${CLAUDE_SKILL_DIR}/git-base.sh`; the first line is the base.
  If there is no output, ask the user to type `<remote>/<branch>`.
- Read the changes: `git diff <base>...HEAD` plus uncommitted changes.
- Check the changed Go code against the rules above. Look only at the
  changed lines and the code they directly touch.
- If `go.mod` or `vendor/` changed, build the affected binaries with
  `go build` and report their sizes.
- Report each finding as `file:line`, the rule it breaks, and a
  suggested fix. Don't edit the code unless the user asks.
