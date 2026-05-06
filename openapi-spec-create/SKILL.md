---
name: openapi-spec-create
description: Creates new OpenAPI 3.1.2 or 3.2.0 specification documents from scratch. Covers version selection, API design, path and schema modeling, security schemes, error handling, webhooks, SSE streaming, and Spectral validation. Use when authoring a new OpenAPI spec, OAS document, swagger file, API description, openapi.yaml, or when the user says "create an OpenAPI spec", "write an API spec", "generate openapi.yaml", "design a REST API", or mentions OAS 3.1, OAS 3.2, Server-Sent Events, webhooks, OAuth2 device flow, or wants a new API contract.
disable-model-invocation: true
---

# OpenAPI Spec: Create

## Prerequisites

`npx` must be available. The lint script auto-downloads `@stoplight/spectral-cli` on first run via `npx --yes`.

> Note: Spectral's `spectral:oas` ruleset is primarily tested against OAS 3.0/3.1. Custom rules in `scripts/spectral.yaml` cover 3.2-specific items the bundled ruleset misses.

---

## Step 1 — Choose Version

If the user has not specified a version, ask:

> **Which OpenAPI version?**
> - **3.2.0** *(recommended)* — native SSE/streaming (`itemSchema`), `query` method, `additionalOperations`, hierarchical tags, OAuth2 device flow, XML `nodeType`
> - **3.1.2** — wider tooling support today, full JSON Schema 2020-12 alignment, webhooks, `pathItems` in components
>
> Default: **3.2.0** unless the user's tooling or code generators require 3.1.

---

## Step 2 — Choose Format

- Default: **YAML** (`openapi.yaml`) — more readable, YAML 1.2 is RECOMMENDED by the spec (OAS 3.2 cites RFC9512 §3.4)
- Offer **JSON** if the project already uses JSON throughout
- If the user has an existing file, match its format

---

## Step 3 — API Interview

Gather the following before writing a single line of YAML. Prompt for any missing items:

| Item | Why it matters |
|------|----------------|
| `info.title` + `info.version` | REQUIRED fields |
| `info.description` + contact | Guides consumers and support |
| Base server URLs + environments | Drives SDK generation |
| Authentication scheme(s) | Shapes every operation's `security` |
| Top-level resources | Drives path and schema structure |
| Expected HTTP operations | GET/POST/PUT/PATCH/DELETE per resource |
| Error response model | RFC 9457 problem details or custom |
| Pagination style | Cursor-based or page+size |
| Webhooks or SSE streaming? | 3.2 required for native SSE (`itemSchema`) |
| Non-standard HTTP methods? | 3.2 `query` / `additionalOperations` needed |

---

## Step 4 — Choose and Fill a Template

Read the appropriate skeleton from `templates/`:

| Scenario | Template file |
|----------|---------------|
| 3.1, basic REST API | `templates/skeleton-3.1.yaml` |
| 3.2, basic REST API | `templates/skeleton-3.2.yaml` |
| 3.2, includes SSE endpoint | `templates/skeleton-3.2-sse.yaml` |
| 3.2, includes OAuth2 device flow | `templates/skeleton-3.2-oauth-device.yaml` |

Replace every `<placeholder>` with content from the API interview. Do NOT invent paths or operations that were not discussed.

---

## Step 5 — Build Operations

For each resource and operation:

1. Choose an HTTP method that matches HTTP semantics (GET read, POST create/action, PUT full replace, PATCH partial update, DELETE remove, QUERY safe+body in 3.2)
2. Set a unique, stable `operationId` using `verbNoun` camelCase (e.g. `listUsers`, `createOrder`, `getOrderById`, `patchUserAddress`, `deleteOrder`)
3. Assign `tags` matching declared root-level tags
4. Write `summary` (≤120 chars, imperative mood) and `description` (CommonMark, detailed)
5. Declare path parameters with `required: true` and a schema
6. Reference request/response schemas via `$ref` to `components/schemas` — avoid inlining reusable types
7. Add `examples` (plural array / map — NOT the deprecated scalar `example`) to every Media Type Object
8. Include 4xx and 5xx responses using the declared error schema
9. Apply `security` at operation level only when it differs from the top-level default

Refer to field-by-field constraints in [references/v3.1-quickref.md](references/v3.1-quickref.md) or [references/v3.2-quickref.md](references/v3.2-quickref.md).

---

## Step 6 — Schemas

- Define all reusable types in `components/schemas`; keep keys alphabetized
- Nullability: `type: ["string", "null"]` — **never** `nullable: true` (3.0-only)
- Use `examples: [...]` (JSON Schema array) — **never** the deprecated scalar `example`
- Use `$ref` to avoid duplication across paths
- Add `description` to every property
- Use `unevaluatedProperties: false` for strictly closed objects
- Binary content: use `contentMediaType` + `contentEncoding` instead of `format: binary`

---

## Step 7 — Security

Follow [references/best-practices.md](references/best-practices.md) → Security section. Quick rules:

- Declare ALL schemes in `components/securitySchemes`
- Set a top-level `security` array as the default; override per-operation only when needed
- Prefer `oauth2` `authorizationCode`+PKCE or `clientCredentials` over `implicit` (IETF-deprecated)
- For `apiKey`: use `in: header` — never `in: query` (query params appear in logs)
- All production `servers[].url` MUST use `https://`
- 3.2: use native `deviceAuthorization` flow for device/IoT auth

---

## Step 8 — Validate

```bash
bash scripts/lint.sh openapi.yaml
```

Fix **all errors**. Address warnings where feasible. Do not declare done until lint passes without new errors.

---

## Common Mistakes

| ❌ Wrong | ✅ Correct |
|----------|-----------|
| `nullable: true` | `type: ["string", "null"]` |
| Schema `example: value` (scalar) | `examples: [value]` (JSON Schema array) |
| XML `attribute: true` in 3.2 | `nodeType: attribute` |
| XML `wrapped: true` in 3.2 | `nodeType: element` with appropriate nesting |
| Example `value:` for non-JSON in 3.2 | `dataValue:` or `serializedValue:` |
| `Content-Type` in response `headers` | Omit — it is ignored per spec |
| Extension fields on a `$ref` object | Not allowed; extra properties are silently ignored |
| `allowEmptyValue: true` | Remove — deprecated and NOT RECOMMENDED |
| Query or fragment in `servers[].url` | MUST NOT include query or fragment |
| Empty `enum` on Server Variable | MUST have ≥1 value; `default` MUST be in `enum` |
| Duplicate `operationId` | MUST be unique (case-sensitive) across ALL operations |
| Both `example` and `examples` on same object | Mutually exclusive |
| `encoding` with `prefixEncoding`/`itemEncoding` (3.2) | Mutually exclusive — use one or the other |
| `in: querystring` with `schema`/`style` (3.2) | MUST use `content` form only |

---

## Additional Resources

- Field-by-field reference (3.1.2): [references/v3.1-quickref.md](references/v3.1-quickref.md)
- Field-by-field reference (3.2.0 deltas): [references/v3.2-quickref.md](references/v3.2-quickref.md)
- Design and security best practices: [references/best-practices.md](references/best-practices.md)
- SSE and streaming (3.2): [references/sse-and-streaming.md](references/sse-and-streaming.md)
