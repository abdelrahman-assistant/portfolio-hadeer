import type { Brand, Chapter, Project, SitePayload, Skill } from '~/types/site'

export function usePublicSite() {
  return useAsyncData<SitePayload>('public-site', async () => {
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

    const chapterRows = (chaptersRes.data ?? []) as unknown as Chapter[]
    const skillRows = (skillsRes.data ?? []) as unknown as Skill[]
    const projectRows = (projectsRes.data ?? []) as unknown as Project[]
    const settingRows = (settingsRes.data ?? []) as unknown as { key: string; value: string }[]
    const brandRows = (brandsRes?.data ?? []) as unknown as Brand[]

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
  })
}
