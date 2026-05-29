# html-brief docs

## Generation contract

Every generated page should satisfy these constraints:

- One HTML file only.
- No `npm install` or generated project scaffold.
- CDN versions must be pinned.
- User-provided values must be escaped before insertion into `innerHTML`.
- Bare URLs must be converted to links after escaping.
- Table filters, sort, and column drag must key off stable class/value names, not visual column indexes.
- Reopened filter popovers must show the current active filter state.
- Numeric range filters must handle constant columns without division by zero.
- Filter buttons must expose at least basic `aria-label`, `aria-expanded`, and Escape-to-close behavior.
- Binary prediction reports should use the classification diagnostics block when per-case scores are available.
- The final response must mention that CDN-backed output needs network access.

## Template adaptation checklist

1. Read `references/PATTERNS.md`.
2. Choose only the needed block templates.
3. Define one shared `:root` token set.
4. Replace example arrays with escaped user data.
5. Validate with `scripts/validate.sh`.
6. Open the output unless the user passed `--no-open`.
