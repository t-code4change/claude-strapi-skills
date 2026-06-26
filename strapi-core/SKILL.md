---
name: strapi-core
description: >
  Production-grade Strapi v5 backend skill. Use when creating collection types,
  single types, components, dynamic zones, relations, i18n fields, SEO patterns,
  storage (Cloudflare R2 / AWS S3), database config (PostgreSQL + SQLite),
  bootstrap lifecycle hooks, permission seeding, Docker + Traefik deployment,
  plugin configuration (documentation, email, users-permissions), API config,
  TypeScript patterns, and performance tuning. Built from a real production
  codebase with 58+ content types.
argument-hint: "[content type name, feature, or question]"
allowed-tools: Read, Write, Edit, Glob, Grep, Bash
---

# Strapi v5 — Production Backend

> Built from a real production Strapi v5 codebase. All patterns are battle-tested.
> Stack: Strapi 5.x · TypeScript · PostgreSQL 16 · Cloudflare R2 · Docker + Traefik

---

## 1. Project Setup

### package.json — Core dependencies

```json
{
  "dependencies": {
    "@strapi/strapi": "5.x.x",
    "@strapi/plugin-users-permissions": "5.x.x",
    "@strapi/plugin-documentation": "^5.x.x",
    "@strapi/provider-email-nodemailer": "^5.x.x",
    "strapi-provider-cloudflare-r2": "^0.3.0",
    "pg": "8.8.0",
    "better-sqlite3": "^12.x.x"
  },
  "devDependencies": {
    "@types/node": "^20",
    "@types/react": "^18",
    "@types/react-dom": "^18",
    "typescript": "^5"
  },
  "engines": {
    "node": ">=20.0.0 <=24.x.x",
    "npm": ">=6.0.0"
  }
}
```

### tsconfig.json

```json
{
  "compilerOptions": {
    "module": "CommonJS",
    "moduleResolution": "Node",
    "lib": ["ES2020"],
    "target": "ES2019",
    "strict": false,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true,
    "incremental": true,
    "esModuleInterop": true,
    "resolveJsonModule": true,
    "noEmitOnError": true,
    "noImplicitThis": true,
    "outDir": "dist",
    "rootDir": "."
  },
  "include": ["./", "./**/*.ts", "./**/*.js", "src/**/*.json"],
  "exclude": ["node_modules/", "build/", "dist/", ".cache/", ".tmp/", "src/admin/", "**/*.test.*"]
}
```

---

## 2. Config Files

### config/server.ts

```typescript
export default ({ env }) => {
  const host = env('HOST', '0.0.0.0');
  const port = env.int('PORT', 1337);
  return {
    host,
    port,
    url: env('PUBLIC_URL', `http://localhost:${port}`),
    app: {
      keys: env.array('APP_KEYS'),
    },
  };
};
```

### config/database.ts — PostgreSQL + SQLite fallback

```typescript
import path from 'path';

export default ({ env }) => {
  const client = env('DATABASE_CLIENT', 'sqlite');

  const connections = {
    postgres: {
      connection: {
        connectionString: env('DATABASE_URL'),
        host: env('DATABASE_HOST', 'localhost'),
        port: env.int('DATABASE_PORT', 5432),
        database: env('DATABASE_NAME', 'strapi'),
        user: env('DATABASE_USERNAME', 'strapi'),
        password: env('DATABASE_PASSWORD', 'strapi'),
        ssl: env.bool('DATABASE_SSL', false) && {
          rejectUnauthorized: env.bool('DATABASE_SSL_REJECT_UNAUTHORIZED', true),
        },
        schema: env('DATABASE_SCHEMA', 'public'),
      },
      pool: {
        min: env.int('DATABASE_POOL_MIN', 2),
        max: env.int('DATABASE_POOL_MAX', 10),
      },
    },
    sqlite: {
      connection: {
        filename: path.join(__dirname, '..', '..', env('DATABASE_FILENAME', '.tmp/data.db')),
      },
      useNullAsDefault: true,
    },
  };

  return {
    connection: {
      client,
      ...connections[client],
      acquireConnectionTimeout: env.int('DATABASE_CONNECTION_TIMEOUT', 30000),
    },
  };
};
```

**Pool sizing:**
- Default (light traffic): `min: 2, max: 10`
- Medium traffic: `min: 2, max: 25`
- High traffic / crawlers: `min: 5, max: 50`

### config/api.ts

```typescript
export default {
  rest: {
    defaultLimit: 25,
    maxLimit: 100,
    withCount: true,
  },
};
```

### config/admin.ts

```typescript
export default ({ env }) => ({
  auth: {
    secret: env('ADMIN_JWT_SECRET'),
  },
  apiToken: {
    salt: env('API_TOKEN_SALT'),
  },
  transfer: {
    token: {
      salt: env('TRANSFER_TOKEN_SALT'),
    },
  },
  secrets: {
    encryptionKey: env('ENCRYPTION_KEY'),
  },
  flags: {
    nps: env.bool('FLAG_NPS', true),
    promoteEE: env.bool('FLAG_PROMOTE_EE', true),
  },
});
```

---

## 3. Content Type Schemas

### Collection Type — Full structure

```json
{
  "kind": "collectionType",
  "collectionName": "products",
  "info": {
    "singularName": "product",
    "pluralName": "products",
    "displayName": "Product",
    "description": "Products available for sale"
  },
  "options": {
    "draftAndPublish": true
  },
  "pluginOptions": {
    "i18n": { "localized": true }
  },
  "attributes": {
    "name": {
      "type": "string",
      "required": true,
      "maxLength": 200,
      "pluginOptions": { "i18n": { "localized": true } }
    },
    "slug": {
      "type": "uid",
      "targetField": "name",
      "required": true
    },
    "description": {
      "type": "richtext",
      "pluginOptions": { "i18n": { "localized": true } }
    },
    "price": {
      "type": "decimal"
    },
    "is_active": {
      "type": "boolean",
      "default": true
    },
    "status": {
      "type": "enumeration",
      "enum": ["draft", "published", "archived"],
      "default": "draft"
    },
    "media": {
      "type": "media",
      "multiple": true,
      "required": false,
      "allowedTypes": ["images", "videos"]
    },
    "category": {
      "type": "relation",
      "relation": "manyToOne",
      "target": "api::category.category",
      "inversedBy": "products"
    },
    "seo_title": {
      "type": "string",
      "maxLength": 70,
      "pluginOptions": { "i18n": { "localized": true } }
    },
    "seo_description": {
      "type": "text",
      "maxLength": 160,
      "pluginOptions": { "i18n": { "localized": true } }
    },
    "seo_image": {
      "type": "media",
      "multiple": false,
      "required": false,
      "allowedTypes": ["images"]
    }
  }
}
```

### Single Type — Global settings

```json
{
  "kind": "singleType",
  "collectionName": "globals",
  "info": {
    "singularName": "global",
    "pluralName": "globals",
    "displayName": "Global",
    "description": "Global site settings"
  },
  "options": { "draftAndPublish": false },
  "attributes": {
    "siteName": { "type": "string", "required": true },
    "siteDescription": { "type": "text", "required": true },
    "favicon": {
      "type": "media",
      "multiple": false,
      "allowedTypes": ["images", "files"]
    },
    "defaultSeo": {
      "type": "component",
      "repeatable": false,
      "component": "shared.seo"
    }
  }
}
```

### Field Types Quick Reference

| Type | Use case | Example |
|---|---|---|
| `string` | Short text, titles | `{ "type": "string", "maxLength": 200 }` |
| `text` | Long text, summaries | `{ "type": "text" }` |
| `richtext` | HTML content | `{ "type": "richtext" }` |
| `uid` | SEO-friendly slug | `{ "type": "uid", "targetField": "name" }` |
| `email` | Email address | `{ "type": "email" }` |
| `integer` | Whole numbers | `{ "type": "integer" }` |
| `decimal` | Prices, decimals | `{ "type": "decimal" }` |
| `boolean` | Flags | `{ "type": "boolean", "default": false }` |
| `date` | Date only | `{ "type": "date" }` |
| `datetime` | Date + time | `{ "type": "datetime" }` |
| `enumeration` | Fixed options | `{ "type": "enumeration", "enum": ["a","b"] }` |
| `json` | Flexible data | `{ "type": "json" }` |
| `media` | Files/images | `{ "type": "media", "allowedTypes": ["images"] }` |
| `component` | Reusable block | `{ "type": "component", "component": "shared.seo" }` |
| `dynamiczone` | Flexible sections | `{ "type": "dynamiczone", "components": [] }` |
| `relation` | Links to other types | See Relations section |

---

## 4. Relations

**Always define BOTH sides.** In Strapi v5, the `inversedBy`/`mappedBy` side is required.

### manyToOne (e.g. Product belongs to Category)

```json
// In product schema — "many products belong to one category"
"category": {
  "type": "relation",
  "relation": "manyToOne",
  "target": "api::category.category",
  "inversedBy": "products"
}

// In category schema — "one category has many products"
"products": {
  "type": "relation",
  "relation": "oneToMany",
  "target": "api::product.product",
  "mappedBy": "category"
}
```

### manyToMany (e.g. Product ↔ Tag)

```json
// In product schema (owning side — has inversedBy)
"tags": {
  "type": "relation",
  "relation": "manyToMany",
  "target": "api::tag.tag",
  "inversedBy": "products"
}

// In tag schema (inverse side — has mappedBy)
"products": {
  "type": "relation",
  "relation": "manyToMany",
  "target": "api::product.product",
  "mappedBy": "tags"
}
```

### oneToOne

```json
// In user schema
"profile": {
  "type": "relation",
  "relation": "oneToOne",
  "target": "api::profile.profile",
  "inversedBy": "user"
}

// In profile schema
"user": {
  "type": "relation",
  "relation": "oneToOne",
  "target": "plugin::users-permissions.user",
  "mappedBy": "profile"
}
```

### oneToMany (parent side)

```json
// In order schema
"items": {
  "type": "relation",
  "relation": "oneToMany",
  "target": "api::order-item.order-item",
  "mappedBy": "order"
}

// In order-item schema
"order": {
  "type": "relation",
  "relation": "manyToOne",
  "target": "api::order.order",
  "inversedBy": "items"
}
```

**Rules:**
- Owning side has `inversedBy` pointing to the field name on the OTHER type
- Inverse side has `mappedBy` pointing to the field name on the OTHER type
- For manyToMany: pick one side as owning (usually the "main" entity)
- For oneToMany: the "one" side uses `mappedBy`, the "many" side uses `inversedBy`

---

## 5. Components

### Shared SEO component — `src/components/shared/seo.json`

```json
{
  "collectionName": "components_shared_seos",
  "info": {
    "displayName": "Seo",
    "icon": "search",
    "description": ""
  },
  "options": {},
  "attributes": {
    "metaTitle": {
      "type": "string",
      "required": true,
      "maxLength": 60
    },
    "metaDescription": {
      "type": "string",
      "required": true,
      "maxLength": 160
    },
    "shareImage": {
      "type": "media",
      "multiple": false,
      "required": false,
      "allowedTypes": ["images"]
    },
    "keywords": {
      "type": "text"
    },
    "canonicalURL": {
      "type": "string"
    }
  }
}
```

### Hero component — `src/components/page-blocks/hero.json`

```json
{
  "collectionName": "components_page_blocks_heroes",
  "info": {
    "displayName": "Hero",
    "icon": "layout"
  },
  "attributes": {
    "heading": {
      "type": "string",
      "required": true
    },
    "subheading": {
      "type": "string"
    },
    "description": {
      "type": "text"
    },
    "backgroundImage": {
      "type": "media",
      "multiple": false,
      "allowedTypes": ["images"]
    },
    "ctaText": {
      "type": "string"
    },
    "ctaHref": {
      "type": "string"
    }
  }
}
```

### FAQ component — with repeatable items

```json
{
  "collectionName": "components_page_blocks_faq_sections",
  "info": {
    "displayName": "FAQ Section"
  },
  "attributes": {
    "heading": { "type": "string" },
    "description": { "type": "text" },
    "items": {
      "type": "component",
      "repeatable": true,
      "component": "page-blocks.faq-item"
    }
  }
}
```

```json
{
  "collectionName": "components_page_blocks_faq_items",
  "info": { "displayName": "FAQ Item" },
  "attributes": {
    "question": { "type": "string", "required": true },
    "answer": { "type": "richtext", "required": true }
  }
}
```

### Dynamic Zone — flexible page builder

```json
// In homepage schema
"sections": {
  "type": "dynamiczone",
  "components": [
    "homepage.hero-banner",
    "homepage.features",
    "homepage.testimonials",
    "homepage.faq",
    "homepage.cta",
    "homepage.contact-form"
  ],
  "pluginOptions": { "i18n": { "localized": true } }
}
```

**Component naming convention:** `category-name.component-name`
- Files: `src/components/category-name/component-name.json`
- Example: `page-blocks.hero` → `src/components/page-blocks/hero.json`

---

## 6. i18n — Internationalization

### Enable i18n on a collection type

```json
// In schema.json
"pluginOptions": {
  "i18n": { "localized": true }
}
```

### Mark individual fields as localized

```json
"name": {
  "type": "string",
  "required": true,
  "pluginOptions": { "i18n": { "localized": true } }
},
"slug": {
  "type": "uid",
  "targetField": "name"
  // slug is NOT localized — one canonical slug per entry
},
"price": {
  "type": "decimal"
  // price is NOT localized — same across locales
},
"description": {
  "type": "richtext",
  "pluginOptions": { "i18n": { "localized": true } }
}
```

**Rules:**
- `uid` fields should NOT be localized (one slug per entry across all locales)
- Numeric/boolean fields usually NOT localized
- All user-facing text fields SHOULD be localized
- Media fields can be localized if images differ by locale

### Component with localized fields

```json
// In a component used with i18n content type
"attributes": {
  "title": {
    "type": "string",
    "pluginOptions": { "i18n": { "localized": true } }
  },
  "image": {
    "type": "media",
    "multiple": false,
    "allowedTypes": ["images"]
    // image NOT localized — same image for all locales
  }
}
```

---

## 7. SEO Patterns

### Option A: Inline SEO fields (per content type)

Best for: content types where SEO metadata varies significantly.

```json
"seo_title": {
  "type": "string",
  "maxLength": 70,
  "pluginOptions": { "i18n": { "localized": true } }
},
"seo_description": {
  "type": "text",
  "maxLength": 160,
  "pluginOptions": { "i18n": { "localized": true } }
},
"seo_image": {
  "type": "media",
  "multiple": false,
  "required": false,
  "allowedTypes": ["images"]
}
```

### Option B: Shared SEO component (recommended)

Best for: consistent SEO structure across types.

```json
"seo": {
  "type": "component",
  "repeatable": false,
  "component": "shared.seo",
  "pluginOptions": { "i18n": { "localized": true } }
}
```

### Option C: Global + per-page override

1. Create `api::global.global` (single type) with `defaultSeo` component
2. Frontend falls back to global SEO when page SEO is empty
3. Per-page SEO overrides global when provided

```typescript
// Frontend Next.js pattern
const seo = page.seo?.metaTitle ? page.seo : global.defaultSeo;
```

---

## 8. Storage — Cloudflare R2

### Install provider

```bash
npm install strapi-provider-cloudflare-r2
```

### config/plugins.ts — R2 configuration

```typescript
export default ({ env }) => ({
  upload: {
    config: {
      provider: 'strapi-provider-cloudflare-r2',
      providerOptions: {
        accessKeyId: env('CF_ACCESS_KEY_ID'),
        secretAccessKey: env('CF_ACCESS_SECRET'),
        endpoint: env('CF_ENDPOINT'),
        params: {
          Bucket: env('CF_BUCKET'),
        },
        cloudflarePublicAccessUrl: env('CF_PUBLIC_ACCESS_URL'),
      },
      actionOptions: {
        upload: {},
        uploadStream: {},
        delete: {},
      },
    },
  },
});
```

### config/middlewares.ts — CSP for R2

```typescript
export default ({ env }) => [
  'strapi::logger',
  'strapi::errors',
  {
    name: 'strapi::security',
    config: {
      contentSecurityPolicy: {
        useDefaults: true,
        directives: {
          'connect-src': ["'self'", 'https:'],
          'img-src': [
            "'self'",
            'data:',
            'blob:',
            'market-assets.strapi.io',
            'cdn.jsdelivr.net',
            // Add your R2 public domain here:
            env('CF_PUBLIC_ACCESS_URL')
              ? env('CF_PUBLIC_ACCESS_URL').replace(/^https?:\/\//, '')
              : '',
          ],
          'media-src': [
            "'self'",
            'data:',
            'blob:',
            'market-assets.strapi.io',
            env('CF_PUBLIC_ACCESS_URL')
              ? env('CF_PUBLIC_ACCESS_URL').replace(/^https?:\/\//, '')
              : '',
          ],
          'script-src': ["'self'", "'unsafe-inline'", 'cdn.jsdelivr.net'],
          upgradeInsecureRequests: null,
        },
      },
    },
  },
  'strapi::cors',
  'strapi::poweredBy',
  'strapi::query',
  'strapi::body',
  'strapi::session',
  'strapi::favicon',
  'strapi::public',
];
```

### Environment variables — R2

```env
CF_ACCESS_KEY_ID=your_r2_access_key_id
CF_ACCESS_SECRET=your_r2_secret_access_key
CF_ENDPOINT=https://ACCOUNT_ID.r2.cloudflarestorage.com
CF_BUCKET=your-bucket-name
CF_PUBLIC_ACCESS_URL=https://pub-XXXX.r2.dev
```

---

## 9. Storage — AWS S3 (alternative)

### Install provider

```bash
npm install @strapi/provider-upload-aws-s3
```

### config/plugins.ts — S3 configuration

```typescript
export default ({ env }) => ({
  upload: {
    config: {
      provider: '@strapi/provider-upload-aws-s3',
      providerOptions: {
        s3Options: {
          credentials: {
            accessKeyId: env('AWS_ACCESS_KEY_ID'),
            secretAccessKey: env('AWS_ACCESS_SECRET'),
          },
          region: env('AWS_REGION'),
          params: {
            ACL: env('AWS_ACL', 'public-read'),
            Bucket: env('AWS_BUCKET'),
          },
        },
      },
      actionOptions: {
        upload: {},
        uploadStream: {},
        delete: {},
      },
    },
  },
});
```

### config/middlewares.ts — CSP for S3

Add to `img-src` and `media-src`:
```
`${env('AWS_BUCKET')}.s3.${env('AWS_REGION')}.amazonaws.com`
```

### Environment variables — S3

```env
AWS_ACCESS_KEY_ID=your_key
AWS_ACCESS_SECRET=your_secret
AWS_REGION=ap-southeast-1
AWS_BUCKET=your-bucket
AWS_ACL=public-read
```

---

## 10. Plugins Configuration

### config/plugins.ts — Full production config

```typescript
export default ({ env }) => {
  const port = env.int('PORT', 1337);
  const serverUrl = env('PUBLIC_URL', `http://localhost:${port}`);

  return {
    // Swagger API documentation
    documentation: {
      enabled: true,
      config: {
        openapi: '3.0.0',
        info: {
          version: '1.0.0',
          title: 'My Strapi CMS API',
          description: 'API documentation',
        },
        'x-strapi-config': {
          plugins: ['upload', 'users-permissions'],
        },
        servers: [{ url: serverUrl, description: 'API Server' }],
        security: {
          name: 'Bearer',
          scheme: 'bearer',
          type: 'http',
        },
      },
    },

    // Email via SMTP (Nodemailer)
    email: {
      config: {
        provider: 'nodemailer',
        providerOptions: {
          host: env('SMTP_HOST', 'smtp.gmail.com'),
          port: env.int('SMTP_PORT', 587),
          secure: env.bool('SMTP_SECURE', false),
          auth: {
            user: env('SMTP_USER'),
            pass: env('SMTP_PASS'),
          },
        },
        settings: {
          defaultFrom: env('SMTP_FROM', 'noreply@yourdomain.com'),
          defaultReplyTo: env('SMTP_REPLY_TO', 'hello@yourdomain.com'),
        },
      },
    },

    // Upload: add R2 or S3 config here (see sections 8 & 9)
  };
};
```

---

## 11. Bootstrap Lifecycle Hook

`src/index.ts` — runs on every Strapi start.

```typescript
import type { Core } from '@strapi/strapi';

export default {
  register({ strapi }: { strapi: Core.Strapi }) {
    // Register custom middleware, policies, etc.
  },

  async bootstrap({ strapi }: { strapi: Core.Strapi }) {
    // 1. Set public role permissions
    await setPublicPermissions(strapi);

    // 2. Seed initial data (only if empty)
    await seedInitialData(strapi);
  },
};

async function setPublicPermissions(strapi: Core.Strapi) {
  const publicRole = await strapi
    .query('plugin::users-permissions.role')
    .findOne({ where: { type: 'public' } });

  if (!publicRole) return;

  // Actions that public (unauthenticated) users can perform
  const actions = [
    'api::product.product.find',
    'api::product.product.findOne',
    'api::category.category.find',
    'api::global.global.find',
    // Add more as needed
  ];

  for (const action of actions) {
    const exists = await strapi
      .query('plugin::users-permissions.permission')
      .findOne({ where: { action, role: publicRole.id } });

    if (!exists) {
      await strapi
        .query('plugin::users-permissions.permission')
        .create({ data: { action, role: publicRole.id } });
    }
  }
}

async function seedInitialData(strapi: Core.Strapi) {
  // Only seed if empty
  const count = await strapi.db
    .query('api::category.category')
    .count({});

  if (count > 0) return;

  const defaults = [
    { name: 'General', slug: 'general', is_active: true },
    { name: 'Featured', slug: 'featured', is_active: true },
  ];

  for (const data of defaults) {
    await strapi.db.query('api::category.category').create({ data });
  }

  strapi.log.info('Seeded initial categories');
}
```

**Bootstrap patterns:**
- Always check `count > 0` before seeding — prevents re-seeding on restart
- Use `strapi.db.query()` for direct DB access (bypasses lifecycle hooks)
- Use `strapi.log.info/warn/error()` for logging
- Set public permissions here instead of manually in admin panel — survives DB resets

---

## 12. Custom Controller / Service

### src/api/product/controllers/product.ts

```typescript
import { factories } from '@strapi/strapi';

export default factories.createCoreController('api::product.product', ({ strapi }) => ({
  // Override default find
  async find(ctx) {
    // Add custom filters
    ctx.query = {
      ...ctx.query,
      filters: {
        ...ctx.query.filters,
        is_active: true, // Only return active products
      },
    };
    return super.find(ctx);
  },

  // Custom endpoint: GET /api/products/featured
  async featured(ctx) {
    const { locale } = ctx.query;
    const products = await strapi.service('api::product.product').findFeatured(locale as string);
    return this.transformResponse(products);
  },
}));
```

### src/api/product/services/product.ts

```typescript
import { factories } from '@strapi/strapi';

export default factories.createCoreService('api::product.product', ({ strapi }) => ({
  async findFeatured(locale?: string) {
    return strapi.db.query('api::product.product').findMany({
      where: { is_active: true, featured: true },
      orderBy: { createdAt: 'desc' },
      limit: 10,
      locale,
    });
  },
}));
```

### src/api/product/routes/product.ts

```typescript
import { factories } from '@strapi/strapi';

const defaultRouter = factories.createCoreRouter('api::product.product');

export default {
  ...defaultRouter,
  routes: [
    ...defaultRouter.routes,
    {
      method: 'GET',
      path: '/products/featured',
      handler: 'product.featured',
      config: {
        auth: false, // Public endpoint
        policies: [],
      },
    },
  ],
};
```

---

## 13. Environment Variables — Complete .env.example

```env
# Server
HOST=0.0.0.0
PORT=1337
PUBLIC_URL=https://cms.yourdomain.com

# Security keys — generate with: openssl rand -base64 32
APP_KEYS="key1,key2,key3,key4"
API_TOKEN_SALT=generate_32_char_random
ADMIN_JWT_SECRET=generate_32_char_random
TRANSFER_TOKEN_SALT=generate_32_char_random
JWT_SECRET=generate_32_char_random
ENCRYPTION_KEY=generate_32_char_random

# Database
DATABASE_CLIENT=postgres
DATABASE_HOST=localhost
DATABASE_PORT=5432
DATABASE_NAME=strapi
DATABASE_USERNAME=strapi
DATABASE_PASSWORD=your_password
DATABASE_SSL=false
DATABASE_POOL_MIN=2
DATABASE_POOL_MAX=10

# Storage — Cloudflare R2
CF_ACCESS_KEY_ID=your_r2_access_key
CF_ACCESS_SECRET=your_r2_secret
CF_ENDPOINT=https://ACCOUNT_ID.r2.cloudflarestorage.com
CF_BUCKET=your-bucket-name
CF_PUBLIC_ACCESS_URL=https://pub-XXXX.r2.dev

# Email (Nodemailer)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_SECURE=false
SMTP_USER=your@gmail.com
SMTP_PASS=your_app_password
SMTP_FROM=noreply@yourdomain.com
SMTP_REPLY_TO=hello@yourdomain.com

# Let's Encrypt (for Docker/Traefik)
ACME_EMAIL=admin@yourdomain.com
```

**Generate security keys:**
```bash
node -e "console.log(require('crypto').randomBytes(32).toString('base64'))"
# Run 6 times for APP_KEYS (4 values), ADMIN_JWT_SECRET, API_TOKEN_SALT, etc.
```

---

## 14. Docker Setup

### Dockerfile

```dockerfile
FROM node:22-alpine

# Build dependencies for sharp (image processing)
RUN apk update && apk add --no-cache \
  build-base gcc autoconf automake zlib-dev \
  libpng-dev nasm bash vips-dev git su-exec

ENV NODE_ENV=development
WORKDIR /opt/

COPY package.json package-lock.json ./
RUN npm install -g node-gyp
RUN npm install
ENV PATH=/opt/node_modules/.bin:$PATH

WORKDIR /opt/app
COPY . .
RUN chown -R node:node /opt/app

USER node
ENV NODE_OPTIONS=--max-old-space-size=1536
RUN npm run build

ENV NODE_ENV=production
USER root

COPY docker-entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

EXPOSE 1337
ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["npm", "run", "start"]
```

### docker-entrypoint.sh

```bash
#!/bin/sh
set -e
chown -R node:node /opt/app/public /opt/app/.tmp 2>/dev/null || true
exec su-exec node "$@"
```

### docker-compose.yml — Production with Traefik + PostgreSQL

```yaml
version: "3"

services:
  traefik:
    container_name: traefik
    image: traefik:v2.11
    restart: unless-stopped
    command:
      - "--api.dashboard=true"
      - "--providers.docker=true"
      - "--providers.docker.exposedbydefault=false"
      - "--entrypoints.web.address=:80"
      - "--entrypoints.websecure.address=:443"
      - "--certificatesresolvers.letsencrypt.acme.httpchallenge=true"
      - "--certificatesresolvers.letsencrypt.acme.httpchallenge.entrypoint=web"
      - "--certificatesresolvers.letsencrypt.acme.email=${ACME_EMAIL}"
      - "--certificatesresolvers.letsencrypt.acme.storage=/letsencrypt/acme.json"
      - "--entrypoints.web.http.redirections.entryPoint.to=websecure"
      - "--entrypoints.web.http.redirections.entryPoint.scheme=https"
      - "--serversTransport.forwardingTimeouts.dialTimeout=30s"
      - "--serversTransport.forwardingTimeouts.responseHeaderTimeout=90s"
      - "--serversTransport.forwardingTimeouts.idleConnTimeout=120s"
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock:ro
      - letsencrypt:/letsencrypt
    networks:
      - strapi

  strapi:
    container_name: strapi
    build: .
    restart: unless-stopped
    env_file: .env
    environment:
      DATABASE_HOST: strapiDB    # Override to use Docker service name
      DATABASE_POOL_MAX: "25"
    volumes:
      - ./config:/opt/app/config
      - ./src:/opt/app/src
      - ./public/uploads:/opt/app/public/uploads
      - ./.env:/opt/app/.env
    networks:
      - strapi
    depends_on:
      strapiDB:
        condition: service_healthy
    labels:
      - "traefik.enable=true"
      - "traefik.http.routers.strapi.rule=Host(`cms.yourdomain.com`)"
      - "traefik.http.routers.strapi.entrypoints=websecure"
      - "traefik.http.routers.strapi.tls.certresolver=letsencrypt"
      - "traefik.http.services.strapi.loadbalancer.server.port=1337"
      - "traefik.http.services.strapi.loadbalancer.healthcheck.path=/_health"
      - "traefik.http.services.strapi.loadbalancer.healthcheck.interval=30s"
      - "traefik.http.services.strapi.loadbalancer.healthcheck.timeout=5s"

  strapiDB:
    container_name: strapiDB
    platform: linux/amd64
    image: postgres:16.0-alpine
    restart: unless-stopped
    env_file: .env
    environment:
      POSTGRES_USER: ${DATABASE_USERNAME}
      POSTGRES_PASSWORD: ${DATABASE_PASSWORD}
      POSTGRES_DB: ${DATABASE_NAME}
    volumes:
      - strapi-data:/var/lib/postgresql/data/
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -h localhost -p 5432 -U $$POSTGRES_USER -d $$POSTGRES_DB"]
      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 30s
    networks:
      - strapi

volumes:
  strapi-data:
  letsencrypt:

networks:
  strapi:
    name: strapi
    driver: bridge
```

**Docker commands:**
```bash
# Build and start
docker compose up -d --build

# View logs
docker compose logs -f strapi

# Rebuild after code changes
docker compose up -d --build strapi

# Shell into container
docker compose exec strapi sh

# Database backup
docker compose exec strapiDB pg_dump -U strapi strapi > backup.sql
```

---

## 15. Admin Vite Config

```typescript
// src/admin/vite.config.ts
import { mergeConfig, type UserConfig } from 'vite';

export default (config: UserConfig) => {
  return mergeConfig(config, {
    server: {
      allowedHosts: ['cms.yourdomain.com', 'localhost'],
    },
  });
};
```

---

## 16. Performance & Production Checklist

### Database connection pooling

```typescript
// config/database.ts — scale by traffic
pool: {
  min: env.int('DATABASE_POOL_MIN', 2),
  max: env.int('DATABASE_POOL_MAX', 10),   // increase for high traffic
},
```

**Guidelines:**
- Development: `min: 2, max: 5`
- Production (< 1k req/min): `min: 2, max: 10`
- Production (> 1k req/min): `min: 5, max: 25`
- Heavy crawlers/bots: `min: 5, max: 50`

### API pagination — prevent overload

```typescript
// config/api.ts
export default {
  rest: {
    defaultLimit: 25,    // default items per page
    maxLimit: 100,       // max allowed per page (never return all)
    withCount: true,     // include total count in response
  },
};
```

### Node.js memory — Docker

```dockerfile
ENV NODE_OPTIONS=--max-old-space-size=1536
# Increase to 2048 or 4096 if container has > 2GB RAM
```

### Content type best practices

- Always use `is_active` boolean + filter in queries — soft delete pattern
- Use `draftAndPublish: true` for content that needs review workflow
- Use `draftAndPublish: false` for data entries (products, settings) — no workflow needed
- Add `sort_order` integer field when ordering matters
- Add `slug` (uid) field on any publicly URL-accessible content type

### API response optimization (frontend)

```typescript
// Strapi v5 REST query — populate only what you need
GET /api/products?populate[category][fields][0]=name&populate[media][fields][0]=url&fields[0]=name&fields[1]=slug&fields[2]=price
```

---

## 17. Common Anti-patterns

```typescript
// ❌ WRONG: Populate everything (kills performance)
GET /api/products?populate=*

// ✅ CORRECT: Populate only needed relations and fields
GET /api/products?populate[category][fields][0]=name&fields[0]=name&fields[1]=slug

// ❌ WRONG: No pagination
GET /api/products    // returns defaultLimit (25) — but no explicit control

// ✅ CORRECT: Always paginate
GET /api/products?pagination[page]=1&pagination[pageSize]=20

// ❌ WRONG: Relation only defined on one side
"products": { "type": "relation", "relation": "oneToMany", "target": "api::product.product" }
// Missing mappedBy — Strapi v5 requires both sides

// ✅ CORRECT: Both sides defined with inversedBy/mappedBy

// ❌ WRONG: uid field localized
"slug": { "type": "uid", "targetField": "name", "pluginOptions": { "i18n": { "localized": true } } }
// Creates different slugs per locale — breaks URL routing

// ✅ CORRECT: uid never localized
"slug": { "type": "uid", "targetField": "name" }
```

---

## 18. Verification Checklist

### New content type
- [ ] `kind` is `collectionType` or `singleType`
- [ ] `singularName` and `pluralName` are lowercase kebab-case
- [ ] Has `slug` (uid) field if content is URL-accessible
- [ ] `slug` is NOT localized
- [ ] SEO fields present (`seo_title`, `seo_description`, `seo_image` or `shared.seo` component)
- [ ] i18n enabled if content is multilingual
- [ ] Text fields have `maxLength` constraints
- [ ] Relations have both sides defined (`inversedBy` + `mappedBy`)
- [ ] `draftAndPublish` set appropriately
- [ ] Public permissions set in bootstrap hook (if public API)

### Storage (R2 / S3)
- [ ] Provider installed and in package.json
- [ ] `config/plugins.ts` has provider config
- [ ] `config/middlewares.ts` CSP updated with storage domain
- [ ] All env vars in `.env.example`

### Docker
- [ ] `docker-entrypoint.sh` exists and is executable
- [ ] Health check on `/_health` endpoint
- [ ] PostgreSQL has `healthcheck` + `depends_on` with condition
- [ ] Volumes mounted for `config/`, `src/`, `public/uploads/`
- [ ] `NODE_OPTIONS=--max-old-space-size=1536` set in Dockerfile

### Security
- [ ] All secrets in environment variables — never hardcoded
- [ ] `.env` in `.gitignore`
- [ ] CSP headers configured for all external domains
- [ ] `maxLimit: 100` in `config/api.ts` — prevents unbounded queries
