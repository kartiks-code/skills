---
name: openapi-spec-edit
description: Edits and updates existing OpenAPI 3.1.2 or 3.2.0 specification documents (OAS, swagger). Detects spec version from the file, preserves YAML/JSON formatting and comments, validates changes with Spectral, and supports 3.1→3.2 migration. Use when modifying an OpenAPI spec, adding endpoints to openapi.yaml, updating an API description, changing security schemes, adding SSE or streaming, refactoring schemas, or migrating between OAS versions. Trigger phrases include "edit the OpenAPI spec", "add an endpoint to", "update the API spec", "add SSE to", "migrate to 3.2", "upgrade the spec", "add a webhook", "change the response schema", "edit the swagger file".
disable-model-invocation: true
---

# OpenAPI Spec: Edit

## Prerequisites

`npx` must be available. The lint script auto-downloads `@stoplight/spectral-cli` on first run.

> Note: Spectral's `spectral:oas` ruleset is primarily tested against OAS 3.0/3.1. Custom rules in `scripts/spectral.yaml` cover 3.2-specific items.

---

## Step 1 — Detect Version and Format

1. Read the target file
2. Parse the `openapi:` field value:
   - `3.1.x` → load [references/v3.1-quickref.md](references/v3.1-quickref.md)
   - `3.2.x` → load [references/v3.2-quickref.md](references/v3.2-quickref.md)
3. Detect format: YAML syntax → preserve YAML; JSON syntax → preserve JSON; preserve indentation width and comment style throughout
4. If the user explicitly asks to **migrate to a different version**, follow [references/migration-3.1-to-3.2.md](references/migration-3.1-to-3.2.md)

---

## Step 2 — Plan the Edit

Before touching the file, summarize in one paragraph:
- What will change and where (specific paths, components, or fields)
- What will NOT change
- Any version-specific concerns

Flag these scenarios and raise them with the user before proceeding:

| Signal | Action |
|--------|--------|
| User wants SSE on a 3.1 spec | Propose upgrading to 3.2 (see migration guide), or explain the 3.1 workaround |
| User wants `additionalOperations` or `querystring` param on a 3.1 spec | Must upgrade to 3.2 — these features do not exist in 3.1 |
| User's edit renames an `operationId` | Warn: code generators may break existing SDKs |
| User's edit removes a response field | Warn: may break existing consumers (breaking change) |
| User's edit adds a `required` field to an existing schema | Warn: breaking change for producers sending the old schema |

---

## Step 3 — Edit Minimally

- Preserve surrounding indentation, blank lines, and YAML comments (`#`)
- Preserve existing key ordering within objects; insert new keys at a logical position
- Match the style of surrounding code (2-space vs 4-space indentation, quote style)
- Never reformat the entire file — only touch what must change
- Use `$ref` to `components/` for any new schemas — do not inline if the type could be reused elsewhere

---

## Step 4 — Cross-Cut Updates

When an edit affects one part of the document, check and update these related areas in the same change:

| Operation | Also update |
|-----------|-------------|
| Add an operation | Root `tags` (if new tag); `components/securitySchemes` (if new scheme); error responses matching the document's error model |
| Add a path parameter | `required: true` for path params; consistent schema with other params of the same name |
| Add a new schema to `components/schemas` | Alphabetize keys; add `description` to every property |
| Add a security scheme | Add to `components/securitySchemes` AND apply via `security` at root or operation level |
| Add a webhook | Add to top-level `webhooks`; consider `components/pathItems` if reusable |
| Change a response shape | Check if other operations `$ref` the same schema; update `examples` to match the new shape |
| Add an SSE endpoint (3.2) | Add event schemas to `components/schemas`; add `itemSchema` on the `text/event-stream` media type |

---

## Step 5 — Validate

Run lint before AND after your edit:

```bash
bash scripts/lint.sh <target-file>
```

Report the before/after violation counts. Fix ALL new errors introduced by the edit. Address new warnings where feasible. Do not leave the file with more violations than it started with.

---

## Step 6 — Migration (3.1 → 3.2)

When the user requests a version upgrade, follow [references/migration-3.1-to-3.2.md](references/migration-3.1-to-3.2.md) step-by-step.

High-level migration summary:
1. Bump `openapi:` to `3.2.0`
2. Consider adding `$self` for multi-file OADs
3. Refactor SSE to use `itemSchema`
4. Move non-standard HTTP methods to `additionalOperations`
5. Migrate XML modeling to `nodeType`
6. Migrate non-JSON Example `value:` to `dataValue:`/`serializedValue:`
7. Add `defaultMapping` to Discriminators with optional properties
8. Adopt native `deviceAuthorization` flow if applicable
9. Re-run lint

---

## Common Edit Mistakes

| ❌ Wrong | ✅ Correct |
|----------|-----------|
| Removing a field without searching for `$ref` consumers | Search all `$ref` values pointing to it before deleting |
| Adding `nullable: true` | `type: ["string", "null"]` (3.1+) |
| Adding Schema scalar `example:` | `examples: [...]` (array) |
| Adding SSE endpoint without `itemSchema` (3.2) | Use `itemSchema` on the `text/event-stream` media type entry |
| Adding `encoding` alongside `prefixEncoding`/`itemEncoding` (3.2) | Mutually exclusive — use one or the other |
| Adding extension fields to a `$ref` object | Not allowed; extra properties on Reference Objects are silently ignored |
| Forgetting `required: true` on a path parameter | MUST be present and MUST be `true` for path params |
| Using both `example` and `examples` on the same Media Type | Mutually exclusive |
| Adding `in: querystring` with `schema`/`style` (3.2) | MUST use `content` form only |

---

## Additional Resources

- Field reference (3.1.2): [references/v3.1-quickref.md](references/v3.1-quickref.md)
- Field reference (3.2.0 deltas): [references/v3.2-quickref.md](references/v3.2-quickref.md)
- Design and security best practices: [references/best-practices.md](references/best-practices.md)
- SSE and streaming (3.2): [references/sse-and-streaming.md](references/sse-and-streaming.md)
- 3.1 → 3.2 migration checklist: [references/migration-3.1-to-3.2.md](references/migration-3.1-to-3.2.md)
