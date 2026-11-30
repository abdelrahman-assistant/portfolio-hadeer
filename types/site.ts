export type ChapterKind = 'ladder' | 'snake' | 'normal' | 'end'

export interface Brand {
  id: string
  name: string
  name_en?: string | null
  logo_path: string
  position: number
  published: boolean
  created_at?: string
}

export interface Skill {
  id: string
  chapter_id: string
  name: string
  name_en?: string | null
  description: string
  description_en?: string | null
  position: number
}

export interface Project {
  id: string
  chapter_id: string
  brand_id?: string | null
  brand?: Brand | null
  title: string
  title_en?: string | null
  marker: string
  marker_en?: string | null
  subtitle: string
  subtitle_en?: string | null
  url: string
  cta_label: string
  cta_label_en?: string | null
  cover_image_path: string
  result_text: string
  result_text_en?: string | null
  brand_group: string | null
  brand_group_en?: string | null
  position: number
  published: boolean
  created_at: string
}

export interface Chapter {
  id: string
  slug: string
  position: number
  square_number: number
  kind: ChapterKind
  title: string
  title_en?: string | null
  badge_text: string | null
  badge_text_en?: string | null
  story_html: string
  story_html_en?: string | null
  next_html: string
  next_html_en?: string | null
  target_square: number | null
  published: boolean
  skills: Skill[]
  projects: Project[]
}

export interface SitePayload {
  chapters: Chapter[]
  brands: Brand[]
  settings: Record<string, string>
}

export type SlideType = 'portfolio' | 'cover' | 'skills' | 'about' | 'board' | 'chapter' | 'outside' | 'beyond' | 'final'

export interface SlideDef {
  type: SlideType
  slug: string
  chapter?: Chapter
}

export interface ExtraSquare {
  square: number
  chapter_slug: string
  label: string
  label_en?: string | null
}

export interface SkillsGroup {
  number?: string
  title: string
  title_en?: string | null
  items: string[]
}

export interface SkillsSlideData {
  title: string
  subtitle: string
  years_badge: string
  groups: SkillsGroup[]
  footer?: string
  footer_note?: string
}

export interface BeyondOption {
  id?: string
  label?: string
  label_en?: string | null
  title?: string
  title_en?: string | null
  icon: string
  url: string
}

export interface BeyondSlideData {
  title: string
  tagline: string
  paragraphs: string[]
  prompt: string
  options?: BeyondOption[]
  items?: BeyondOption[]
}
