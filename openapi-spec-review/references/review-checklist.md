# OpenAPI Review Checklist

Walk each section. For each item mark: ✅ Pass | ❌ Fail | ⚠️ Partial | N/A

Map failures to severity: 🔴 Critical | 🟡 Major | 🔵 Minor | 🟢 Nice to have

---

## 1. Structural Validity

| # | Check | Sev if fail |
|---|-------|-------------|
| 1.1 | `openapi` field present and set to a valid version string (e.g. `3.1.2`, `3.2.0`) | 🔴 |
| 1.2 | `info.title` present (REQUIRED) | 🔴 |
| 1.3 | `info.version` present (REQUIRED) | 🔴 |
| 1.4 | At least one of `paths`, `webhooks`, or `components` is present | 🔴 |
| 1.5 | All `$ref` values resolve to existing targets within the document or reachable external documents | 🔴 |
| 1.6 | No circular reference chains that tooling cannot resolve | 🔴 |
| 1.7 | Reference Objects (`$ref`) have no extension (`x-`) or extra fields — they are silently ignored | 🟡 |
| 1.8 | All component map keys match `^[a-zA-Z0-9\.\-_]+$` | 🔴 |
| 1.9 | Path keys start with `/` | 🔴 |
| 1.10 | No duplicate operations (same HTTP method + path) | 🔴 |
| 1.11 | `operationId` values are unique (case-sensitive) across ALL operations | 🔴 |
| 1.12 | `tags` used in operations are all declared at the root level | 🟡 |
| 1.13 | `servers[*].url` does NOT include a query string or fragment | 🔴 |
| 1.14 | Server Variable `enum` is non-empty if present; `default` is in `enum` | 🔴 |
| 1.15 | `in: path` parameters have `required: true` | 🔴 |
| 1.16 | Each path template `{param}` has a corresponding Parameter Object with `in: path` | 🔴 |
| 1.17 | Parameter Objects don't declare both `schema` and `content` (mutually exclusive) | 🔴 |
| 1.18 | Parameter `content` map has exactly one entry when used | 🔴 |
| 1.19 | License Object uses either `identifier` OR `url` — not both | 🔴 |
| 1.20 | `deepObject` style is not used with `explode: false` (undefined behavior) | 🟡 |

---

## 2. Schema Correctness

| # | Check | Sev if fail |
|---|-------|-------------|
| 2.1 | No `nullable: true` anywhere — use `type: ["string", "null"]` (OAS 3.1+) | 🔴 |
| 2.2 | No Schema Object `example` (scalar) — use `examples: [...]` (JSON Schema array) | 🟡 |
| 2.3 | All schemas in `components/schemas` have a `description` | 🔵 |
| 2.4 | Schema properties that are mandatory appear in `required` arrays | 🟡 |
| 2.5 | No unintentional free-form objects (`type: object` with no `properties` or `additionalProperties`) | 🟡 |
| 2.6 | Strictly closed objects use `unevaluatedProperties: false` | 🔵 |
| 2.7 | `discriminator` is only used alongside `oneOf`, `anyOf`, or `allOf` | 🔴 |
| 2.8 | `discriminator` does NOT change JSON Schema validation outcome — it is a hint only | 🟡 |
| 2.9 | `discriminator.mapping` values use `./` prefix for relative URIs (not component names) | 🟡 |
| 2.10 | Binary strings use `contentMediaType` + `contentEncoding` — not `format: binary` (3.1+) | 🟡 |
| 2.11 | Format hints are used where appropriate: `date`, `date-time`, `uuid`, `uri`, `email`, `int32`, `int64` | 🔵 |
| 2.12 | Enum values have `description` explaining each option if not self-explanatory | 🟢 |
| 2.13 | **(3.2)** Optional discriminator property has `defaultMapping` set | 🟡 |
| 2.14 | **(3.2)** XML schemas use `nodeType` instead of deprecated `attribute`/`wrapped` | 🟡 |

---

## 3. Operations

| # | Check | Sev if fail |
|---|-------|-------------|
| 3.1 | Every operation has `operationId` | 🔴 |
| 3.2 | `operationId` uses consistent naming (`verbNoun` camelCase or other agreed convention) | 🔵 |
| 3.3 | Every operation has `summary` (≤120 chars, imperative mood) | 🟡 |
| 3.4 | Every operation has `description` | 🟡 |
| 3.5 | Every operation has `tags` | 🟡 |
| 3.6 | No request bodies on GET or HEAD (SHOULD be avoided per OAS + HTTP semantics) | 🟡 |
| 3.7 | `allowEmptyValue` is NOT used on any parameter (deprecated, NOT RECOMMENDED) | 🟡 |
| 3.8 | No duplicate parameters (same `name` + `in`) within a single operation or path item | 🔴 |
| 3.9 | Parameters use appropriate `style` for their `in` type (see v3.1-quickref.md style table) | 🟡 |
| 3.10 | **(3.2)** `in: querystring` does not coexist with any `in: query` parameter on the same operation | 🔴 |
| 3.11 | **(3.2)** `in: querystring` parameters use `content` form — NOT `schema`/`style`/`explode` | 🔴 |

---

## 4. Responses and Error Handling

| # | Check | Sev if fail |
|---|-------|-------------|
| 4.1 | Every operation has at least one response | 🔴 |
| 4.2 | Every Response Object has `description` (REQUIRED) | 🔴 |
| 4.3 | At least one 2xx response declared per operation | 🟡 |
| 4.4 | 4xx responses declared (at minimum: `400`, `401`, `403`, `404` where applicable) | 🟡 |
| 4.5 | A `default` or `5XX` response covers unexpected server errors | 🟡 |
| 4.6 | `Content-Type` is NOT set in response `headers` (it is ignored per OAS spec) | 🟡 |
| 4.7 | Error responses use a consistent schema across all operations | 🟡 |
| 4.8 | Error responses use `application/problem+json` (RFC 9457) | 🟢 |
| 4.9 | Response content has `examples` for every declared media type | 🟡 |
| 4.10 | Example values are valid according to their referenced schema | 🟡 |
| 4.11 | **(3.2)** Non-JSON Example Objects use `dataValue`/`serializedValue` — NOT `value` | 🟡 |

---

## 5. Security

| # | Check | Sev if fail |
|---|-------|-------------|
| 5.1 | All security schemes referenced in `security` arrays are declared in `components/securitySchemes` | 🔴 |
| 5.2 | A top-level `security` array is set as the document-wide default | 🟡 |
| 5.3 | Security scheme `description` explains how to obtain credentials | 🟡 |
| 5.4 | OAuth2 scopes are listed with meaningful descriptions | 🟡 |
| 5.5 | `oauth2` `implicit` flow is NOT used (IETF-deprecated) | 🟡 |
| 5.6 | `http` `basic` scheme is NOT used in production | 🟡 |
| 5.7 | `apiKey` is NOT set with `in: query` — credentials in query strings appear in logs | 🔴 |
| 5.8 | All production `servers[].url` use `https://` | 🔴 |
| 5.9 | Credentials and tokens are NOT embedded in `servers[].url` | 🔴 |
| 5.10 | Operations that allow unauthenticated access explicitly set `security: []` | 🟡 |
| 5.11 | Security scheme component names do NOT look like URIs (component name takes precedence in lookup) | 🟡 |
| 5.12 | **(3.2)** Deprecated security schemes have `deprecated: true` set | 🔵 |
| 5.13 | High-assurance endpoints use `mutualTLS` or layered (`mutualTLS` + `oauth2`) security | 🟢 |
| 5.14 | `bearerFormat` is documented when `scheme: bearer` is used | 🔵 |

---

## 6. Examples

| # | Check | Sev if fail |
|---|-------|-------------|
| 6.1 | Request body Media Type Objects have `examples` | 🟡 |
| 6.2 | Response Media Type Objects have `examples` | 🟡 |
| 6.3 | Parameters have `example`/`examples` for non-obvious formats (UUIDs, special date ranges, etc.) | 🟢 |
| 6.4 | `value` and `externalValue` are NOT both set on the same Example Object | 🔴 |
| 6.5 | `example` and `examples` are NOT both set on the same Media Type or Parameter Object | 🔴 |
| 6.6 | **(3.2)** `value` is NOT used for non-JSON serialization targets | 🟡 |
| 6.7 | Large binary examples use `externalValue` URI reference rather than embedding | 🔵 |

---

## 7. Documentation Quality

| # | Check | Sev if fail |
|---|-------|-------------|
| 7.1 | `info.description` explains the API's purpose and target audience | 🟡 |
| 7.2 | `info.contact` is present with a `name` + `email` or `url` | 🟡 |
| 7.3 | `info.license` is present with a `name` | 🟡 |
| 7.4 | `info.license` uses SPDX `identifier` (3.1+) for machine-readable license | 🔵 |
| 7.5 | `info.version` uses semantic versioning | 🔵 |
| 7.6 | `externalDocs.url` values resolve and are reachable | 🟡 |
| 7.7 | All Server Objects have `description` distinguishing their environment | 🔵 |
| 7.8 | Root `tags` have `description` | 🟡 |
| 7.9 | CommonMark in descriptions is well-formed (no broken syntax, unmatched backticks) | 🔵 |
| 7.10 | **(3.2)** Tags use `summary` for one-liners and `description` for detail | 🟢 |
| 7.11 | **(3.2)** Tags use `kind` where applicable for machine-readable categorization | 🟢 |

---

## 8. Versioning and Pagination

| # | Check | Sev if fail |
|---|-------|-------------|
| 8.1 | API version appears in path (`/v1/`, `/v2/`) or versioning strategy is consistently documented | 🟡 |
| 8.2 | Pagination parameters are consistent across all list endpoints (same names, same defaults) | 🟡 |
| 8.3 | List responses document next-page indicator (cursor or total/offset) | 🟡 |
| 8.4 | `Link` headers for pagination are declared per RFC 8288 / RFC 9264 | 🟢 |
| 8.5 | Breaking changes are gated behind a new API version (or there is a documented compatibility policy) | 🟡 |

---

## 9. Webhooks and SSE

*(Omit this section if the spec has no `webhooks` or streaming media types)*

| # | Check | Sev if fail |
|---|-------|-------------|
| 9.1 | Named webhooks are declared in top-level `webhooks` (not as callbacks unless tied to a specific operation) | 🟡 |
| 9.2 | Webhook operations describe the incoming request shape via `requestBody` | 🟡 |
| 9.3 | **(3.2)** SSE endpoints use `itemSchema` on `text/event-stream` — NOT raw `type: string` | 🟡 |
| 9.4 | **(3.2)** SSE event shape has `data` (required), `event`, `id`, `retry: integer minimum 0` | 🟡 |
| 9.5 | **(3.2)** Typed SSE events use `discriminator` on `event` field with `oneOf` | 🟢 |
| 9.6 | **(3.2)** Sequential media types use `itemSchema` for per-item validation | 🟡 |
| 9.7 | **(3.2)** `encoding` is NOT present alongside `prefixEncoding` or `itemEncoding` | 🔴 |
| 9.8 | **(3.2)** Unbounded streams declare `maxItems` or `maxLength` where appropriate | 🟢 |
| 9.9 | SSE endpoints include `Cache-Control: no-cache` header declaration | 🔵 |

---

## 10. Version-Specific Rules

*(Omit 3.2 rows when reviewing a 3.1 spec)*

| # | Check | Applies to | Sev if fail |
|---|-------|-----------|-------------|
| 10.1 | **(3.2)** XML schemas use `nodeType` instead of deprecated `attribute: true` | 3.2 | 🟡 |
| 10.2 | **(3.2)** XML schemas use `nodeType` instead of deprecated `wrapped: true` | 3.2 | 🟡 |
| 10.3 | **(3.2)** `encoding` absent when `prefixEncoding` or `itemEncoding` is set | 3.2 | 🔴 |
| 10.4 | **(3.2)** OAuth2 device flow uses `deviceAuthorization` with `deviceAuthorizationUrl` | 3.2 | 🟡 |
| 10.5 | **(3.2)** `$self` present and resolves for multi-file OADs | 3.2 | 🟢 |
| 10.6 | **(3.2)** JSON Schema dialect URI is `https://spec.openapis.org/oas/3.1/dialect/base` (unchanged in 3.2) | 3.2 | 🔴 |
| 10.7 | **(3.1+)** No `nullable: true` (OAS 3.0 pattern) | 3.1, 3.2 | 🔴 |
| 10.8 | **(3.1+)** `examples` (array) used instead of deprecated scalar `example` on schemas | 3.1, 3.2 | 🟡 |
| 10.9 | **(3.1)** `pathItems` in `components` are used for reusable webhook Path Items (not direct $ref to paths) | 3.1 | 🟢 |
| 10.10 | **(3.2)** `additionalOperations` used for non-standard HTTP methods (not `x-` extensions) | 3.2 | 🔵 |
