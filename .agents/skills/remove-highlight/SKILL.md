---
name: remove-highlight
description: >-
  Accept LaTeX revision highlights by deleting old pink-highlighted text
  (`\lama{...}`, `sebelumrevisi`, `fill=revisilama`) and unwrapping new
  yellow-highlighted text (`\baru{...}`, `sesudahrevisi`, `fill=revisibaru`)
  while keeping the updated content intact. Use when the user asks to remove
  highlights, accept revisions, or produce a clean copy of LaTeX documents.
---

# Remove Highlight (Accept LaTeX Revisions)

Use this skill to produce a clean version of revised LaTeX files in this project
(e.g., `template/proposal/`, `docs/requirements/`, or `template/skripsi/`).

## Scope

Confirm which `.tex` file(s) or directory to clean if the user did not specify one.

## Steps

1. **Locate all revision markers** in the target `.tex` files:
   - Inline macros: `\lama{...}` (old pink) and `\baru{...}` (new yellow).
   - Block environments: `\begin{sebelumrevisi}...\end{sebelumrevisi}` (old pink)
     and `\begin{sesudahrevisi}...\end{sesudahrevisi}` (new yellow).
   - TikZ diagram nodes: nodes with `fill=revisilama` (old pink) and
     `fill=revisibaru` (new yellow).

2. **Apply replacements safely (respecting nested braces)**:
   - **Delete** every `\lama{...}` block (including its content) and collapse any
     redundant double spaces left behind.
   - **Unwrap** every `\baru{...}` block so only the inner text remains.
   - **Delete** every `\begin{sebelumrevisi}...\end{sebelumrevisi}` environment.
   - **Unwrap** every `\begin{sesudahrevisi}...\end{sesudahrevisi}` environment,
     keeping its inner content.
   - **TikZ nodes**: delete nodes styled with `fill=revisilama`, and remove the
     `fill=revisibaru` option (and any trailing/leading comma) from nodes styled
     with `fill=revisibaru` so the updated node stays with default styling.
   - Use a brace-counting parser (e.g., a short Python script) rather than a
     naive regex when unwrapping `\lama{...}` / `\baru{...}` so nested commands
     like `\textit{...}`, `\idref{...}`, or `\textbf{...}` are handled accurately.

3. **Verify no markers remain**:
   - Search the cleaned `.tex` files for `\\lama|\\baru|sebelumrevisi|sesudahrevisi|revisilama|revisibaru`
     (ignoring preamble macro definitions if kept for future revisions).

4. **Recompile and verify**:
   - For `template/proposal/main.tex`: compile with `xelatex` (and `bibtex` if
     needed) and confirm zero LaTeX errors and a valid `main.pdf`.
   - For `docs/requirements/srs-penimbangan-domba.tex`: compile with `pdflatex`
     and confirm zero LaTeX errors and a valid PDF.
