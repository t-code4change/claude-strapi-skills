# Strapi v5 Backend — GitHub Copilot Instructions

## Stack
Strapi v5.x · TypeScript · PostgreSQL 16 · Cloudflare R2 · Docker + Traefik

## Content Type Schemas

When creating a collection type schema (src/api/{name}/content-types/{name}/schema.json):
- Set `kind: "collectionType"`, singularName/pluralName as lowercase kebab-case
- Add `slug` (uid, targetField: "name") for URL-accessible types — NEVER localize slug
- Add SEO fields: `seo_title` (string, max 70), `seo_description` (text, max 160), `seo_image` (media)
- For i18n: mark user-facing text fields individually with `"pluginOptions": { "i18n": { "localized": true } }`

When creating a single type: `kind: "singleType"` — use for homepage, global settings, about, contact.

## Relations
ALWAYS define both sides of every relation:
- Owning side gets `"inversedBy": "<field on other type>"`
- Inverse side gets `"mappedBy": "<field on other type>"`

## config/api.ts
Always include: `rest: { defaultLimit: 25, maxLimit: 100, withCount: true }`

## config/database.ts
Use environment variables for all DB config. Add connection pool: `pool: { min: 2, max: 10 }`.

## config/middlewares.ts
When using Cloudflare R2 or AWS S3 for uploads, add the storage bucket domain to CSP `img-src` and `media-src` directives. Never remove existing CSP entries.

## src/index.ts (bootstrap)
Set public role permissions via `strapi.query('plugin::users-permissions.permission').create(...)`.
Guard seed data with `count > 0` check. Use `strapi.log.info()` for logging.

## Docker
node:22-alpine base, NODE_OPTIONS=--max-old-space-size=1536, PostgreSQL 16 with healthcheck, Traefik v2.11.

## Never do
- Use `populate=*` in API queries (performance killer)
- Localize uid/slug fields
- Define only one side of a relation
- Hardcode secrets (always use env vars)
- Omit maxLimit in api.ts config
