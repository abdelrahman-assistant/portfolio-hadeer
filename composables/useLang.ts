import { computed } from 'vue'
import ar from '~/locales/ar'
import en from '~/locales/en'

export type Lang = 'ar' | 'en'

const messages: Record<Lang, Record<string, string>> = {
  ar: ar as unknown as Record<string, string>,
  en: en as unknown as Record<string, string>,
}

/** Small allowlist of strings that stay as-is in both languages. */
export const I18N_ALLOWLIST = [
  'SEO',
  'Social Media',
  'Digital Marketing',
  'MY CV',
  'WhatsApp',
  'LinkedIn',
  'NDA',
  'Brief',
  'Freelance',
  'Reels',
  'Campaigns',
  'Content Plans',
  'Proposals',
  'Keywords',
  'Agency',
  'Clients',
  'EG',
  'KSA',
  'KW',
  'QA',
  'Destination',
  'Strive me',
  'Arabian Drive',
] as const

export function useLang() {
  const lang = useState<Lang>('site-lang', () => 'ar')
  const initialised = useState<boolean>('site-lang-ready', () => false)
  const switching = useState<boolean>('site-lang-switching', () => false)

  const cookie = useCookie<Lang>('lang', {
    path: '/',
    sameSite: 'lax',
    maxAge: 60 * 60 * 24 * 365,
  })
  const route = useRoute()

  if (!initialised.value) {
    const query = route.query?.lang
    const fromQuery = query === 'en' || query === 'ar' ? query : null
    lang.value = fromQuery ?? (cookie.value === 'en' ? 'en' : 'ar')
    cookie.value = lang.value
    initialised.value = true
  }

  const dir = computed<'rtl' | 'ltr'>(() => (lang.value === 'ar' ? 'rtl' : 'ltr'))

  function applyHtml(value: Lang) {
    if (!import.meta.client) return
    const root = document.documentElement
    root.lang = value
    root.dir = value === 'ar' ? 'rtl' : 'ltr'
    root.classList.toggle('lang-en', value === 'en')
    root.classList.toggle('lang-ar', value === 'ar')
  }

  applyHtml(lang.value)

  /** Static UI copy. `{var}` placeholders are replaced from `vars`. */
  function t(key: string, vars?: Record<string, string | number>): string {
    let text = messages[lang.value][key] ?? messages.ar[key] ?? key
    if (vars) {
      for (const [name, value] of Object.entries(vars)) {
        text = text.replaceAll(`{${name}}`, String(value))
      }
    }
    return text
  }

  /** Translated field from a DB row; falls back to the Arabic field. */
  function tr<T extends object>(row: T | null | undefined, field: string): string {
    if (!row) return ''
    const source = row as Record<string, unknown>
    if (lang.value === 'en') {
      const translated = source[`${field}_en`]
      if (typeof translated === 'string' && translated.trim()) return translated
      if (import.meta.dev) console.warn(`[i18n] Missing EN translation for "${field}"`, row)
    }
    const value = source[field]
    return typeof value === 'string' ? value : ''
  }

  /** Translated site_settings value (`key_en` row, then Arabic `key`). */
  function ts(settings: Record<string, string> | null | undefined, key: string): string {
    if (!settings) return ''
    if (lang.value === 'en') {
      const translated = settings[`${key}_en`]
      if (translated && translated.trim()) return translated
      if (import.meta.dev) console.warn(`[i18n] Missing EN translation for setting "${key}"`)
    }
    return settings[key] ?? ''
  }

  function setLang(next: Lang) {
    // The animation owns the `switching` lock, so setLang must not refuse to
    // run while that lock is held — that was stopping every switch mid-reveal.
    if (next === lang.value) return
    lang.value = next
    cookie.value = next
    applyHtml(next)
  }

  function beginSwitch() {
    switching.value = true
  }

  function endSwitch() {
    switching.value = false
  }

  return { lang, dir, switching, t, tr, ts, setLang, beginSwitch, endSwitch, applyHtml }
}
