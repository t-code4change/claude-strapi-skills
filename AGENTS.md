# Strapi v5 Backend Agent Rules

## Stack
Strapi v5.x · TypeScript · PostgreSQL 16 · Node 22 · Docker + Traefik · Cloudflare R2

## Content Types

### Collection type schema (src/api/{name}/content-types/{name}/schema.json)
- `kind: "collectionType"` — always
- `singularName` / `pluralName` — lowercase kebab-case
- `options.draftAndPublish: true` for content with review workflow; `false` for data entries
- Always add `slug` (uid, targetField: "name") for URL-accessible types
- Never localize `slug` fields
- Add `seo_title` (string, maxLength: 70) + `seo_description` (text, maxLength: 160) + `seo_image` (media) on public-facing types

### Single type (src/api/{name}/content-types/{name}/schema.json)
- `kind: "singleType"` — always
- Used for: homepage, global settings, about page, contact page

### Components (src/components/{category}/{name}.json)
- Naming: `category-name.component-name`
- Dynamic zones: list all allowed components in `"components": [...]`

## Relations — ALWAYS define both sides
```json
// Owning side → inversedBy: "<fieldName on other type>"
// Inverse side → mappedBy: "<fieldName on other type>"
```

## i18n
- Add `"pluginOptions": { "i18n": { "localized": true } }` at schema level
- Mark user-facing text fields as localized individually
- NEVER localize `uid` fields

## Storage
- R2: `strapi-provider-cloudflare-r2` — add domain to CSP img-src and media-src in `config/middlewares.ts`
- S3: `@strapi/provider-upload-aws-s3` — add `${BUCKET}.s3.${REGION}.amazonaws.com` to CSP

## Database (config/database.ts)
- Production: `DATABASE_CLIENT=postgres`, pool `min:2 max:10` (increase for high traffic)
- Dev: `DATABASE_CLIENT=sqlite`

## API limits (config/api.ts)
- `defaultLimit: 25, maxLimit: 100, withCount: true` — ALWAYS set maxLimit, never return unbounded results

## Bootstrap (src/index.ts)
- Set public permissions in bootstrap hook (not manually in admin panel)
- Check count > 0 before seeding data

## Environment variables
- All secrets in .env — never hardcoded
- Generate secrets: `node -e "console.log(require('crypto').randomBytes(32).toString('base64'))"`

## Anti-patterns to avoid
- `populate=*` — use explicit field selection
- Localizing `uid` fields — breaks slug routing
- Defining only one side of a relation — Strapi v5 requires both sides
- Hardcoding credentials or API keys in config files
- Missing `maxLimit` — allows clients to fetch unlimited records

## Docker
- Node 22-alpine, `NODE_OPTIONS=--max-old-space-size=1536`
- PostgreSQL 16-alpine with healthcheck
- Traefik v2.11 for HTTPS + Let's Encrypt
- Mount: `config/`, `src/`, `public/uploads/`
