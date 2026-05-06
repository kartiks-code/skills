---
name: openapi-spec-review
description: Reviews and audits OpenAPI 3.1.2 or 3.2.0 specification documents for correctness, security, completeness, and best practices. Runs Spectral lint and produces a severity-tagged findings report with a full manual checklist walkthrough. Use when reviewing an OpenAPI spec, auditing an API description, checking an openapi.yaml for issues, validating OAS compliance, or when the user says "review the OpenAPI spec", "audit the API spec", "check this openapi for problems", "is this spec valid", or mentions security review, OAS compliance, swagger review, or API contract review.
disable-model-invocation: true
---

# OpenAPI Spec: Review

## Prerequisites

`npx` must be available. The lint script auto-downloads `@stoplight/spectral-cli` on first run.

> Note: Spectral's `spectral:oas` ruleset is primarily tested against OAS 3.0/3.1. Custom rules in `scripts/spectral.yaml` cover 3.2-specific items the bundled ruleset misses.

---

## Severity Legend

| Symbol | Level | Meaning |
|--------|-------|---------|
| 🔴 | **Critical** | Spec is invalid per OAS standard, or has a security vulnerability |
| 🟡 | **Major** | Spec is technically valid but violates best practices or will harm API consumers |
| 🔵 | **Minor** | Style or consistency issue; does not affect functionality |
| 🟢 | **Nice to have** | Optional improvement for documentation quality or developer experience |

---

## Step 1 — Detect Version

Read the target file. Parse the `openapi:` field:
- `3.1.x` → load [references/v3.1-quickref.md](references/v3.1-quickref.md)
- `3.2.x` → load [references/v3.2-quickref.md](references/v3.2-quickref.md) (in addition to v3.1 for shared rules)

Also load [references/best-practices.md](references/best-practices.md) and, if any streaming/SSE media types are present (`text/event-stream`, `application/jsonl`, etc.), load [references/sse-and-streaming.md](references/sse-and-streaming.md).

---

## Step 2 — Run Spectral Lint

```bash
bash scripts/lint.sh <target-file>
```

Capture ALL output. Map Spectral severity levels to review symbols:
- `error` → 🔴 Critical
- `warning` → 🟡 Major
- `info` → 🔵 Minor
- `hint` → 🟢 Nice to have

---

## Step 3 — Manual Review

Walk [references/review-checklist.md](references/review-checklist.md) section by section. For each failed item, record:

1. **Finding**: What is wrong or could be improved
2. **Location**: Exact path in the document (e.g. `paths./users.get.responses.200.content`)
3. **Severity**: 🔴 / 🟡 / 🔵 / 🟢
4. **Recommended fix**: Specific corrective action

The review covers:
- Structural validity (REQUIRED fields, key format constraints)
- Schema correctness (nullability, examples, discriminators, binary)
- Operation completeness (operationId, summary, description, tags, parameters)
- Response completeness (4xx/5xx, error schema, examples)
- Security (scheme declaration, scope documentation, HTTPS, apiKey placement)
- Examples (presence, validity, mutual exclusivity)
- Documentation quality (info, contact, license, descriptions)
- Versioning and pagination consistency
- Webhooks and SSE modeling (3.2-specific)
- Version-specific rules (3.2 XML nodeType, Example Object fields, etc.)

---

## Step 4 — Produce Report

Output a markdown report with these sections:

```markdown
# OpenAPI Spec Review: <filename>

**Version detected:** 3.x.x  
**Date reviewed:** <date>

## Summary

<2-3 sentence executive summary of overall spec quality and primary concerns.>

**Findings:** 🔴 X  🟡 Y  🔵 Z  🟢 W

---

## Spectral Lint Findings

<Deduplicated Spectral output, grouped by rule name.>

---

## Manual Review Findings

### Structural Validity
<findings or "✅ No issues found">

### Schema Correctness
<findings>

### Operations
<findings>

### Responses and Error Handling
<findings>

### Security
<findings>

### Examples
<findings>

### Documentation Quality
<findings>

### Versioning and Pagination
<findings>

### Webhooks and SSE
<findings — omit section if not applicable>

### Version-Specific Rules (3.2)
<findings — omit section if spec is 3.1>

---

## Top 5 Fixes

1. <Highest priority fix with specific location and corrective action>
2. ...
3. ...
4. ...
5. ...
```

---

## Scoring Guidance

Assign an overall quality tier based on Critical and Major findings:

| Tier | Criteria |
|------|----------|
| 🟢 Production-ready | 0 Critical, ≤2 Major |
| 🟡 Needs work | 0 Critical, 3–5 Major |
| 🔴 Not ready | Any Critical, or ≥6 Major |

---

## Additional Resources

- Field reference (3.1.2): [references/v3.1-quickref.md](references/v3.1-quickref.md)
- Field reference (3.2.0 deltas): [references/v3.2-quickref.md](references/v3.2-quickref.md)
- Design and security best practices: [references/best-practices.md](references/best-practices.md)
- SSE and streaming (3.2): [references/sse-and-streaming.md](references/sse-and-streaming.md)
- Full review checklist: [references/review-checklist.md](references/review-checklist.md)
