# ⚡ Claude Strapi Skills

> **The production-grade Claude Code skill pack for Strapi v5** — stop copy-pasting boilerplate and let Claude build your entire Strapi backend correctly from day one.

[![Skill](https://img.shields.io/badge/skill-strapi--core-purple)](#whats-inside)
[![Strapi](https://img.shields.io/badge/Strapi-v5-blue)](https://strapi.io)
[![Claude](https://img.shields.io/badge/Claude_Code-primary-orange)](#installation)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

---

## Why this skill pack?

When you ask an AI assistant to "add a content type to Strapi", you typically get:
- Schema with wrong field types or missing required options
- No i18n support even when needed
- SEO fields forgotten
- Relations defined backwards
- Storage left as local (broken in production)
- Docker config that doesn't survive a container restart
- Security headers missing (R2/S3 images blocked by CSP)

This skill was built from a **real production Strapi v5 codebase** — 58 collection types, Cloudflare R2 storage, PostgreSQL 16, Traefik + Docker, full i18n, and a complete SEO component system. Claude has seen it all, and now it knows how to do it right.

---

## What's inside

### `strapi-core` — The complete skill

One comprehensive skill covering everything you need to build a production Strapi v5 backend:

| Topic | What Claude knows |
|---|---|
| **Content Types** | Collection types, single types, correct schema structure |
| **Components** | Reusable components, dynamic zones, nested hierarchies |
| **Relations** | oneToMany, manyToMany, manyToOne, oneToOne — correct syntax |
| **i18n** | Localized fields, pluginOptions pattern, locale-aware queries |
| **SEO** | Shared SEO component, per-type SEO fields, Global single type |
| **Storage** | Cloudflare R2 (primary) + AWS S3 (alternative) + CSP headers |
| **Database** | PostgreSQL config, connection pooling, SQLite fallback |
| **Bootstrap** | Lifecycle hooks, permission seeding, data initialization |
| **Docker** | Dockerfile + docker-compose with Traefik + PostgreSQL + health checks |
| **Performance** | Connection pool tuning, API rate limits, Node.js memory |
| **TypeScript** | Proper config, type patterns for controllers/services |
| **API config** | REST defaults, pagination limits, auth tokens |
| **Plugins** | Documentation (Swagger), Users & Permissions, Email (Nodemailer) |

---

## Installation

### Claude Code (Primary)

```bash
# One-command install
curl -fsSL https://raw.githubusercontent.com/t-code4change/claude-strapi-skills/main/install.sh | bash
```

Or manually:

```bash
git clone --depth 1 https://github.com/t-code4change/claude-strapi-skills.git /tmp/css
mkdir -p .claude/skills
cp -r /tmp/css/strapi-core .claude/skills/
rm -rf /tmp/css
```

Verify:
```bash
ls .claude/skills/
# strapi-core
```

Invoke manually in Claude Code:
```
/strapi-core   → Full Strapi v5 backend guidance
```

---

### Cursor

```bash
mkdir -p .cursor/rules
curl -fsSL https://raw.githubusercontent.com/t-code4change/claude-strapi-skills/main/for-cursor/strapi.mdc \
  -o .cursor/rules/strapi.mdc
```

### Codex / OpenAI Agents

```bash
curl -fsSL https://raw.githubusercontent.com/t-code4change/claude-strapi-skills/main/AGENTS.md -o AGENTS.md
```

### GitHub Copilot / Windsurf

```bash
# Copilot
mkdir -p .github
curl -fsSL https://raw.githubusercontent.com/t-code4change/claude-strapi-skills/main/for-copilot/copilot-instructions.md \
  -o .github/copilot-instructions.md

# Windsurf
curl -fsSL https://raw.githubusercontent.com/t-code4change/claude-strapi-skills/main/for-windsurf/.windsurfrules \
  -o .windsurfrules
```

---

## What Claude can build with this skill

### "Create a Product collection type with SEO, i18n, and relations to Category"

Claude will generate the complete schema JSON:
```json
{
  "kind": "collectionType",
  "pluginOptions": { "i18n": { "localized": true } },
  "attributes": {
    "name": { "type": "string", "required": true, "pluginOptions": { "i18n": { "localized": true } } },
    "slug": { "type": "uid", "targetField": "name", "required": true },
    "category": { "type": "relation", "relation": "manyToOne", "target": "api::category.category", "inversedBy": "products" },
    "seo_title": { "type": "string", "maxLength": 70, "pluginOptions": { "i18n": { "localized": true } } },
    "seo_description": { "type": "text", "maxLength": 160, "pluginOptions": { "i18n": { "localized": true } } },
    "seo_image": { "type": "media", "multiple": false, "allowedTypes": ["images"] }
  }
}
```

### "Set up Cloudflare R2 storage"

Claude generates the complete `config/plugins.ts` with R2 provider + correct CSP headers in `config/middlewares.ts`.

### "Add a dynamic zone homepage with 10 section components"

Claude builds the full schema with `dynamiczone` type and all component references.

### "Set up Docker with PostgreSQL and Traefik HTTPS"

Claude generates `Dockerfile` + `docker-compose.yml` with health checks, Let's Encrypt, auto-restart, and env var mapping.

### "Add a bootstrap hook to seed permissions and initial data"

Claude writes the complete `src/index.ts` with lifecycle hooks, permission seeding, and data initialization.

---

## Compatibility

| Tool | Support | File |
|---|---|---|
| **Claude Code** | ✅ Native | `.claude/skills/strapi-core/` |
| **Cursor** | ✅ Full | `.cursor/rules/strapi.mdc` |
| **Codex / OpenAI** | ✅ Good | `AGENTS.md` |
| **GitHub Copilot** | ✅ Good | `.github/copilot-instructions.md` |
| **Windsurf** | ✅ Good | `.windsurfrules` |

| Version | Support |
|---|---|
| Strapi v5 | ✅ Primary |
| Strapi v4 | ⚠️ Partial (schema syntax differs) |
| Node.js 20–24 | ✅ |
| PostgreSQL 14–16 | ✅ |
| TypeScript | ✅ |

---

## Credits

Built from a production Strapi v5 codebase:
- 58+ collection types, full i18n, Cloudflare R2, PostgreSQL 16, Docker + Traefik

Also part of the [nextjs-claude-skills](https://github.com/t-code4change/nextjs-claude-skills) ecosystem — pair with it to get full-stack Next.js + Strapi coverage.

---

## License

MIT — free to use, modify, distribute.

**⭐ Star this repo if it helped you ship a better Strapi backend.**
