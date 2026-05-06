# OpenAPI Spec Skills

Three AI agent skills for authoring, editing, and reviewing OpenAPI specifications (OAS 3.1.2 and 3.2.0). Install them once and your AI coding assistant will follow rigorous, spec-correct workflows whenever you work with OpenAPI documents.

---

## Skills

### `openapi-spec-create`

**Create a new OpenAPI spec from scratch.**

Guides the AI through an structured 8-step workflow:
1. Pick OAS version (3.1.2 or 3.2.0, with version tradeoff explanation)
2. Choose YAML or JSON format
3. Run an API interview to gather all required information before writing a single line
4. Select and fill the right skeleton template (basic REST, SSE streaming, OAuth2 device flow)
5. Build each operation with correct `operationId`, tags, summaries, `$ref`-based schemas, and examples
6. Define all schemas in `components/schemas` with proper nullability and no deprecated fields
7. Declare security schemes correctly (no `implicit` flow, no API keys in query params, HTTPS-only)
8. Validate with Spectral lint and fix all errors before declaring done

**Trigger phrases:** "create an OpenAPI spec", "write an API spec", "generate openapi.yaml", "design a REST API", "new OAS document"

---

### `openapi-spec-edit`

**Edit or update an existing OpenAPI spec.**

Reads the target file first to detect OAS version and format, then:
- Plans the edit before touching the file (what changes, what doesn't, version-specific concerns)
- Raises warnings for breaking changes (renaming `operationId`, removing response fields, adding `required` to existing schemas)
- Flags features that require a version upgrade (SSE needs 3.2, `additionalOperations` needs 3.2)
- Edits minimally — preserves indentation, comments, and key ordering
- Applies cross-cut updates (e.g. adding an operation also updates root tags, error responses, securitySchemes)
- Runs Spectral lint before and after; reports the delta; fixes all new errors
- Handles full 3.1 → 3.2 migration when requested, following a step-by-step checklist

**Trigger phrases:** "add an endpoint to", "update the API spec", "add SSE to", "migrate to 3.2", "change the response schema", "edit the swagger file"

---

### `openapi-spec-review`

**Audit an existing OpenAPI spec for correctness, security, and completeness.**

Produces a structured markdown report with severity-tagged findings:

| Symbol | Level | Meaning |
|--------|-------|---------|
| 🔴 | Critical | Invalid per OAS standard, or a security vulnerability |
| 🟡 | Major | Technically valid but violates best practices or harms consumers |
| 🔵 | Minor | Style or consistency issue |
| 🟢 | Nice to have | Optional DX improvement |

Review covers:
- Spectral lint (mapped to severity symbols)
- Structural validity (REQUIRED fields, key format constraints)
- Schema correctness (nullability, examples, discriminators, binary encoding)
- Operation completeness (operationId, summary, description, tags, parameters)
- Response completeness (4xx/5xx coverage, error schema, examples)
- Security (scheme declaration, scope docs, HTTPS-only servers, apiKey placement)
- Documentation quality (info, contact, license, descriptions)
- Versioning, pagination consistency
- Webhooks and SSE/streaming modeling
- OAS 3.2-specific rules (XML nodeType, Example Object fields, etc.)

Outputs an overall quality tier: 🟢 Production-ready / 🟡 Needs work / 🔴 Not ready

**Trigger phrases:** "review the OpenAPI spec", "audit the API spec", "check this openapi for problems", "is this spec valid", "OAS compliance review"

---

## What's inside each skill folder

```
openapi-spec-{create,edit,review}/
├── SKILL.md                        # Main skill instructions loaded by the AI
├── references/
│   ├── best-practices.md           # Design and security best practices
│   ├── v3.1-quickref.md            # Field-by-field OAS 3.1.2 reference
│   ├── v3.2-quickref.md            # OAS 3.2.0 delta reference
│   └── sse-and-streaming.md        # SSE / NDJSON streaming guide (3.2)
├── scripts/
│   ├── lint.sh                     # Spectral lint runner (auto-installs via npx)
│   └── spectral.yaml               # Custom ruleset for OAS 3.2-specific checks
└── templates/                      # (create only)
    ├── skeleton-3.1.yaml
    ├── skeleton-3.2.yaml
    ├── skeleton-3.2-sse.yaml
    └── skeleton-3.2-oauth-device.yaml
```

---

## Installation

### Quick install (Claude Code + Cursor)

```bash
bash install.sh
```

This copies all three skills into the standard locations for Claude Code (`~/.claude/skills/`) and Cursor (`~/.cursor/skills/`). See the script for per-tool flags.

### Manual / other tools

See the [**Installation Guide**](#installation-guide) below for step-by-step instructions for:
- [Claude Code](#claude-code)
- [Cursor](#cursor)
- [Windsurf (Codeium)](#windsurf-codeium)
- [Aider](#aider)
- [Continue.dev](#continuedev)
- [GitHub Copilot](#github-copilot-vs-code--jetbrains)
- [Any tool with a system prompt](#any-tool-with-a-system-prompt)

---

## Installation Guide

### Prerequisites

- `npx` must be available for the Spectral linter (`npm` / Node.js ≥ 18 installed)
- The skills auto-download `@stoplight/spectral-cli` on first use via `npx --yes` — no manual install needed

---

### Claude Code

Skills live in `~/.claude/skills/<skill-name>/`.

```bash
# Copy all three skills
cp -r openapi-spec-create  ~/.claude/skills/
cp -r openapi-spec-edit    ~/.claude/skills/
cp -r openapi-spec-review  ~/.claude/skills/
```

Claude Code discovers skills automatically from `~/.claude/skills/`. The AI will invoke the correct skill based on trigger phrases in the `description` field of each `SKILL.md`.

To verify:

```bash
ls ~/.claude/skills/ | grep openapi
```

**Project-scoped install** (skills available only inside one repo):

```bash
mkdir -p .claude/skills
cp -r openapi-spec-create  .claude/skills/
cp -r openapi-spec-edit    .claude/skills/
cp -r openapi-spec-review  .claude/skills/
```

---

### Cursor

Skills live in `~/.cursor/skills/<skill-name>/`.

```bash
# Copy all three skills
cp -r openapi-spec-create  ~/.cursor/skills/
cp -r openapi-spec-edit    ~/.cursor/skills/
cp -r openapi-spec-review  ~/.cursor/skills/
```

Then register them in your global `AGENTS.md` (create if it doesn't exist):

```bash
cat >> ~/.cursor/AGENTS.md << 'EOF'

<available_skills>
<agent_skill fullPath="~/.cursor/skills/openapi-spec-create/SKILL.md">Create new OpenAPI 3.1/3.2 specs from scratch with version selection, API interview, templates, and Spectral validation.</agent_skill>
<agent_skill fullPath="~/.cursor/skills/openapi-spec-edit/SKILL.md">Edit existing OpenAPI specs, add endpoints, migrate 3.1→3.2, with minimal diffs and lint validation.</agent_skill>
<agent_skill fullPath="~/.cursor/skills/openapi-spec-review/SKILL.md">Audit OpenAPI specs for correctness, security, and completeness with a severity-tagged findings report.</agent_skill>
</available_skills>
EOF
```

**Project-scoped install** (skills available only inside one repo):

```bash
mkdir -p .cursor/skills
cp -r openapi-spec-create  .cursor/skills/
cp -r openapi-spec-edit    .cursor/skills/
cp -r openapi-spec-review  .cursor/skills/

# Register in project AGENTS.md
cat >> AGENTS.md << 'EOF'

<available_skills>
<agent_skill fullPath=".cursor/skills/openapi-spec-create/SKILL.md">Create new OpenAPI 3.1/3.2 specs from scratch.</agent_skill>
<agent_skill fullPath=".cursor/skills/openapi-spec-edit/SKILL.md">Edit existing OpenAPI specs.</agent_skill>
<agent_skill fullPath=".cursor/skills/openapi-spec-review/SKILL.md">Audit OpenAPI specs for correctness and security.</agent_skill>
</available_skills>
EOF
```

---

### Windsurf (Codeium)

Windsurf uses `.windsurf/rules/` for persistent AI guidance. Convert each skill into a rule file:

```bash
mkdir -p ~/.codeium/windsurf/rules

# Create a combined OpenAPI rules file
cat openapi-spec-create/SKILL.md \
    openapi-spec-edit/SKILL.md \
    openapi-spec-review/SKILL.md \
    > ~/.codeium/windsurf/rules/openapi-skills.md
```

Or install as separate rule files for more granular control:

```bash
cp openapi-spec-create/SKILL.md  ~/.codeium/windsurf/rules/openapi-spec-create.md
cp openapi-spec-edit/SKILL.md    ~/.codeium/windsurf/rules/openapi-spec-edit.md
cp openapi-spec-review/SKILL.md  ~/.codeium/windsurf/rules/openapi-spec-review.md
```

Windsurf loads `.md` files from the rules directory into the AI context for relevant tasks.

**Project-scoped install:**

```bash
mkdir -p .windsurf/rules
cp openapi-spec-create/SKILL.md  .windsurf/rules/openapi-spec-create.md
cp openapi-spec-edit/SKILL.md    .windsurf/rules/openapi-spec-edit.md
cp openapi-spec-review/SKILL.md  .windsurf/rules/openapi-spec-review.md
```

---

### Aider

Aider supports custom system prompts via `--system-prompt` or a config file.

**Option A — per-session flag:**

```bash
# When creating a spec
aider --system-prompt openapi-spec-create/SKILL.md openapi.yaml

# When editing an existing spec
aider --system-prompt openapi-spec-edit/SKILL.md openapi.yaml

# When reviewing a spec
aider --read openapi.yaml --system-prompt openapi-spec-review/SKILL.md --message "Review this spec"
```

**Option B — persistent via `.aider.conf.yml`:**

Add to your project's `.aider.conf.yml`:

```yaml
# .aider.conf.yml
read:
  - openapi-spec-create/SKILL.md   # or whichever skill is most relevant
```

**Option C — combined prompt file:**

```bash
# Generate a combined prompt you can pass manually
cat openapi-spec-create/SKILL.md \
    openapi-spec-edit/SKILL.md \
    openapi-spec-review/SKILL.md \
    > /tmp/openapi-skills.md

aider --system-prompt /tmp/openapi-skills.md openapi.yaml
```

---

### Continue.dev

Continue supports custom slash commands and system prompt context.

**Step 1** — copy reference files to your project or a shared location:

```bash
mkdir -p ~/.continue/openapi-skills
cp -r openapi-spec-create  ~/.continue/openapi-skills/
cp -r openapi-spec-edit    ~/.continue/openapi-skills/
cp -r openapi-spec-review  ~/.continue/openapi-skills/
```

**Step 2** — add custom commands in `~/.continue/config.json`:

```json
{
  "customCommands": [
    {
      "name": "openapi-create",
      "description": "Create a new OpenAPI 3.1/3.2 spec",
      "prompt": "{{{ input }}}\n\n---\n\nFollow these instructions exactly:\n\n{{{ read '~/.continue/openapi-skills/openapi-spec-create/SKILL.md' }}}"
    },
    {
      "name": "openapi-edit",
      "description": "Edit an existing OpenAPI spec",
      "prompt": "{{{ input }}}\n\n---\n\nFollow these instructions exactly:\n\n{{{ read '~/.continue/openapi-skills/openapi-spec-edit/SKILL.md' }}}"
    },
    {
      "name": "openapi-review",
      "description": "Review an OpenAPI spec for correctness and security",
      "prompt": "{{{ input }}}\n\n---\n\nFollow these instructions exactly:\n\n{{{ read '~/.continue/openapi-skills/openapi-spec-review/SKILL.md' }}}"
    }
  ]
}
```

Use with `/openapi-create`, `/openapi-edit`, `/openapi-review` in the Continue chat.

---

### GitHub Copilot (VS Code / JetBrains)

GitHub Copilot reads custom instructions from `.github/copilot-instructions.md` (repo-level) or via VS Code settings.

**Repo-level (applies to all Copilot interactions in this repo):**

```bash
mkdir -p .github

cat > .github/copilot-instructions.md << 'EOF'
## OpenAPI Specification Guidelines

When creating, editing, or reviewing OpenAPI specifications in this repo, follow these workflows:

EOF

# Append the skill content
echo "### Creating new specs" >> .github/copilot-instructions.md
cat openapi-spec-create/SKILL.md >> .github/copilot-instructions.md

echo -e "\n\n### Editing existing specs" >> .github/copilot-instructions.md
cat openapi-spec-edit/SKILL.md >> .github/copilot-instructions.md

echo -e "\n\n### Reviewing specs" >> .github/copilot-instructions.md
cat openapi-spec-review/SKILL.md >> .github/copilot-instructions.md
```

**VS Code settings (global):**

Add to your VS Code `settings.json`:

```json
{
  "github.copilot.chat.codeGeneration.instructions": [
    {
      "file": "/absolute/path/to/openapi-spec-create/SKILL.md"
    }
  ]
}
```

> Note: Copilot's instructions file has a size limit. If the combined content is too large, use a trimmed summary or install per-skill.

---

### Any tool with a system prompt

If your tool supports a custom system prompt or instructions file, concatenate the relevant skill(s):

```bash
# All three skills combined
cat openapi-spec-create/SKILL.md \
    openapi-spec-edit/SKILL.md \
    openapi-spec-review/SKILL.md \
    > openapi-skills-combined.md
```

Paste `openapi-skills-combined.md` into your tool's system prompt or custom instructions field.

---

## Linter dependency

All three skills use [Spectral](https://github.com/stoplightio/spectral) for OpenAPI validation. The lint script (`scripts/lint.sh`) fetches it automatically via `npx` on first use. You need:

- **Node.js ≥ 18** and **npm** installed
- Internet access on first run (to download `@stoplight/spectral-cli`)

To pre-install Spectral globally and avoid the download on first use:

```bash
npm install -g @stoplight/spectral-cli
```

---

## Requirements

- **OAS versions supported:** 3.1.2 and 3.2.0 (not 3.0.x or 2.x/Swagger)
- **Node.js ≥ 18** (for Spectral)
- **npx** available in `PATH`
