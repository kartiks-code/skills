# SSE and Streaming in OpenAPI 3.2

> SSE and sequential media types require **OAS 3.2**. OAS 3.1 has no native modeling for streaming responses.
> For a 3.1 workaround, see the "OAS 3.1 Workaround" section at the bottom.

---

## Core Concept: `schema` vs `itemSchema`

OAS 3.2 distinguishes two schema levels for sequential content:

| Field | Validates |
|-------|-----------|
| `schema` | The complete buffered content (entire logical array) |
| `itemSchema` | Each individual item as it streams, after type-specific parsing |

Use `schema` for bounded responses where you buffer the whole body.  
Use `itemSchema` for unbounded streams validated item-by-item.  
Both can be present simultaneously.

---

## Supported Sequential Media Types

| Media type | Standard |
|------------|----------|
| `text/event-stream` | Server-Sent Events (SSE) spec |
| `application/jsonl` | JSON Lines (common, not IANA-registered) |
| `application/x-ndjson` | Newline-delimited JSON |
| `application/json-seq` | RFC7464 |
| `application/geo+json-seq` | RFC8091 |
| `multipart/mixed` | Streaming multipart |

---

## Server-Sent Events (SSE)

### Generic Event Shape

The SSE spec defines these fields per event (OAS 3.2 §4.14.6.3):

```yaml
components:
  schemas:
    SseEvent:
      type: object
      required:
        - data
      properties:
        data:
          type: string
          description: Event payload (required by SSE spec)
        event:
          type: string
          description: Event type name; omitted events are treated as "message"
        id:
          type: string
          description: Event ID for Last-Event-ID reconnect header
        retry:
          type: integer
          minimum: 0
          description: Reconnect delay in milliseconds
```

SSE parsing rules:
- Fields with unknown names (e.g. `unknownField:`) are **ignored** by the SSE parser
- Comment lines (starting with `:`) are **ignored**
- Multi-line field values are **combined**
- `retry` is always an integer (milliseconds)
- Fields without explicit types in SSE are treated as **strings**

### Basic SSE Response

```yaml
paths:
  /events:
    get:
      operationId: streamEvents
      summary: Subscribe to real-time event stream
      tags: [events]
      security:
        - bearerAuth: []
      responses:
        '200':
          description: SSE stream of events
          headers:
            Cache-Control:
              schema:
                type: string
                const: no-cache
          content:
            text/event-stream:
              itemSchema:
                $ref: '#/components/schemas/SseEvent'
        '401':
          $ref: '#/components/responses/Unauthorized'
```

### Typed Event Channels (Discriminated by `event`)

Use `oneOf` + `discriminator` keyed on the `event` field for strongly-typed channels:

```yaml
components:
  schemas:
    SseEvent:
      oneOf:
        - $ref: '#/components/schemas/UserCreatedEvent'
        - $ref: '#/components/schemas/OrderShippedEvent'
        - $ref: '#/components/schemas/GenericEvent'
      discriminator:
        propertyName: event
        mapping:
          user.created: '#/components/schemas/UserCreatedEvent'
          order.shipped: '#/components/schemas/OrderShippedEvent'
        # In 3.2: add defaultMapping if event is optional
        defaultMapping:
          $ref: '#/components/schemas/GenericEvent'

    UserCreatedEvent:
      type: object
      required: [event, data]
      properties:
        event:
          type: string
          const: user.created
        id:
          type: string
        data:
          type: string
          contentMediaType: application/json
          contentSchema:
            $ref: '#/components/schemas/User'

    OrderShippedEvent:
      type: object
      required: [event, data]
      properties:
        event:
          type: string
          const: order.shipped
        id:
          type: string
        data:
          type: string
          contentMediaType: application/json
          contentSchema:
            $ref: '#/components/schemas/Order'

    GenericEvent:
      type: object
      required: [data]
      properties:
        event:
          type: string
        id:
          type: string
        data:
          type: string
        retry:
          type: integer
          minimum: 0
```

> **Note:** `contentSchema` is a non-validating keyword by default — it documents the embedded JSON structure without enforcing it during schema validation. Use it for documentation and tooling hints.

### JSON in `data` Field

When SSE `data` contains a JSON payload:

```yaml
data:
  type: string
  contentMediaType: application/json
  contentSchema:
    $ref: '#/components/schemas/MyPayload'
```

### Full SSE Endpoint Example

```yaml
paths:
  /stream/events:
    get:
      operationId: streamEvents
      summary: Subscribe to the real-time event stream
      description: |
        Returns a Server-Sent Events (SSE) stream. The connection stays open
        until the client disconnects. Reconnect using the `Last-Event-ID` header.
      tags: [events]
      parameters:
        - name: types
          in: query
          description: Filter to specific event types
          style: form
          explode: false
          schema:
            type: array
            items:
              type: string
      security:
        - bearerAuth: []
      responses:
        '200':
          description: SSE stream
          headers:
            Cache-Control:
              schema:
                type: string
                const: no-cache
            X-Accel-Buffering:
              schema:
                type: string
                const: "no"
          content:
            text/event-stream:
              itemSchema:
                $ref: '#/components/schemas/SseEvent'
        '401':
          $ref: '#/components/responses/Unauthorized'
        '403':
          $ref: '#/components/responses/Forbidden'
```

---

## Sequential JSON (JSON Lines / NDJSON)

```yaml
paths:
  /logs:
    get:
      operationId: streamLogs
      summary: Stream application logs
      responses:
        '200':
          description: Log stream
          content:
            application/jsonl:
              schema:
                type: array
                maxItems: 10000
                description: Complete buffered log array (for bounded responses)
              itemSchema:
                $ref: '#/components/schemas/LogEntry'
```

Use `schema` when the full array is bounded and buffered.  
Use `itemSchema` for unbounded streams validated per-line.  
Use both when you want to document both dimensions.

---

## Bounding Streams

- `maxItems` on the array in `schema` bounds a buffered sequential response
- `maxLength` on a string/binary `schema` bounds a streaming binary response
- Both MAY be evaluated outside normal JSON Schema processing for binary streams

```yaml
content:
  application/octet-stream:
    schema:
      type: string
      contentMediaType: application/octet-stream
      maxLength: 104857600  # 100 MB maximum
```

---

## Streaming Multipart

```yaml
content:
  multipart/mixed:
    schema:
      type: array
      prefixItems:
        - $ref: '#/components/schemas/MetadataPart'
      items:
        $ref: '#/components/schemas/DataChunk'
    prefixEncoding:
      '0':
        contentType: application/json
    itemEncoding:
      contentType: application/octet-stream
```

- `prefixEncoding` keys correspond to `prefixItems` indices (0-based strings)
- `itemEncoding` applies to items covered by the `items` keyword
- One level of nesting MUST be supported; deeper levels are implementation-defined
- `encoding` MUST NOT be present when `prefixEncoding` or `itemEncoding` is set

---

## OAS 3.1 Workaround (Informational)

OAS 3.1 has no `itemSchema`, no `prefixEncoding`, and no native streaming modeling.

For SSE in 3.1 specs:
1. Use `text/event-stream` as the media type key in `content`
2. Set `schema` to `type: string` or a free-form schema
3. Add a `description` explaining the SSE format and event shapes
4. Consider linking to external documentation via `externalDocs`

**The primary motivation for upgrading to OAS 3.2 is native streaming support.**

Example 3.1 workaround:
```yaml
content:
  text/event-stream:
    schema:
      type: string
      description: |
        Server-Sent Events stream. Each event has the format:
        ```
        event: <event-type>
        id: <event-id>
        data: <json-payload>
        ```
        Event types: user.created, order.shipped
```
