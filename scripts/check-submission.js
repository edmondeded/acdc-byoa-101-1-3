const fs = require("fs");
const path = require("path");

const root = path.resolve(__dirname, "..");

const required = [
  {
    file: "docs/data-dictionary.md",
    patterns: [
      /## Table Summary/i,
      /customers/i,
      /contacts/i,
      /opportunities/i,
      /invoices/i,
      /support_tickets/i,
      /rep_customer_cache/i,
      /old_leads_import_2019/i,
      /## Business Workflows/i,
      /## Assumptions And Open Questions/i,
    ],
  },
  {
    file: "docs/audit-notes.md",
    patterns: [
      /## Suspicious Or Dead Logic/i,
      /## Data Quality Risks/i,
      /## Performance And Maintainability Concerns/i,
      /## Agent Workflow And Verification/i,
    ],
  },
];

const failures = [];

for (const item of required) {
  const fullPath = path.join(root, item.file);
  if (!fs.existsSync(fullPath)) {
    failures.push(`${item.file} is missing.`);
    continue;
  }

  const text = fs.readFileSync(fullPath, "utf8");
  if (/\bTODO\b/i.test(text)) {
    failures.push(`${item.file} still contains TODO markers.`);
  }

  for (const pattern of item.patterns) {
    if (!pattern.test(text)) {
      failures.push(`${item.file} is missing required content matching ${pattern}.`);
    }
  }
}

if (failures.length > 0) {
  console.error("Submission check failed:");
  for (const failure of failures) console.error(`- ${failure}`);
  process.exit(1);
}

console.log("Submission structure looks reviewable.");
