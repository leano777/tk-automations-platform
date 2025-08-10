# Documentation Conventions

This project uses a consistent, polished style across all guides. Follow these rules when adding or updating documentation to match the look and feel of the Platform Expansion Runbook and the n8n Implementation Guide.

## 1) Headings and Section Tone
- Use emoji-prefixed section headers for scannability.
  - Examples:
    - `## 📖 Overview`
    - `## 🗃️ Database Preparation`
    - `## 🔧 Setup`
    - `## ✅ Validation`
    - `## 📋 Checklists`
    - `## 🔬 Testing`
    - `## 🧯 Error Handling`
- Prefer the What/Why/Actions pattern for procedural sections.
  - `### What` — one-line purpose
  - `### Why` — benefit or rationale
  - `### Actions` — step-by-step list

## 2) Styled Images (Figures)
When embedding PNG/JPG diagrams, use the centered figure block with border, radius, and soft shadow, plus a caption.

Paste this snippet and update the src, alt, and caption text:

```
Figure N — Descriptive Title

<div align="center">
  <img src="diagrams/your_image.png" alt="Descriptive alt text" style="max-width: 100%; border: 1px solid #e5e7eb; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.06);" />
  <br/>
  <sub style="color:#6b7280">Short caption that explains what the reader should notice</sub>
</div>
```

Guidelines:
- Keep image widths responsive (no fixed width).
- Use short, sentence-case captions.
- Increment Figure numbers in order of appearance.

## 3) Code Blocks and Payloads
- Use fenced code blocks with language hints when possible (` ```bash`, ```json`, ```sql`, ```javascript`).
- For inline commands, prefer backticks and keep one command per line.
- Never include secrets in plaintext. Use placeholders like `{{API_TOKEN}}`.

## 4) Checklists and Callouts
- Use checkboxes for actionable items:
  - `- [ ] Step name`
- Use short callouts:
  - Tip: `💡 Tip: …`
  - Security: `🔐 Security: …`

## 5) Consistency
- Use `—` (em dash) for figure titles (e.g., `Figure 1 — Architecture Overview`).
- Use the same emoji set across docs where applicable.
- Prefer American English spelling consistently.

## 6) File Organization
- Place diagrams under `docs/diagrams/` or a relevant subfolder.
- Place CSV/exports under `docs/metrics/`.

## 7) Review Checklist (for PRs)
- [ ] Headings use emoji prefixes where appropriate
- [ ] Sections follow What/Why/Actions where applicable
- [ ] Images use the styled figure block with caption
- [ ] Code blocks have language tags and no secrets
- [ ] Checklists and callouts are consistent
- [ ] Links and paths are valid

