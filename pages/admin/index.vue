<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue'
import type { Project } from '~/types/site'

definePageMeta({ middleware: 'admin', layout: 'admin' })

useSeoMeta({
  title: 'لوحة التحكم',
  robots: 'noindex, nofollow',
})

const client = useSupabaseClient<any>()

type RecentProject = Pick<Project, 'id' | 'title' | 'marker' | 'published' | 'created_at' | 'chapter_id'> & {
  chapterTitle: string
}

const loading = ref(true)
const errorMessage = ref('')
const stats = reactive({
  projects: 0,
  published: 0,
  chapters: 0,
  skills: 0,
  brands: 0,
})
const recent = ref<RecentProject[]>([])

async function load() {
  loading.value = true
  errorMessage.value = ''

  const [projects, published, chapters, skills, brandsRes, recentRes, chapterNamesRes] = await Promise.all([
    client.from('projects').select('id', { count: 'exact', head: true }),
    client.from('projects').select('id', { count: 'exact', head: true }).eq('published', true),
    client.from('chapters').select('id', { count: 'exact', head: true }),
    client.from('skills').select('id', { count: 'exact', head: true }),
    client.from('brands').select('id', { count: 'exact', head: true }),
    client
      .from('projects')
      .select('id, title, marker, published, created_at, chapter_id')
      .order('created_at', { ascending: false })
      .limit(5),
    client.from('chapters').select('id, title'),
  ])

  const failed = [projects, published, chapters, skills, brandsRes, recentRes, chapterNamesRes].find((result) => result.error)
  if (failed?.error) {
    errorMessage.value = `تعذر تحميل بيانات اللوحة: ${failed.error.message}`
    loading.value = false
    return
  }

  stats.projects = projects.count ?? 0
  stats.published = published.count ?? 0
  stats.chapters = chapters.count ?? 0
  stats.skills = skills.count ?? 0
  stats.brands = brandsRes.count ?? 0

  const chapterNames = new Map<string, string>(
    ((chapterNamesRes.data ?? []) as { id: string; title: string }[]).map((chapter) => [chapter.id, chapter.title]),
  )
  recent.value = ((recentRes.data ?? []) as unknown as RecentProject[]).map((project) => ({
    ...project,
    chapterTitle: chapterNames.get(project.chapter_id) ?? 'بدون فصل',
  }))
  loading.value = false
}

onMounted(load)

const draftCount = computed(() => Math.max(0, stats.projects - stats.published))
</script>

<template>
  <div>
    <header class="admin-header">
      <div>
        <div class="admin-eyebrow">نظرة عامة</div>
        <h1 class="admin-title">أهلًا بيكِ في لوحة التحكم</h1>
        <p class="admin-subtitle">
          كل ما يظهر على الموقع من أعمال وفصول ونصوص يمكن تعديله من هنا. الحفظ يتم مباشرة
          على قاعدة البيانات.
        </p>
      </div>
      <div class="admin-header-actions">
        <NuxtLink to="/admin/projects/new" class="admin-btn admin-btn-primary">+ عمل جديد</NuxtLink>
        <NuxtLink to="/" target="_blank" class="admin-btn">معاينة الموقع ↗</NuxtLink>
      </div>
    </header>

    <AdminNotice v-if="errorMessage" :message="errorMessage" type="error" @close="errorMessage = ''" />

    <div v-if="loading" class="admin-loading">
      <span class="admin-spinner" />
      جارٍ تحميل البيانات…
    </div>

    <template v-else>
      <div class="admin-stats">
        <NuxtLink to="/admin/projects" class="admin-stat">
          <span class="admin-stat-value">{{ stats.projects }}</span>
          <span class="admin-stat-label">إجمالي الأعمال</span>
          <span class="admin-stat-note">كل المشاريع في كل الفصول</span>
        </NuxtLink>
        <NuxtLink to="/admin/projects?status=published" class="admin-stat">
          <span class="admin-stat-value">{{ stats.published }}</span>
          <span class="admin-stat-label">أعمال منشورة</span>
          <span class="admin-stat-note">{{ draftCount }} مسودة غير منشورة</span>
        </NuxtLink>
        <NuxtLink to="/admin/chapters" class="admin-stat">
          <span class="admin-stat-value">{{ stats.chapters }}</span>
          <span class="admin-stat-label">الفصول</span>
          <span class="admin-stat-note">مرتبطة بمربعات اللوحة</span>
        </NuxtLink>
        <NuxtLink to="/admin/chapters" class="admin-stat">
          <span class="admin-stat-value">{{ stats.skills }}</span>
          <span class="admin-stat-label">المهارات</span>
          <span class="admin-stat-note">موزعة على الفصول</span>
        </NuxtLink>
        <NuxtLink to="/admin/brands" class="admin-stat">
          <span class="admin-stat-value">{{ stats.brands }}</span>
          <span class="admin-stat-label">البراندات</span>
          <span class="admin-stat-note">المعروضة في الشريط الدائري</span>
        </NuxtLink>
      </div>

      <div class="admin-row-2">
        <section class="admin-card">
          <div class="admin-card-head">
            <div>
              <h2 class="admin-card-title">أحدث الأعمال</h2>
              <p class="admin-card-hint">آخر ما تمت إضافته أو تعديله.</p>
            </div>
            <NuxtLink to="/admin/projects" class="admin-btn admin-btn-small admin-btn-ghost">الكل</NuxtLink>
          </div>

          <div v-if="recent.length" class="admin-list">
            <NuxtLink
              v-for="project in recent"
              :key="project.id"
              :to="`/admin/projects/${project.id}`"
              class="admin-item"
              style="text-decoration: none; color: inherit"
            >
              <div class="admin-item-main">
                <div class="admin-item-title">
                  {{ project.title }}
                  <span class="admin-badge" :class="project.published ? 'is-published' : 'is-draft'">
                    {{ project.published ? 'منشور' : 'مسودة' }}
                  </span>
                </div>
                <div class="admin-item-meta">
                  <span>{{ project.marker || 'بدون علامة' }}</span>
                  <span class="dot" />
                  <span>{{ project.chapterTitle }}</span>
                </div>
              </div>
              <span class="admin-badge is-muted">تعديل</span>
            </NuxtLink>
          </div>

          <div v-else class="admin-empty">
            <strong>لا توجد أعمال بعد</strong>
            ابدأ بإضافة أول عمل من زر «عمل جديد».
          </div>
        </section>

        <div>
          <section class="admin-card">
            <div class="admin-card-head">
              <h2 class="admin-card-title">روابط سريعة</h2>
            </div>
            <div class="admin-list">
              <NuxtLink to="/admin/projects?status=draft" class="admin-item" style="text-decoration: none; color: inherit">
                <div class="admin-item-main">
                  <div class="admin-item-title">مراجعة المسودات</div>
                  <div class="admin-item-meta">{{ draftCount }} عمل غير منشور</div>
                </div>
                <span aria-hidden="true">←</span>
              </NuxtLink>
              <NuxtLink to="/admin/chapters" class="admin-item" style="text-decoration: none; color: inherit">
                <div class="admin-item-main">
                  <div class="admin-item-title">تعديل الفصول والمهارات</div>
                  <div class="admin-item-meta">المحتوى، المربعات، والترتيب</div>
                </div>
                <span aria-hidden="true">←</span>
              </NuxtLink>
              <NuxtLink to="/admin/settings" class="admin-item" style="text-decoration: none; color: inherit">
                <div class="admin-item-main">
                  <div class="admin-item-title">نصوص الموقع و SEO</div>
                  <div class="admin-item-meta">الغلاف، النبذة، التواصل، وملف الـ CV</div>
                </div>
                <span aria-hidden="true">←</span>
              </NuxtLink>
            </div>
          </section>

          <section class="admin-card">
            <div class="admin-card-head">
              <h2 class="admin-card-title">ملاحظة</h2>
            </div>
            <p class="admin-card-hint" style="margin-top: 0">
              تغيير رقم مربع فصل أو نوعه يؤثر على رسم اللوحة ومسار الحركة. راجعي
              المعاينة بعد أي تعديل على الفصول.
            </p>
          </section>
        </div>
      </div>
    </template>
  </div>
</template>
