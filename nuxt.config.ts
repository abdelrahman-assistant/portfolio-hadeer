// The public front end can run on the content baked into the build
// (data/content.json) until a Supabase project is wired up. Setting
// SUPABASE_URL / SUPABASE_KEY at build time switches it back to Supabase.
const hasSupabase = Boolean(process.env.SUPABASE_URL && process.env.SUPABASE_KEY)

export default defineNuxtConfig({
  compatibilityDate: '2025-07-15',
  devtools: { enabled: false },
  modules: ['@nuxtjs/supabase'],
  css: ['~/assets/css/tokens.css'],
  runtimeConfig: {
    public: {
      contentSource: hasSupabase ? 'supabase' : 'local',
    },
  },
  supabase: {
    redirect: false,
    // Placeholders keep the module's client constructible when no project is
    // configured; nothing calls it while contentSource is 'local'.
    url: process.env.SUPABASE_URL || 'https://placeholder.supabase.co',
    key: process.env.SUPABASE_KEY || 'placeholder-anon-key',
  },
  app: {
    head: {
      htmlAttrs: { lang: 'ar', dir: 'rtl' },
      meta: [
        { charset: 'utf-8' },
        { name: 'viewport', content: 'width=device-width, initial-scale=1.0' },
      ],
      link: [{ rel: 'icon', type: 'image/svg+xml', href: '/favicon.svg' }],
    },
  },
  typescript: {
    strict: true,
  },
})
