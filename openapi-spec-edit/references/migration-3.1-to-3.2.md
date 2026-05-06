# OpenAPI 3.1 → 3.2 Migration Checklist

Work through each section in order. Run `bash scripts/lint.sh` after completing all sections.

Mark each item: ✅ Done | ⏭ Skipped (N/A) | ❌ Blocked

---

## 1. Update the Version Field

```yaml
# Before
openapi: 3.1.2

# After
openapi: 3.2.0
```

---

## 2. Consider Adding `$self` (Multi-File OADs)

If this is a multi-document OAD (uses `$ref` across files), add `$self` to the entry document:

```yaml
openapi: 3.2.0
$self: https://your-registry.example.com/specs/my-api.yaml
```

OAS 3.2 implementations MUST use `$self` when present to resolve reference targets. Using other URIs (e.g. retrieval URI) is allowed as an implementation extension but NOT RECOMMENDED.

Skip this step if the spec is a single self-contained file.

---

## 3. SSE / Streaming Endpoints

For any response using `text/event-stream`, `application/jsonl`, `application/x-ndjson`, `application/json-seq`, or `multipart/mixed`:

**Before (3.1 workaround):**
```yaml
content:
  text/event-stream:
    schema:
      type: string
      description: SSE stream — event format documented externally
```

**After (3.2 native):**
```yaml
content:
  text/event-stream:
    itemSchema:
      $ref: '#/components/schemas/SseEvent'
```

Add the appropriate event schemas to `components/schemas`. See `sse-and-streaming.md` for the full generic event shape and typed discriminated event patterns.

---

## 4. Non-Standard HTTP Methods

If the API uses methods beyond the OAS fixed set (GET, PUT, POST, DELETE, OPTIONS, HEAD, PATCH, TRACE):

**Before (3.1 — not natively supported):**
```yaml
# Had to use x- extensions or omit entirely
x-custom-methods:
  COPY:
    ...
```

**After (3.2 native):**
```yaml
/files/{fileId}:
  get:
    operationId: getFile
    # ...
  additionalOperations:
    COPY:
      operationId: copyFile
      summary: Copy a file to a new location
      # ... full Operation Object
    MOVE:
      operationId: moveFile
      # ...
```

Keys in `additionalOperations` MUST NOT duplicate methods already in fixed fields.

---

## 5. QUERY Method

If the API has safe read operations that need a request body (e.g. complex searches, filtered aggregations):

```yaml
/resources:
  query:
    operationId: searchResources
    summary: Search resources with complex filters
    requestBody:
      required: true
      content:
        application/json:
          schema:
            $ref: '#/components/schemas/SearchRequest'
    responses:
      '200':
        description: Search results
        content:
          application/json:
            schema:
              $ref: '#/components/schemas/SearchResults'
```

Skip if all read operations use GET with query parameters.

---

## 6. XML Object Modeling

If any schemas use XML Objects with `attribute: true` or `wrapped: true`:

**Before (3.1, deprecated in 3.2):**
```yaml
myProperty:
  type: string
  xml:
    attribute: true

myArray:
  type: array
  items:
    type: string
  xml:
    wrapped: true
    name: items
```

**After (3.2):**
```yaml
myProperty:
  type: string
  xml:
    nodeType: attribute

myArray:
  type: array
  items:
    type: string
    xml:
      nodeType: element
      name: item
  xml:
    nodeType: element
    name: items
```

See the OAS 3.2 XML Object specification for complete modeling guidance.

---

## 7. Example Objects with Non-JSON Serializations

If any Example Objects use `value:` for binary, CSV, XML, or other non-JSON content:

**Before (3.1):**
```yaml
examples:
  csvExample:
    value: "id,name\n1,Alice\n2,Bob"
  binaryExample:
    value: "<binary data>"
```

**After (3.2):**
```yaml
examples:
  csvExample:
    serializedValue: "id,name\n1,Alice\n2,Bob"
  binaryExample:
    externalValue: https://example.com/samples/binary-example.bin
```

- Use `dataValue` for the parsed data representation
- Use `serializedValue` for the string-form of the serialized value
- Use `externalValue` for binary or very large examples
- `value` remains valid for JSON-serialized examples

---

## 8. Discriminator with Optional Discriminating Property

If any Discriminator Object's `propertyName` refers to a property that is NOT `required` in all member schemas:

**Before (3.1 — behavior when property is absent was undefined):**
```yaml
discriminator:
  propertyName: type
  mapping:
    dog: '#/components/schemas/Dog'
    cat: '#/components/schemas/Cat'
```

**After (3.2 — explicit fallback required):**
```yaml
discriminator:
  propertyName: type
  mapping:
    dog: '#/components/schemas/Dog'
    cat: '#/components/schemas/Cat'
  defaultMapping:
    $ref: '#/components/schemas/UnknownAnimal'
```

Add `defaultMapping` pointing to a fallback schema for the case where `type` is absent or its value is not in `mapping`.

---

## 9. OAuth2 Device Authorization Flow

If the API supports the device authorization grant (RFC 8628):

**Before (3.1 — not natively supported):**
```yaml
# Had to use extensions or clientCredentials as a workaround
```

**After (3.2 native):**
```yaml
components:
  securitySchemes:
    deviceAuth:
      type: oauth2
      description: OAuth 2.0 Device Authorization Grant (RFC 8628)
      flows:
        deviceAuthorization:
          deviceAuthorizationUrl: https://auth.example.com/device/authorize
          tokenUrl: https://auth.example.com/token
          scopes:
            read: Read access
            write: Write access
```

---

## 10. OAuth2 Server Metadata URL (Optional)

If your authorization server publishes RFC 8414 metadata, add `oauth2MetadataUrl`:

```yaml
components:
  securitySchemes:
    myOAuth:
      type: oauth2
      oauth2MetadataUrl: https://auth.example.com/.well-known/oauth-authorization-server
      flows:
        # ...
```

---

## 11. Hierarchical Tags (Optional Enhancement)

Organize tags into a hierarchy using the new 3.2 tag fields:

```yaml
tags:
  - name: payments
    description: All payment-related operations
    kind: domain
  - name: payments/cards
    parent: payments
    summary: Card payment operations
    kind: resource
  - name: payments/bank-transfers
    parent: payments
    summary: Bank transfer operations
    kind: resource
```

`parent` MUST reference an existing tag name. MUST NOT be circular.

---

## 12. Reusable Media Types in `components` (Optional Enhancement)

Extract frequently-repeated Media Type Objects into `components/mediaTypes`:

```yaml
components:
  mediaTypes:
    JsonApiResponse:
      schema:
        $ref: '#/components/schemas/ResponseEnvelope'
      examples:
        default:
          $ref: '#/components/examples/DefaultResponse'
```

Reference as: `$ref: '#/components/mediaTypes/JsonApiResponse'`

---

## 13. `in: querystring` Parameter (Optional)

If a non-standard framework consumes the entire query string as a single value:

```yaml
parameters:
  - name: q
    in: querystring
    content:
      application/x-www-form-urlencoded:
        schema:
          $ref: '#/components/schemas/QueryParams'
```

MUST NOT coexist with any `in: query` parameters on the same operation or path item.

---

## 14. Re-Run Validation

```bash
bash scripts/lint.sh openapi.yaml
```

Fix all errors. Review all warnings. The migration is complete when lint passes without regressions.

---

## Migration Quick Reference Table

| 3.1 Pattern | 3.2 Equivalent | Breaking? |
|-------------|----------------|-----------|
| `openapi: 3.1.x` | `openapi: 3.2.0` | No |
| SSE as `type: string` | `itemSchema` on `text/event-stream` | No (additive) |
| `x-` extension for COPY/MOVE/etc. | `additionalOperations` | No |
| No native QUERY method | `query` field on Path Item | No |
| `attribute: true` on XML Object | `nodeType: attribute` | No |
| `wrapped: true` on XML Object | `nodeType: element` | No |
| `value:` for non-JSON examples | `dataValue:` / `serializedValue:` | No |
| Discriminator with optional property | Add `defaultMapping` | No |
| `clientCredentials` as device workaround | `deviceAuthorization` flow | No |
| Missing device auth endpoint | `oauth2MetadataUrl` | No |
