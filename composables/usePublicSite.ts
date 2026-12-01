import type { Brand, Chapter, Project, SitePayload, Skill } from '~/types/site'
import localContent from '~/data/content.json'

function assemble(
  chapterRows: Chapter[],
  skillRows: Skill[],
  projectRows: Project[],
  settingRows: { key: string; value: string }[],
  brandRows: Brand[],
): SitePayload {
  const brandsMap = new Map<string, Brand>()
  for (const b of brandRows) brandsMap.set(b.id, b)

  const chapters = chapterRows
    .map((chapter) => ({
      ...chapter,
      skills: skillRows
        .filter((skill) => skill.chapter_id === chapter.id)
        .sort((a, b) => a.position - b.position),
      projects: projectRows
        .filter((project) => project.chapter_id === chapter.id)
        .map((project) => ({
          ...project,
          brand: project.brand_id ? brandsMap.get(project.brand_id) ?? null : null,
        }))
        .sort((a, b) => a.position - b.position),
    }))
    .sort((a, b) => a.position - b.position)

  const settings: Record<string, string> = {}
  for (const row of settingRows) settings[row.key] = row.value

  return { chapters, brands: brandRows, settings }
}

/**
 * Content shipped with the build (data/content.json, generated from
 * supabase/migrations + seed + updates). Used when no Supabase project is
 * configured yet, so the public front end renders on its own.
 */
function localPayload(): SitePayload {
  const local = localContent as unknown as {
    chapters: Chapter[]
    skills: Skill[]
    projects: Project[]
    brands: Brand[]
    settings: Record<string, string>
  }
  return assemble(
    local.chapters,
    local.skills,
    local.projects,
    Object.entries(local.settings).map(([key, value]) => ({ key, value })),
    local.brands,
  )
}

export function usePublicSite() {
  return useAsyncData<SitePayload>('public-site', async () => {
    if (useRuntimeConfig().public.contentSource !== 'supabase') return localPayload()

    const client = useSupabaseClient()

    const [chaptersRes, skillsRes, projectsRes, settingsRes, brandsRes] = await Promise.all([
      client.from('chapters').select('*').eq('published', true).order('position'),
      client.from('skills').select('*').order('position'),
      client.from('projects').select('*').eq('published', true).order('position'),
      client.from('site_settings').select('key, value'),
      client.from('brands').select('*').eq('published', true).order('position'),
    ])

    const error = chaptersRes.error || skillsRes.error || projectsRes.error || settingsRes.error
    if (error) {
      throw createError({ statusCode: 500, statusMessage: error.message })
    }

    return assemble(
      (chaptersRes.data ?? []) as unknown as Chapter[],
      (skillsRes.data ?? []) as unknown as Skill[],
      (projectsRes.data ?? []) as unknown as Project[],
      (settingsRes.data ?? []) as unknown as { key: string; value: string }[],
      (brandsRes?.data ?? []) as unknown as Brand[],
    )
  })
}
