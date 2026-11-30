import type { Chapter, ExtraSquare, SlideDef } from '~/types/site'

/**
 * Single source of truth for the deck order.
 *
 * Reorder this list to move whole groups/slides around. The "chapters" entry
 * expands to every story chapter in its own relative order, so moving the
 * board (or the cover) is a one-line change.
 */
const SLIDE_ORDER = [
  'portfolio',
  'board',
  'cover',
  'skills',
  'about',
  'chapters',
  'beyond',
  'final',
] as const

type SlideSlot = (typeof SLIDE_ORDER)[number]

export function buildSlides(chapters: Chapter[]): SlideDef[] {
  const ordered = [...chapters].sort((a, b) => a.position - b.position)
  const final = ordered.find((chapter) => chapter.slug === 'final')
  const chapterSlides = ordered.filter((chapter) => chapter.slug !== 'outside' && chapter.slug !== 'final')

  const slots: Record<SlideSlot, SlideDef[]> = {
    portfolio: [{ type: 'portfolio', slug: 'portfolio' }],
    board: [{ type: 'board', slug: 'board' }],
    cover: [{ type: 'cover', slug: 'start' }],
    skills: [{ type: 'skills', slug: 'skills' }],
    about: [{ type: 'about', slug: 'about' }],
    chapters: chapterSlides.map((chapter) => ({
      type: 'chapter' as const,
      slug: chapter.slug,
      chapter,
    })),
    beyond: [{ type: 'beyond', slug: 'beyond' }],
    final: final ? [{ type: 'final' as const, slug: 'final', chapter: final }] : [],
  }

  return SLIDE_ORDER.flatMap((slot) => slots[slot])
}

export function slideIndexForSlug(slides: SlideDef[], slug: string): number {
  if (slug === 'outside') {
    return slides.findIndex((slide) => slide.slug === 'offline')
  }
  return slides.findIndex((slide) => slide.slug !== '' && slide.slug === slug)
}

export function parseJson<T>(value: string | undefined, fallback: T): T {
  if (!value) return fallback
  try {
    return JSON.parse(value) as T
  } catch {
    return fallback
  }
}

export function extraSquares(settings: Record<string, string>): ExtraSquare[] {
  const rows = parseJson<ExtraSquare[]>(settings.board_extra_squares, [])
  return rows
    .filter((row) => Number.isInteger(row.square) && row.square >= 1 && row.square <= 100)
    .sort((a, b) => a.square - b.square)
}

export function outsideStops(chapter: Chapter | undefined, settings: Record<string, string>): number[] {
  if (!chapter) return []
  const extras = extraSquares(settings)
    .filter((row) => row.chapter_slug === chapter.slug)
    .map((row) => row.square)
  return [...new Set([chapter.square_number, ...extras])].sort((a, b) => a - b)
}

export function kindLabel(kind: string, settings: Record<string, string>): string {
  const map: Record<string, string> = {
    ladder: settings.kind_ladder ?? '',
    snake: settings.kind_snake ?? '',
    normal: settings.kind_normal ?? '',
    end: settings.kind_end ?? '',
  }
  return map[kind] ?? ''
}
