# OpenAPI Best Practices

Version-agnostic guidance applicable to OAS 3.1.2 and 3.2.0 documents.

---

## API Design

### Paths

- Use resource-oriented paths: `/users/{userId}/orders` not `/getUserOrders`
- Use plural nouns for collections: `/users`, `/orders`, `/payment-methods`
- Use kebab-case for multi-word path segments: `/payment-methods`, `/access-tokens`
- Nest resources only when the child is only meaningful within the parent (max 2 levels)
- Put the API version in the path: `/v1/`, `/v2/` — or use media type versioning consistently

### HTTP Methods

| Method | Semantics | Idempotent? | Safe? |
|--------|-----------|-------------|-------|
| GET | Read a resource | Yes | Yes |
| POST | Create, or non-idempotent action | No | No |
| PUT | Full replace (entire resource) | Yes | No |
| PATCH | Partial update | No (by default) | No |
| DELETE | Remove a resource | Yes | No |
| QUERY *(3.2)* | Safe read with a request body | Yes | Yes |

Avoid request bodies on GET, HEAD, DELETE — discouraged by OAS and HTTP semantics.

### Operation IDs

- MUST be unique (case-sensitive) across all operations in the document
- Use `verbNoun` camelCase: `listUsers`, `createOrder`, `getOrderById`, `patchUserAddress`, `deleteOrder`, `searchProducts`
- Be stable — `operationId` is used by code generators; renaming breaks generated SDKs

### Summary and Description

- `summary`: imperative mood, ≤120 chars: "List all users", "Create an order"
- `description`: CommonMark, explains behavior, constraints, side effects, and auth requirements
- Both SHOULD be present on every operation

### Tags

- Every operation MUST have `tags`
- Declare all tags at the root level with `name` + `description`
- In 3.2: use `summary`, `parent`, and `kind` to build a navigable tag hierarchy
- Group operations by resource domain (e.g. `users`, `orders`, `billing`)

---

## Schema Design

### Structure

- Define all reusable types in `components/schemas`; keep keys alphabetized
- Use `$ref` to avoid duplication — never inline the same structure in more than one place
- Add `description` to every property; be specific about constraints and valid values
- Set `required` for every property that MUST be present in requests/responses

### Nullability (3.1+)

```yaml
# Correct
type: ["string", "null"]

# Wrong — OAS 3.0 only
type: string
nullable: true
```

### Examples

```yaml
# Correct — JSON Schema array
examples:
  - "2024-01-15T10:30:00Z"

# Wrong — deprecated scalar
example: "2024-01-15T10:30:00Z"
```

### Closed Objects

Use `unevaluatedProperties: false` for objects that should not accept unknown fields:

```yaml
type: object
required: [id, name]
properties:
  id:
    type: string
  name:
    type: string
unevaluatedProperties: false
```

### Binary Content

Use `contentMediaType` and `contentEncoding` — not `format: binary`:

```yaml
profilePhoto:
  type: string
  contentMediaType: image/jpeg
  contentEncoding: base64
```

### Discriminators

- Only use `discriminator` alongside `oneOf`, `anyOf`, or `allOf`
- It MUST NOT change the JSON Schema validation outcome (hint only for tooling)
- 3.2: if the discriminator property is optional in any member schema, add `defaultMapping`

---

## Error Handling

Standardize on **RFC 9457 Problem Details** (`application/problem+json`):

```yaml
components:
  schemas:
    ProblemDetails:
      type: object
      properties:
        type:
          type: string
          format: uri
          description: URI identifying the problem type
        title:
          type: string
          description: Short human-readable summary (stable across occurrences)
        status:
          type: integer
          description: HTTP status code
        detail:
          type: string
          description: Human-readable explanation specific to this occurrence
        instance:
          type: string
          format: uri
          description: URI identifying this specific occurrence
  responses:
    Error:
      description: Unexpected error
      content:
        application/problem+json:
          schema:
            $ref: '#/components/schemas/ProblemDetails'
```

- Always declare a `default` response covering undeclared codes
- Model 4xx (client error) and 5xx (server error) distinctly
- Common status codes to declare: `400`, `401`, `403`, `404`, `409`, `422`, `429`, `500`
- Use ranges (`4XX`, `5XX`) for catch-all error groupings

---

## Security

### Scheme Selection

| Scenario | Recommended scheme |
|----------|--------------------|
| Machine-to-machine service | `oauth2` `clientCredentials` or `mutualTLS` |
| User-facing web app | `oauth2` `authorizationCode` + PKCE |
| Device / IoT (3.2) | `oauth2` `deviceAuthorization` |
| Internal service with JWT | `http` `bearer` |
| Third-party API key | `apiKey` with `in: header` |
| **Avoid** | `oauth2` `implicit` (IETF-deprecated), `http` `basic` in production |

### Declaration Rules

- Declare ALL schemes in `components/securitySchemes` with `description` explaining how to obtain credentials
- Set a **top-level `security`** array as the document-wide default
- Override `security` at operation level only when an operation differs from the default
- `[{}]` in `security` = auth is optional; `[]` on an operation = auth is explicitly not required
- Document every OAuth2 scope with a meaningful description

### Server Security

- ALL production `servers[].url` MUST use `https://`
- Development/staging servers may use `http://` but SHOULD have `description` labeling them as non-production
- Never embed credentials, tokens, or API keys in `servers[].url`
- Never put secrets in path parameters, query parameters, or headers that appear in server logs

### Defense in Depth

- Combine `mutualTLS` + `oauth2` for high-assurance endpoints
- For `apiKey`: MUST use `in: header` in production — query params appear in access logs, browser history, and Referer headers

---

## Examples

- Add `examples` (map of Example Objects) to every Media Type Object for request bodies and responses
- Add `example`/`examples` to parameters where the format is non-obvious
- Example values MUST be valid according to the referenced schema
- Use `externalValue` for large examples (CSV files, large JSON) that would bloat the spec
- 3.2: use `dataValue` for parsed representations; `serializedValue` for string-form of non-JSON

---

## Pagination

Choose **one** style and apply it consistently across all list endpoints:

### Cursor-Based (recommended for large or frequently-changing datasets)

```yaml
parameters:
  - name: cursor
    in: query
    schema:
      type: string
      description: Opaque cursor from previous response
  - name: limit
    in: query
    schema:
      type: integer
      minimum: 1
      maximum: 100
      default: 20
responses:
  "200":
    headers:
      Link:
        description: RFC 8288 pagination links (rel=next, rel=prev)
        schema:
          type: string
```

### Offset-Based

```yaml
parameters:
  - name: offset
    in: query
    schema:
      type: integer
      minimum: 0
      default: 0
  - name: limit
    in: query
    schema:
      type: integer
      minimum: 1
      maximum: 100
      default: 20
```

In OAS 3.2, use RFC 9264 `Link` header modeling (Header Object "Modeling Link Headers").

---

## Webhooks

- Declare stable, named webhooks in the top-level `webhooks` map
- Each webhook entry is a Path Item Object describing the shape of the incoming request
- Document the payload as a `requestBody` inside the webhook's POST/PUT operation
- Use `components/pathItems` for reusable webhook Path Item definitions
- Callbacks (tied to a specific operation) go in the operation's `callbacks` field — not in `webhooks`

---

## Documentation Quality

- `info.description`: explain the API's purpose, audience, auth flow summary, base URL, and rate limits
- `info.contact`: include team email or support URL
- `info.license`: use SPDX `identifier` for machine-readable license (e.g. `Apache-2.0`, `MIT`)
- `info.version`: use semantic versioning (`1.0.0`, `2.3.1`)
- `servers[*].description`: distinguish environments (Production, Staging, Local Dev)
- `tags[*].description`: explain what the tag group covers
- `externalDocs`: link to runbooks, changelogs, or detailed developer guides

---

## Versioning

- Use `info.version` for the document/API version (semantic versioning)
- The `openapi` field is the OAS specification version — distinct from `info.version`
- API version in URL path (`/v1/`, `/v2/`) is the most common and tooling-friendly strategy
- When breaking changes are needed, introduce a new version path prefix
