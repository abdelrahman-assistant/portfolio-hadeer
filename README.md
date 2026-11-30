# Hadeer Ismail Portfolio

Arabic RTL portfolio built with **Nuxt 3 + TypeScript**, **Supabase** (Postgres, Auth, Storage) and a **Three.js** journey board. The public site keeps the original one-screen deck, palette, fonts and copy; a protected admin panel manages all content.

## Stack

- Nuxt `3.21.11` with SSR
- `@nuxtjs/supabase` `2.1.0`
- Three.js `0.186.1` (client-only board, static fallback)
- Zod `4.6.7` for Arabic validation messages
- Plain CSS with the original design tokens; self-hosted Alexandria and IBM Plex Sans Arabic fonts
- No Tailwind, UI kit, font module or other runtime dependencies

## Requirements

- Node.js 20+
- A Supabase project (free tier is enough)
- npm

## 1. Install

```bash
npm install
```

## 2. Set up Supabase

### 2.1 Run the schema

Open **Supabase Dashboard → SQL Editor** and run, in order:

1. `supabase/migrations/0001_init.sql` — tables, indexes, `is_admin()`, RLS policies, storage buckets (`project-images`, `cv`).
2. `supabase/seed.sql` — the six chapters, 16 skills, 18 projects and 59 site settings, copied from the original page.

> Run the seed **once on a fresh database**. It is not idempotent for chapters/projects/skills: a second run will duplicate rows or fail on the unique `chapters.square_number` / `chapters.slug` constraints. To start over, reset the project or truncate the content tables first.

### 2.2 Create the first admin

There is deliberately **no sign-up page** and no self-service admin registration.

1. In **Authentication → Users**, create a user with email + password (confirm the email if confirmation is enabled).
2. In **SQL Editor**, add that user to `admin_users`:

```sql
insert into public.admin_users (user_id)
select id from auth.users where email = 'you@example.com'
on conflict (user_id) do nothing;
```

The application only grants `/admin` access when the signed-in user has a row in `admin_users` **and** the RLS helper `public.is_admin()` allows writes.

### 2.3 Environment variables

Copy `.env.example` to `.env`:

```dotenv
SUPABASE_URL=https://YOUR_PROJECT.supabase.co
SUPABASE_KEY=YOUR_ANON_OR_PUBLISHABLE_KEY
```

- `SUPABASE_URL` — Project URL from **Project Settings → API**.
- `SUPABASE_KEY` — the **anon / publishable** key only.
- Never put the `service_role` key in `.env`, Nuxt runtime config, or any client code. All writes are authorized by Supabase Auth + RLS.
- `@nuxtjs/supabase` also accepts `NUXT_PUBLIC_SUPABASE_URL` / `NUXT_PUBLIC_SUPABASE_KEY`; this project intentionally uses the two-variable form in `.env.example`.

## 3. Run locally

```bash
npm run dev
```

- Public deck: `http://localhost:3000`
- Admin login: `http://localhost:3000/admin/login`
- Admin dashboard: `http://localhost:3000/admin`

## Routes

| Route | Purpose |
| --- | --- |
| `/` | Public 9-slide deck with hash routes `#news`, `#seo`, `#website`, `#social`, `#outside`, `#final` |
| `/admin/login` | Password sign-in, admin membership check, no sign-up |
| `/admin` | Counts, recent projects, quick links |
| `/admin/projects` | Search, filter by chapter/status, group, reorder, publish/unpublish, delete |
| `/admin/projects/new` | Create a project |
| `/admin/projects/:id` | Edit, upload cover, publish, delete a project |
| `/admin/chapters` | Edit the six chapters, block duplicate squares, manage and reorder skills |
| `/admin/settings` | Edit every `site_settings` key and upload the CV |

All `/admin/**` pages except login use `middleware/admin.ts` and the `admin` layout. Admin pages are marked `noindex, nofollow`.

## Content model

- `chapters` — six rows: `news`, `seo`, `website`, `social`, `outside`, `final`; each has a board square, kind (`ladder`, `snake`, `normal`, `end`), optional target square, HTML copy and publish flag.
- `skills` — per chapter, ordered by `position`.
- `projects` — belongs to a chapter; ordered by `position`; optional `brand_group` in `name|location` format for the Social brand grid.
- `site_settings` — every public label/copy/SEO value, plus board JSON:
  - `board_labels` — board labels per chapter slug.
  - `board_extra_squares` — extra Outside squares (`88`, `94`).
  - `board_decor_snakes` — decorative snake head/tail/seed data.
- `admin_users` — allow-list of auth users permitted to administer content.

Content writes go through the browser client using the anon key and RLS; the service-role key is never used.

## Admin behavior

- **Validation** — Zod schemas produce Arabic field errors; chapter saves also block:
  - a square number already used by another chapter;
  - a target square that collides with another chapter start or target;
  - a ladder/snake without a target square;
  - a target equal to its own start square.
- **Images** — JPG/PNG/WebP, max 2MB, uploaded to the public `project-images` bucket. Covers are referenced by storage path.
- **CV** — PDF, max 10MB, uploaded to the public `cv` bucket as `hadeer-ismail-cv.pdf`; `cv_url` is updated automatically.
- **Deletes** — inline confirmation only (no browser `alert` / `confirm`).
- **Save feedback** — successes show `تم الحفظ` (or a specific create/delete message); failures show the database error with Arabic context.
- **Ordering** — project, chapter and skill reordering normalizes `position` values and persists them.

## Build and deploy

```bash
npm run build
node .output/server/index.mjs
```

Or deploy the repository to a Nuxt-compatible host (Vercel, Netlify, a Node server, etc.). Set `SUPABASE_URL` and `SUPABASE_KEY` in the host's environment variables.

### Cloudflare Workers

The build uses Nitro's `cloudflare-module` preset and deploys as a Worker with static assets:

```bash
npx wrangler login
npm run deploy:cloudflare
```

`wrangler.jsonc` holds the Worker name and compatibility flags; the build reads `.env` at build time, so `SUPABASE_URL` and `SUPABASE_KEY` must be present. The first deploy creates the Worker at `https://<worker-name>.<account-subdomain>.workers.dev`. Run `npx wrangler rollback` to revert a deployment.

In Supabase:

- Add the production URL under **Authentication → URL Configuration** (Site URL and redirect URLs).
- Keep RLS enabled; do not disable policies to “make it work”.
- Keep the storage buckets public only for reads; all writes remain admin-only through RLS.

## Useful commands

```bash
npm run dev         # development server
npm run build       # production SSR build
npm run preview     # preview the production build
npx nuxi typecheck  # TypeScript / Vue template check
```

## Project layout

```text
hadeer-portfolio/
├─ assets/css/            # design tokens, public deck styles, admin styles
├─ components/            # deck, board, chapter, showcase, admin notice
├─ composables/           # public SSR data fetch
├─ layouts/               # default + protected admin shell
├─ middleware/admin.ts    # auth + admin_users check
├─ pages/index.vue        # public deck
├─ pages/admin/**         # dashboard, projects, chapters, settings, login
├─ public/fonts/          # self-hosted Alexandria + IBM Plex Sans Arabic
├─ supabase/              # migration + verbatim seed
├─ types/site.ts          # shared content types
└─ utils/                 # slide/fit helpers + Zod admin validation
```

The original single-file reference is preserved outside this folder at `source/hadeer-portfolio-v3.html` and is not modified by the app.
