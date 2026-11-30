# EGU2027

Materials for EGU General Assembly 2027 (Vienna & online, 4–9 April 2027).

- `Abstract/` — abstract EGU27-896 (SM4.1), LaTeX source and PDF
- `Checklist/timeline.tex` — all key EGU27 dates, Taiwan-time deadlines, fees
- `Checklist/NSTC-subsidy.tex` — NSTC graduate-student conference subsidy: steps, documents, what can be reimbursed, how to file (Chinese; needs PingFang TC, so CI skips it)
- `Checklist/Checklist.tex` — step-by-step checklist (membership, abstract, support, registration, NSTC, travel, presentation)
- `EGU_2027_meeting_notes_v04.md` — latest meeting notes (earlier versions kept for reference)
- `Invoice/` — APC and membership invoices
- `NSTC Subsidy/` — travel-subsidy application documents

Build all PDFs locally with Homebrew tectonic:

```bash
./build-all.sh
```

GitHub Actions (`.github/workflows/build.yml`) runs the same script on every push to `main` that touches `.tex`/`.bib` files and commits changed PDFs back.
