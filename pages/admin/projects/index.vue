<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import type { Chapter, Project } from '~/types/site'

definePageMeta({ middleware: 'admin', layout: 'admin' })

useSeoMeta({
  title: 'الأعمال',
  robots: 'noindex, nofollow',
})

const client = useSupabaseClient<any>()
const route = useRoute()

type ProjectRow = Project & { chapters?: { title?: string; slug?: string } | null }
type ChapterRow = Pick<Chapter, 'id' | 'title' | 'slug' | 'position'>

const loading = ref(true)
const busy = ref('')
const errorMessage = ref('')
const notice = ref<{ type: 'success' | 'error' | 'info'; message: string } | null>(null)

const projects = ref<ProjectRow[]>([])
const chapters = ref<ChapterRow[]>([])

const search = ref('')
const chapterFilter = ref(typeof route.query.chapter === 'string' ? route.query.chapter : '')
const statusFilter = ref(String(route.query.status ?? 'all'))
const grouped = ref(true)
const confirmDelete = ref('')

function coverUrl(project: ProjectRow) {
  if (!project.cover_image_path) return ''
  return client.storage.from('project-images').getPublicUrl(project.cover_image_path).data.publicUrl
}

async function load() {
  loading.value = true
  errorMessage.value = ''

  const [projectsRes, chaptersRes] = await Promise.all([
    client
      .from('projects')
      .select('id, chapter_id, brand_id, title, marker, subtitle, url, cta_label, cover_image_path, result_text, brand_group, position, published, created_at, chapters(title, slug)')
      .order('position'),
    client.from('chapters').select('id, title, slug, position').order('position'),
  ])

  const error = projectsRes.error || chaptersRes.error
  if (error) {
    errorMessage.value = `تعذر تحميل الأعمال: ${error.message}`
    loading.value = false
    return
  }

  projects.value = (projectsRes.data ?? []) as ProjectRow[]
  chapters.value = (chaptersRes.data ?? []) as ChapterRow[]
  loading.value = false
}

onMounted(async () => {
  if (route.query.saved === 'created') {
    notice.value = { type: 'success', message: 'تم الحفظ: تم إنشاء العمل بنجاح.' }
  } else if (route.query.saved === 'deleted') {
    notice.value = { type: 'success', message: 'تم حذف العمل.' }
  } else if (route.query.saved === 'updated') {
    notice.value = { type: 'success', message: 'تم الحفظ.' }
  }
  await load()
})

const chapterOrder = computed(() => {
  const map = new Map<string, number>()
  chapters.value.forEach((chapter, index) => map.set(chapter.id, index))
  return map
})

const filtered = computed(() => {
  const query = search.value.trim().toLowerCase()
  return projects.value
    .filter((project) => !chapterFilter.value || project.chapter_id === chapterFilter.value)
    .filter((project) => {
      if (statusFilter.value === 'published') return project.published
      if (statusFilter.value === 'draft') return !project.published
      return true
    })
    .filter((project) => {
      if (!query) return true
      const haystack = [
        project.title,
        project.marker,
        project.subtitle,
        project.result_text,
        project.brand_group ?? '',
        project.chapters?.title ?? '',
      ]
        .join(' ')
        .toLowerCase()
      return haystack.includes(query)
    })
    .sort((a, b) => {
      const chapterDiff = (chapterOrder.value.get(a.chapter_id) ?? 99) - (chapterOrder.value.get(b.chapter_id) ?? 99)
      if (chapterDiff) return chapterDiff
      if (a.position !== b.position) return a.position - b.position
      return a.title.localeCompare(b.title, 'ar')
    })
})

const groups = computed(() =>
  chapters.value
    .map((chapter) => ({
      chapter,
      items: filtered.value.filter((project) => project.chapter_id === chapter.id),
    }))
    .filter((group) => group.items.length > 0),
)

const resultCount = computed(() => filtered.value.length)

function chapterName(project: ProjectRow) {
  return project.chapters?.title || chapters.value.find((chapter) => chapter.id === project.chapter_id)?.title || 'بدون فصل'
}

async function togglePublished(project: ProjectRow) {
  busy.value = project.id
  notice.value = null
  const next = !project.published
  project.published = next
  const { error } = await client.from('projects').update({ published: next }).eq('id', project.id)
  busy.value = ''

  if (error) {
    project.published = !next
    notice.value = { type: 'error', message: `تعذر تغيير حالة النشر: ${error.message}` }
    return
  }

  notice.value = {
    type: 'success',
    message: next ? 'تم نشر العمل وأصبح ظاهرًا على الموقع.' : 'تم إخفاء العمل عن الموقع.',
  }
}

function siblingsOf(project: ProjectRow) {
  return projects.value
    .filter((row) => row.chapter_id === project.chapter_id)
    .sort((a, b) => {
      if (a.position !== b.position) return a.position - b.position
      return a.title.localeCompare(b.title, 'ar')
    })
}

async function move(project: ProjectRow, direction: -1 | 1) {
  const siblings = siblingsOf(project)
  const index = siblings.findIndex((row) => row.id === project.id)
  const target = index + direction
  if (index < 0 || target < 0 || target >= siblings.length) return

  busy.value = project.id
  notice.value = null

  const reordered = [...siblings]
  const [moved] = reordered.splice(index, 1)
  reordered.splice(target, 0, moved!)

  const results = await Promise.all(
    reordered.map((row, idx) =>
      client.from('projects').update({ position: idx + 1 }).eq('id', row.id),
    ),
  )
  const failed = results.find((result) => result.error)
  busy.value = ''

  if (failed?.error) {
    notice.value = { type: 'error', message: `تعذر حفظ الترتيب: ${failed.error.message}` }
    await load()
    return
  }

  await load()
  notice.value = { type: 'success', message: 'تم حفظ الترتيب.' }
}

async function remove(project: ProjectRow) {
  busy.value = project.id
  notice.value = null

  if (project.cover_image_path) {
    await client.storage.from('project-images').remove([project.cover_image_path])
  }

  const { error } = await client.from('projects').delete().eq('id', project.id)
  busy.value = ''
  confirmDelete.value = ''

  if (error) {
    notice.value = { type: 'error', message: `تعذر حذف العمل: ${error.message}` }
    return
  }

  projects.value = projects.value.filter((row) => row.id !== project.id)
  notice.value = { type: 'success', message: 'تم حذف العمل.' }
}

function itemDisabled(project: ProjectRow, direction: -1 | 1) {
  const siblings = siblingsOf(project)
  const index = siblings.findIndex((row) => row.id === project.id)
  return busy.value === project.id || index + direction < 0 || index + direction >= siblings.length
}
</script>

<template>
  <div>
    <header class="admin-header">
      <div>
        <div class="admin-eyebrow">إدارة المحتوى</div>
        <h1 class="admin-title">الأعمال</h1>
        <p class="admin-subtitle">
          أضيفي وعدّلي الأعمال، وحددي الفصل والترتيب وحالة النشر. السحب بين الفصول
          يتم من خلال اختيار الفصل داخل كل عمل.
        </p>
      </div>
      <div class="admin-header-actions">
        <NuxtLink to="/admin/projects/new" class="admin-btn admin-btn-primary">+ عمل جديد</NuxtLink>
      </div>
    </header>

    <AdminNotice
      v-if="errorMessage"
      :message="errorMessage"
      type="error"
      @close="errorMessage = ''"
    />
    <AdminNotice
      v-else-if="notice"
      :message="notice.message"
      :type="notice.type"
      @close="notice = null"
    />

    <div class="admin-toolbar">
      <div class="admin-search">
        <input
          v-model="search"
          type="search"
          placeholder="ابحث بالعنوان أو العلامة أو الوصف…"
          aria-label="بحث في الأعمال"
        >
      </div>

      <select v-model="chapterFilter" class="admin-select" aria-label="تصفية حسب الفصل" style="flex: 0 1 190px">
        <option value="">كل الفصول</option>
        <option v-for="chapter in chapters" :key="chapter.id" :value="chapter.id">
          {{ chapter.title }}
        </option>
      </select>

      <select v-model="statusFilter" aria-label="تصفية حسب حالة النشر" style="flex: 0 1 160px">
        <option value="all">كل الحالات</option>
        <option value="published">منشور</option>
        <option value="draft">مسودة</option>
      </select>

      <button
        class="admin-btn admin-btn-small"
        type="button"
        :class="{ 'admin-btn-gold': grouped }"
        :aria-pressed="grouped"
        @click="grouped = !grouped"
      >
        {{ grouped ? 'مجموعة حسب الفصل' : 'قائمة مسطحة' }}
      </button>
    </div>

    <div v-if="loading" class="admin-loading">
      <span class="admin-spinner" />
      جارٍ تحميل الأعمال…
    </div>

    <template v-else>
      <div v-if="!filtered.length" class="admin-empty">
        <strong>{{ projects.length ? 'لا توجد نتائج مطابقة' : 'لا توجد أعمال بعد' }}</strong>
        <template v-if="projects.length">
          جرّبي تغيير البحث أو الفلاتر.
        </template>
        <template v-else>
          ابدئي بإضافة أول عمل من زر «عمل جديد».
        </template>
      </div>

      <p v-else class="admin-settings-count" style="margin-bottom: 12px">
        {{ resultCount }} {{ resultCount === 1 ? 'عمل' : 'أعمال' }} ظاهرة
      </p>

      <template v-if="grouped">
        <section v-for="group in groups" :key="group.chapter.id" class="admin-group">
          <div class="admin-group-head">
            <h2 class="admin-group-title">{{ group.chapter.title }}</h2>
            <span class="admin-group-count">{{ group.items.length }} عمل</span>
          </div>

          <div class="admin-list">
            <article v-for="project in group.items" :key="project.id" class="admin-item">
              <img
                v-if="coverUrl(project)"
                class="admin-thumb"
                :src="coverUrl(project)"
                :alt="project.title"
                loading="lazy"
              >
              <span v-else class="admin-thumb-empty">لا صورة</span>

              <div class="admin-item-main">
                <div class="admin-item-title">
                  {{ project.title }}
                  <span class="admin-badge" :class="project.published ? 'is-published' : 'is-draft'">
                    {{ project.published ? 'منشور' : 'مسودة' }}
                  </span>
                  <span v-if="project.brand_group" class="admin-badge is-muted">
                    {{ project.brand_group }}
                  </span>
                </div>
                <div class="admin-item-meta">
                  <span>{{ project.marker || 'بدون علامة' }}</span>
                  <span class="dot" />
                  <span>#{{ project.position }}</span>
                  <template v-if="project.subtitle">
                    <span class="dot" />
                    <span>{{ project.subtitle }}</span>
                  </template>
                </div>
              </div>

              <div class="admin-item-actions">
                <button
                  class="admin-btn admin-btn-small admin-btn-ghost admin-icon-btn"
                  type="button"
                  title="تحريك لأعلى"
                  aria-label="تحريك لأعلى"
                  :disabled="itemDisabled(project, -1)"
                  @click="move(project, -1)"
                >
                  ↑
                </button>
                <button
                  class="admin-btn admin-btn-small admin-btn-ghost admin-icon-btn"
                  type="button"
                  title="تحريك لأسفل"
                  aria-label="تحريك لأسفل"
                  :disabled="itemDisabled(project, 1)"
                  @click="move(project, 1)"
                >
                  ↓
                </button>
                <button
                  class="admin-btn admin-btn-small"
                  type="button"
                  :disabled="busy === project.id"
                  @click="togglePublished(project)"
                >
                  {{ project.published ? 'إخفاء' : 'نشر' }}
                </button>
                <NuxtLink :to="`/admin/projects/${project.id}`" class="admin-btn admin-btn-small admin-btn-gold">
                  تعديل
                </NuxtLink>

                <template v-if="confirmDelete === project.id">
                  <span class="admin-inline-confirm">
                    حذف نهائي؟
                    <button
                      class="admin-btn admin-btn-small admin-btn-danger"
                      type="button"
                      :disabled="busy === project.id"
                      @click="remove(project)"
                    >
                      نعم، احذف
                    </button>
                    <button
                      class="admin-btn admin-btn-small admin-btn-ghost"
                      type="button"
                      @click="confirmDelete = ''"
                    >
                      إلغاء
                    </button>
                  </span>
                </template>
                <button
                  v-else
                  class="admin-btn admin-btn-small admin-btn-danger"
                  type="button"
                  @click="confirmDelete = project.id"
                >
                  حذف
                </button>
              </div>
            </article>
          </div>
        </section>
      </template>

      <div v-else class="admin-list">
        <article v-for="project in filtered" :key="project.id" class="admin-item">
          <img
            v-if="coverUrl(project)"
            class="admin-thumb"
            :src="coverUrl(project)"
            :alt="project.title"
            loading="lazy"
          >
          <span v-else class="admin-thumb-empty">لا صورة</span>

          <div class="admin-item-main">
            <div class="admin-item-title">
              {{ project.title }}
              <span class="admin-badge" :class="project.published ? 'is-published' : 'is-draft'">
                {{ project.published ? 'منشور' : 'مسودة' }}
              </span>
            </div>
            <div class="admin-item-meta">
              <span>{{ chapterName(project) }}</span>
              <span class="dot" />
              <span>{{ project.marker || 'بدون علامة' }}</span>
              <span class="dot" />
              <span>#{{ project.position }}</span>
            </div>
          </div>

          <div class="admin-item-actions">
            <button
              class="admin-btn admin-btn-small admin-btn-ghost admin-icon-btn"
              type="button"
              aria-label="تحريك لأعلى"
              :disabled="itemDisabled(project, -1)"
              @click="move(project, -1)"
            >
              ↑
            </button>
            <button
              class="admin-btn admin-btn-small admin-btn-ghost admin-icon-btn"
              type="button"
              aria-label="تحريك لأسفل"
              :disabled="itemDisabled(project, 1)"
              @click="move(project, 1)"
            >
              ↓
            </button>
            <button
              class="admin-btn admin-btn-small"
              type="button"
              :disabled="busy === project.id"
              @click="togglePublished(project)"
            >
              {{ project.published ? 'إخفاء' : 'نشر' }}
            </button>
            <NuxtLink :to="`/admin/projects/${project.id}`" class="admin-btn admin-btn-small admin-btn-gold">
              تعديل
            </NuxtLink>

            <template v-if="confirmDelete === project.id">
              <span class="admin-inline-confirm">
                حذف نهائي؟
                <button
                  class="admin-btn admin-btn-small admin-btn-danger"
                  type="button"
                  :disabled="busy === project.id"
                  @click="remove(project)"
                >
                  نعم، احذف
                </button>
                <button
                  class="admin-btn admin-btn-small admin-btn-ghost"
                  type="button"
                  @click="confirmDelete = ''"
                >
                  إلغاء
                </button>
              </span>
            </template>
            <button
              v-else
              class="admin-btn admin-btn-small admin-btn-danger"
              type="button"
              @click="confirmDelete = project.id"
            >
              حذف
            </button>
          </div>
        </article>
      </div>
    </template>
  </div>
</template>
