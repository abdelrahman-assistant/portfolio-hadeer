<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue'
import type { Chapter, ChapterKind, Project, Skill } from '~/types/site'

definePageMeta({ middleware: 'admin', layout: 'admin' })

useSeoMeta({
  title: 'الفصول والمهارات',
  robots: 'noindex, nofollow',
})

const client = useSupabaseClient<any>()

type ProjectRef = Pick<Project, 'id' | 'chapter_id'>

const loading = ref(true)
const savingChapter = ref(false)
const busy = ref('')
const errorMessage = ref('')
const notice = ref<{ type: 'success' | 'error' | 'info'; message: string } | null>(null)
const fieldErrors = ref<Record<string, string>>({})

const chapters = ref<Chapter[]>([])
const skills = ref<Skill[]>([])
const projectRefs = ref<ProjectRef[]>([])

const editingId = ref('')
const chapterForm = reactive({
  title: '',
  title_en: '',
  badge_text: '',
  badge_text_en: '',
  kind: 'normal' as ChapterKind,
  square_number: 1,
  target_square: '' as string | number,
  story_html: '',
  story_html_en: '',
  next_html: '',
  next_html_en: '',
  published: true,
})

const skillDraft = reactive({ name: '', name_en: '', description: '', description_en: '' })
const skillErrors = ref<Record<string, string>>({})
const addingSkill = ref(false)
const editingSkillId = ref('')
const editingSkillDraft = reactive({ name: '', name_en: '', description: '', description_en: '' })
const savingSkill = ref(false)
const confirmSkillDelete = ref('')

const kindLabels: Record<ChapterKind, string> = {
  ladder: 'سُلَّم',
  snake: 'تعبان',
  normal: 'عادي',
  end: 'نهاية',
}

function friendlyError(message: string) {
  const lower = message.toLowerCase()
  if (lower.includes('duplicate key') || lower.includes('chapters_square_number_key')) {
    return 'رقم المربع مستخدم بالفعل في فصل آخر.'
  }
  if (lower.includes('row-level security') || lower.includes('permission denied')) {
    return 'ليس لديك صلاحية تعديل الفصول. تأكد من تسجيل الدخول بحساب إداري.'
  }
  if (lower.includes('chapters_target_not_self')) {
    return 'مربع الوصول لا يمكن أن يساوي مربع البداية.'
  }
  return message
}

async function load() {
  loading.value = true
  errorMessage.value = ''

  const [chaptersRes, skillsRes, projectsRes] = await Promise.all([
    client.from('chapters').select('*').order('position'),
    client.from('skills').select('*').order('position'),
    client.from('projects').select('id, chapter_id'),
  ])

  const failed = [chaptersRes, skillsRes, projectsRes].find((result) => result.error)
  if (failed?.error) {
    errorMessage.value = `تعذر تحميل الفصول: ${failed.error.message}`
    loading.value = false
    return
  }

  chapters.value = (chaptersRes.data ?? []) as Chapter[]
  skills.value = (skillsRes.data ?? []) as Skill[]
  projectRefs.value = (projectsRes.data ?? []) as ProjectRef[]
  loading.value = false
}

onMounted(load)

const orderedChapters = computed(() => [...chapters.value].sort((a, b) => a.position - b.position))
const editingChapter = computed(() => chapters.value.find((chapter) => chapter.id === editingId.value) ?? null)

const chapterSkills = computed(() =>
  skills.value
    .filter((skill) => skill.chapter_id === editingId.value)
    .sort((a, b) => a.position - b.position || a.name.localeCompare(b.name, 'ar')),
)

function skillCount(chapterId: string) {
  return skills.value.filter((skill) => skill.chapter_id === chapterId).length
}

function projectCount(chapterId: string) {
  return projectRefs.value.filter((project) => project.chapter_id === chapterId).length
}

function startEdit(chapter: Chapter) {
  editingId.value = chapter.id
  fieldErrors.value = {}
  notice.value = null
  skillErrors.value = {}
  editingSkillId.value = ''
  confirmSkillDelete.value = ''
  skillDraft.name = ''
  skillDraft.name_en = ''
  skillDraft.description = ''
  skillDraft.description_en = ''
  Object.assign(chapterForm, {
    title: chapter.title,
    title_en: chapter.title_en ?? '',
    badge_text: chapter.badge_text,
    badge_text_en: chapter.badge_text_en ?? '',
    kind: chapter.kind,
    square_number: chapter.square_number,
    target_square: chapter.target_square ?? '',
    story_html: chapter.story_html,
    story_html_en: chapter.story_html_en ?? '',
    next_html: chapter.next_html,
    next_html_en: chapter.next_html_en ?? '',
    published: chapter.published,
  })
}

function cancelEdit() {
  editingId.value = ''
  fieldErrors.value = {}
  editingSkillId.value = ''
  confirmSkillDelete.value = ''
}

function validateConflicts(data: {
  square_number: number
  target_square: number | null
  kind: string
}) {
  const others = chapters.value.filter((chapter) => chapter.id !== editingId.value)
  const squareConflict = others.find((chapter) => chapter.square_number === data.square_number)

  if (squareConflict) {
    fieldErrors.value.square_number = `رقم المربع مستخدم بالفعل في فصل «${squareConflict.title}».`
    return 'رقم المربع مستخدم بالفعل في فصل آخر. اختاري مربعًا فارغًا.'
  }

  if ((data.kind === 'ladder' || data.kind === 'snake') && data.target_square === null) {
    fieldErrors.value.target_square = 'أدخلي مربع الوصول للسلّم أو التعبان.'
    return 'مربع الوصول مطلوب لفصول السلم والتعبان.'
  }

  if (data.target_square !== null) {
    const startConflict = others.find((chapter) => chapter.square_number === data.target_square)
    if (startConflict) {
      fieldErrors.value.target_square = `مربع الوصول يتعارض مع مربع بداية فصل «${startConflict.title}».`
      return 'مربع الوصول يتعارض مع مربع بداية فصل آخر.'
    }

    const targetConflict = others.find((chapter) => chapter.target_square === data.target_square)
    if (targetConflict) {
      fieldErrors.value.target_square = `مربع الوصول مستخدم بالفعل في فصل «${targetConflict.title}».`
      return 'مربع الوصول مستخدم بالفعل في فصل آخر.'
    }
  }

  fieldErrors.value = {}
  return ''
}

async function saveChapter() {
  if (!editingChapter.value || savingChapter.value) return
  notice.value = null
  fieldErrors.value = {}

  const validation = chapterSchema.safeParse({
    title: chapterForm.title,
    title_en: chapterForm.title_en,
    badge_text: chapterForm.badge_text,
    badge_text_en: chapterForm.badge_text_en,
    story_html: chapterForm.story_html,
    story_html_en: chapterForm.story_html_en,
    next_html: chapterForm.next_html,
    next_html_en: chapterForm.next_html_en,
    kind: chapterForm.kind,
    square_number: chapterForm.square_number,
    target_square: chapterForm.target_square,
  })

  if (!validation.success) {
    fieldErrors.value = zodFieldErrors(validation.error)
    notice.value = { type: 'error', message: firstZodMessage(validation.error) }
    return
  }

  const conflict = validateConflicts(validation.data)
  if (conflict) {
    notice.value = { type: 'error', message: conflict }
    return
  }

  savingChapter.value = true
  try {
    const { error } = await client
      .from('chapters')
      .update({
        title: validation.data.title,
        title_en: validation.data.title_en,
        badge_text: validation.data.badge_text,
        badge_text_en: validation.data.badge_text_en,
        story_html: validation.data.story_html,
        story_html_en: validation.data.story_html_en,
        next_html: validation.data.next_html,
        next_html_en: validation.data.next_html_en,
        kind: validation.data.kind,
        square_number: validation.data.square_number,
        target_square: validation.data.target_square,
        published: chapterForm.published,
      })
      .eq('id', editingId.value)

    if (error) {
      notice.value = { type: 'error', message: `تعذر حفظ الفصل: ${friendlyError(error.message)}` }
      return
    }

    await load()
    const updated = chapters.value.find((chapter) => chapter.id === editingId.value)
    if (updated) {
      Object.assign(chapterForm, {
        title: updated.title,
        title_en: updated.title_en ?? '',
        badge_text: updated.badge_text,
        badge_text_en: updated.badge_text_en ?? '',
        kind: updated.kind,
        square_number: updated.square_number,
        target_square: updated.target_square ?? '',
        story_html: updated.story_html,
        story_html_en: updated.story_html_en ?? '',
        next_html: updated.next_html,
        next_html_en: updated.next_html_en ?? '',
        published: updated.published,
      })
    }
    notice.value = { type: 'success', message: 'تم الحفظ.' }
  } catch (error) {
    notice.value = {
      type: 'error',
      message: `تعذر حفظ الفصل: ${error instanceof Error ? error.message : 'خطأ غير متوقع'}`,
    }
  } finally {
    savingChapter.value = false
  }
}

async function toggleChapterPublished(chapter: Chapter) {
  busy.value = chapter.id
  notice.value = null
  const next = !chapter.published
  chapter.published = next

  const { error } = await client.from('chapters').update({ published: next }).eq('id', chapter.id)
  busy.value = ''

  if (error) {
    chapter.published = !next
    if (editingId.value === chapter.id) chapterForm.published = !next
    notice.value = { type: 'error', message: `تعذر تغيير حالة النشر: ${friendlyError(error.message)}` }
    return
  }

  if (editingId.value === chapter.id) chapterForm.published = next
  notice.value = {
    type: 'success',
    message: next ? 'تم نشر الفصل وأصبح ظاهرًا على الموقع.' : 'تم تحويل الفصل إلى مسودة وإخفاؤه من الموقع.',
  }
}

async function moveChapter(chapter: Chapter, direction: -1 | 1) {
  const ordered = orderedChapters.value
  const index = ordered.findIndex((row) => row.id === chapter.id)
  const target = index + direction
  if (index < 0 || target < 0 || target >= ordered.length) return

  busy.value = chapter.id
  notice.value = null

  const reordered = [...ordered]
  const [moved] = reordered.splice(index, 1)
  reordered.splice(target, 0, moved!)

  const results = await Promise.all(
    reordered.map((row, idx) => client.from('chapters').update({ position: idx + 1 }).eq('id', row.id)),
  )
  const failed = results.find((result) => result.error)
  busy.value = ''

  if (failed?.error) {
    notice.value = { type: 'error', message: `تعذر حفظ الترتيب: ${failed.error.message}` }
    await load()
    return
  }

  await load()
  notice.value = { type: 'success', message: 'تم حفظ ترتيب الفصول.' }
}

function chapterDisabled(chapter: Chapter, direction: -1 | 1) {
  const ordered = orderedChapters.value
  const index = ordered.findIndex((row) => row.id === chapter.id)
  return busy.value === chapter.id || index + direction < 0 || index + direction >= ordered.length
}

async function addSkill() {
  if (!editingChapter.value || addingSkill.value) return
  skillErrors.value = {}

  const validation = skillSchema.safeParse({
    name: skillDraft.name,
    name_en: skillDraft.name_en,
    description: skillDraft.description,
    description_en: skillDraft.description_en,
  })

  if (!validation.success) {
    skillErrors.value = zodFieldErrors(validation.error)
    notice.value = { type: 'error', message: firstZodMessage(validation.error) }
    return
  }

  addingSkill.value = true
  const maxPosition = chapterSkills.value.reduce((max, skill) => Math.max(max, skill.position), 0)

  const { error } = await client.from('skills').insert({
    chapter_id: editingChapter.value.id,
    name: validation.data.name,
    name_en: validation.data.name_en,
    description: validation.data.description,
    description_en: validation.data.description_en,
    position: maxPosition + 1,
  })

  addingSkill.value = false

  if (error) {
    notice.value = { type: 'error', message: `تعذر إضافة المهارة: ${error.message}` }
    return
  }

  skillDraft.name = ''
  skillDraft.name_en = ''
  skillDraft.description = ''
  skillDraft.description_en = ''
  await load()
  notice.value = { type: 'success', message: 'تمت إضافة المهارة.' }
}

function startSkillEdit(skill: Skill) {
  editingSkillId.value = skill.id
  editingSkillDraft.name = skill.name
  editingSkillDraft.name_en = skill.name_en ?? ''
  editingSkillDraft.description = skill.description
  editingSkillDraft.description_en = skill.description_en ?? ''
  confirmSkillDelete.value = ''
  skillErrors.value = {}
}

function cancelSkillEdit() {
  editingSkillId.value = ''
  skillErrors.value = {}
}

async function saveSkill(skill: Skill) {
  if (savingSkill.value) return
  skillErrors.value = {}

  const validation = skillSchema.safeParse({
    name: editingSkillDraft.name,
    name_en: editingSkillDraft.name_en,
    description: editingSkillDraft.description,
    description_en: editingSkillDraft.description_en,
  })

  if (!validation.success) {
    skillErrors.value = zodFieldErrors(validation.error)
    notice.value = { type: 'error', message: firstZodMessage(validation.error) }
    return
  }

  savingSkill.value = true
  const { error } = await client
    .from('skills')
    .update({
      name: validation.data.name,
      name_en: validation.data.name_en,
      description: validation.data.description,
      description_en: validation.data.description_en,
    })
    .eq('id', skill.id)
  savingSkill.value = false

  if (error) {
    notice.value = { type: 'error', message: `تعذر حفظ المهارة: ${error.message}` }
    return
  }

  editingSkillId.value = ''
  await load()
  notice.value = { type: 'success', message: 'تم الحفظ.' }
}

async function deleteSkill(skill: Skill) {
  busy.value = skill.id
  notice.value = null
  const { error } = await client.from('skills').delete().eq('id', skill.id)
  busy.value = ''
  confirmSkillDelete.value = ''

  if (error) {
    notice.value = { type: 'error', message: `تعذر حذف المهارة: ${error.message}` }
    return
  }

  await load()
  notice.value = { type: 'success', message: 'تم حذف المهارة.' }
}

async function moveSkill(skill: Skill, direction: -1 | 1) {
  const siblings = chapterSkills.value
  const index = siblings.findIndex((row) => row.id === skill.id)
  const target = index + direction
  if (index < 0 || target < 0 || target >= siblings.length) return

  busy.value = skill.id
  notice.value = null

  const reordered = [...siblings]
  const [moved] = reordered.splice(index, 1)
  reordered.splice(target, 0, moved!)

  const results = await Promise.all(
    reordered.map((row, idx) => client.from('skills').update({ position: idx + 1 }).eq('id', row.id)),
  )
  const failed = results.find((result) => result.error)
  busy.value = ''

  if (failed?.error) {
    notice.value = { type: 'error', message: `تعذر حفظ ترتيب المهارات: ${failed.error.message}` }
    await load()
    return
  }

  await load()
  notice.value = { type: 'success', message: 'تم حفظ ترتيب المهارات.' }
}

function skillDisabled(skill: Skill, direction: -1 | 1) {
  const siblings = chapterSkills.value
  const index = siblings.findIndex((row) => row.id === skill.id)
  return busy.value === skill.id || index + direction < 0 || index + direction >= siblings.length
}
</script>

<template>
  <div>
    <header class="admin-header">
      <div>
        <div class="admin-eyebrow">المحتوى الأساسي</div>
        <h1 class="admin-title">الفصول والمهارات</h1>
        <p class="admin-subtitle">
          عدّلي نصوص الفصل ومربعه ونوعه، ورتّبي الفصول والمهارات. رقم المربع يتحكم
          في مكان الفصل على لوحة الرحلة.
        </p>
      </div>
      <div class="admin-header-actions">
        <NuxtLink to="/" target="_blank" class="admin-btn">معاينة اللوحة ↗</NuxtLink>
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

    <div v-if="loading" class="admin-loading">
      <span class="admin-spinner" />
      جارٍ تحميل الفصول…
    </div>

    <div v-else class="admin-split">
      <section>
        <div class="admin-card-head" style="margin-bottom: 12px">
          <div>
            <h2 class="admin-card-title">الفصول</h2>
            <p class="admin-card-hint">{{ orderedChapters.length }} فصول مرتبطة باللوحة.</p>
          </div>
        </div>

        <article
          v-for="chapter in orderedChapters"
          :key="chapter.id"
          class="admin-chapter-card"
          :class="{ 'is-editing': chapter.id === editingId }"
        >
          <div class="admin-chapter-top">
            <span class="admin-square">{{ chapter.square_number }}</span>

            <div class="admin-chapter-copy">
              <div class="admin-chapter-title">
                {{ chapter.title }}
                <span class="admin-badge" :class="chapter.published ? 'is-published' : 'is-draft'">
                  {{ chapter.published ? 'منشور' : 'مسودة' }}
                </span>
                <span class="admin-badge" :class="`is-${chapter.kind}`">{{ kindLabels[chapter.kind] }}</span>
              </div>
              <div class="admin-chapter-meta">
                {{ chapter.slug }}
                · الترتيب {{ chapter.position }}
                <template v-if="chapter.target_square"> · الوصول {{ chapter.target_square }}</template>
                · {{ projectCount(chapter.id) }} أعمال
                · {{ skillCount(chapter.id) }} مهارات
              </div>
            </div>
          </div>

          <div class="admin-chapter-actions">
            <button
              class="admin-btn admin-btn-small admin-btn-ghost admin-icon-btn"
              type="button"
              aria-label="تحريك الفصل لأعلى"
              :disabled="chapterDisabled(chapter, -1)"
              @click="moveChapter(chapter, -1)"
            >
              ↑
            </button>
            <button
              class="admin-btn admin-btn-small admin-btn-ghost admin-icon-btn"
              type="button"
              aria-label="تحريك الفصل لأسفل"
              :disabled="chapterDisabled(chapter, 1)"
              @click="moveChapter(chapter, 1)"
            >
              ↓
            </button>
            <button
              class="admin-btn admin-btn-small admin-btn-gold"
              type="button"
              @click="startEdit(chapter)"
            >
              تعديل الفصل
            </button>
            <button
              class="admin-btn admin-btn-small"
              type="button"
              :disabled="busy === chapter.id"
              @click="toggleChapterPublished(chapter)"
            >
              {{ chapter.published ? 'تحويل لمسودة' : 'نشر' }}
            </button>
            <NuxtLink
              :to="`/admin/projects?chapter=${chapter.id}`"
              class="admin-btn admin-btn-small admin-btn-ghost"
            >
              أعمال الفصل
            </NuxtLink>
          </div>
        </article>

        <div v-if="!orderedChapters.length" class="admin-empty">
          <strong>لا توجد فصول</strong>
          تأكدي من تنفيذ ملف الـ seed على قاعدة البيانات.
        </div>
      </section>

      <aside class="admin-split-side">
        <div v-if="!editingChapter" class="admin-card">
          <div class="admin-empty" style="border: 0; padding: 30px 10px">
            <strong>اختاري فصلًا للتعديل</strong>
            اضغطي «تعديل الفصل» من القائمة لعرض النصوص والمربعات والمهارات.
          </div>
        </div>

        <div v-else class="admin-card">
          <div class="admin-card-head">
            <div>
              <h2 class="admin-card-title">تعديل: {{ editingChapter.title }}</h2>
              <p class="admin-card-hint">
                المربع الحالي {{ editingChapter.square_number }} · {{ kindLabels[editingChapter.kind] }}
              </p>
            </div>
            <button class="admin-btn admin-btn-small admin-btn-ghost" type="button" @click="cancelEdit">
              إغلاق
            </button>
          </div>

          <form class="admin-form-grid" @submit.prevent="saveChapter">
            <div class="admin-field admin-span-2">
              <label for="chapter-title">عنوان الفصل</label>
              <input
                id="chapter-title"
                v-model="chapterForm.title"
                type="text"
                :aria-invalid="Boolean(fieldErrors.title)"
              >
              <span v-if="fieldErrors.title" class="admin-field-error">{{ fieldErrors.title }}</span>
            </div>

            <div class="admin-field admin-span-2">
              <label for="chapter-title-en">عنوان الفصل (EN)</label>
              <input id="chapter-title-en" v-model="chapterForm.title_en" type="text" dir="ltr">
            </div>

            <div class="admin-field admin-span-2">
              <label for="chapter-badge">نص الشارة</label>
              <input
                id="chapter-badge"
                v-model="chapterForm.badge_text"
                type="text"
                placeholder="مثال: ↑ سُلَّم · نقلة إيجابية"
                :aria-invalid="Boolean(fieldErrors.badge_text)"
              >
              <span v-if="fieldErrors.badge_text" class="admin-field-error">{{ fieldErrors.badge_text }}</span>
            </div>

            <div class="admin-field admin-span-2">
              <label for="chapter-badge-en">نص الشارة (EN)</label>
              <input id="chapter-badge-en" v-model="chapterForm.badge_text_en" type="text" dir="ltr">
            </div>

            <div class="admin-field">
              <label for="chapter-kind">نوع المربع</label>
              <select
                id="chapter-kind"
                v-model="chapterForm.kind"
                :aria-invalid="Boolean(fieldErrors.kind)"
              >
                <option value="normal">عادي</option>
                <option value="ladder">سُلَّم</option>
                <option value="snake">تعبان</option>
                <option value="end">نهاية</option>
              </select>
              <span v-if="fieldErrors.kind" class="admin-field-error">{{ fieldErrors.kind }}</span>
            </div>

            <div class="admin-field">
              <label for="chapter-square">رقم مربع البداية</label>
              <input
                id="chapter-square"
                v-model.number="chapterForm.square_number"
                type="number"
                min="1"
                max="100"
                :aria-invalid="Boolean(fieldErrors.square_number)"
              >
              <span class="admin-field-hint">من 1 إلى 100، ولا يمكن تكراره.</span>
              <span v-if="fieldErrors.square_number" class="admin-field-error">{{ fieldErrors.square_number }}</span>
            </div>

            <div class="admin-field admin-span-2">
              <label for="chapter-target">
                مربع الوصول
                <span class="admin-label-note">(مطلوب للسلم والتعبان)</span>
              </label>
              <input
                id="chapter-target"
                v-model="chapterForm.target_square"
                type="number"
                min="1"
                max="100"
                placeholder="اتركيه فارغًا للفصول العادية"
                :aria-invalid="Boolean(fieldErrors.target_square)"
              >
              <span class="admin-field-hint">
                المربع الذي ينتهي عنده السلم أو التعبان. لا يمكن أن يتعارض مع بداية فصل آخر.
              </span>
              <span v-if="fieldErrors.target_square" class="admin-field-error">{{ fieldErrors.target_square }}</span>
            </div>

            <div class="admin-field admin-span-2">
              <label for="chapter-story">قصة الفصل (HTML)</label>
              <textarea
                id="chapter-story"
                v-model="chapterForm.story_html"
                rows="9"
                dir="auto"
                placeholder="<p>…</p>"
              />
              <span class="admin-field-hint">يدعم وسوم HTML البسيطة مثل &lt;p&gt; و&lt;strong&gt;.</span>
            </div>

            <div class="admin-field admin-span-2">
              <label for="chapter-story-en">قصة الفصل (EN · HTML)</label>
              <textarea
                id="chapter-story-en"
                v-model="chapterForm.story_html_en"
                rows="9"
                dir="ltr"
                placeholder="<p>…</p>"
              />
            </div>

            <div class="admin-field admin-span-2">
              <label for="chapter-next">نص «النقلة الجاية» (HTML)</label>
              <textarea
                id="chapter-next"
                v-model="chapterForm.next_html"
                rows="5"
                dir="auto"
                placeholder="<div class=&quot;footnote&quot;>…</div>"
              />
            </div>

            <div class="admin-field admin-span-2">
              <label for="chapter-next-en">نص «النقلة الجاية» (EN · HTML)</label>
              <textarea
                id="chapter-next-en"
                v-model="chapterForm.next_html_en"
                rows="5"
                dir="ltr"
              />
            </div>

            <label class="admin-check admin-span-2" for="chapter-published">
              <input id="chapter-published" v-model="chapterForm.published" type="checkbox">
              الفصل منشور على الموقع
            </label>

            <div class="admin-form-actions admin-span-2">
              <button class="admin-btn admin-btn-primary" type="submit" :disabled="savingChapter">
                <span v-if="savingChapter" class="admin-spinner" />
                {{ savingChapter ? 'جارٍ الحفظ…' : 'حفظ الفصل' }}
              </button>
              <button class="admin-btn" type="button" @click="cancelEdit">إلغاء</button>
            </div>
          </form>

          <section class="admin-subcard">
            <div class="admin-subcard-title">
              <span>المهارات ({{ chapterSkills.length }})</span>
            </div>

            <div v-if="!chapterSkills.length" class="admin-empty" style="padding: 18px 10px; font-size: 11.5px">
              لا توجد مهارات لهذا الفصل بعد.
            </div>

            <div v-for="skill in chapterSkills" :key="skill.id" class="admin-skill">
              <template v-if="editingSkillId === skill.id">
                <div class="admin-skill-copy">
                  <div class="admin-field" style="margin-bottom: 7px">
                    <input
                      v-model="editingSkillDraft.name"
                      type="text"
                      aria-label="اسم المهارة"
                      :aria-invalid="Boolean(skillErrors.name)"
                    >
                    <span v-if="skillErrors.name" class="admin-field-error">{{ skillErrors.name }}</span>
                  </div>
                  <div class="admin-field" style="margin-bottom: 7px">
                    <input
                      v-model="editingSkillDraft.name_en"
                      type="text"
                      dir="ltr"
                      aria-label="اسم المهارة (EN)"
                    >
                  </div>
                  <div class="admin-field">
                    <textarea
                      v-model="editingSkillDraft.description"
                      rows="2"
                      aria-label="وصف المهارة"
                      :aria-invalid="Boolean(skillErrors.description)"
                    />
                    <span v-if="skillErrors.description" class="admin-field-error">{{ skillErrors.description }}</span>
                  </div>
                  <div class="admin-field">
                    <textarea
                      v-model="editingSkillDraft.description_en"
                      rows="2"
                      dir="ltr"
                      aria-label="وصف المهارة (EN)"
                    />
                  </div>
                  <div class="admin-skill-actions" style="margin-top: 8px">
                    <button
                      class="admin-btn admin-btn-small admin-btn-primary"
                      type="button"
                      :disabled="savingSkill"
                      @click="saveSkill(skill)"
                    >
                      {{ savingSkill ? 'جارٍ الحفظ…' : 'حفظ' }}
                    </button>
                    <button class="admin-btn admin-btn-small admin-btn-ghost" type="button" @click="cancelSkillEdit">
                      إلغاء
                    </button>
                  </div>
                </div>
              </template>

              <template v-else>
                <span class="admin-square" style="width: 28px; height: 28px; flex-basis: 28px; font-size: 10px">
                  {{ skill.position }}
                </span>
                <div class="admin-skill-copy">
                  <div class="admin-skill-name">{{ skill.name }}</div>
                  <div class="admin-skill-desc">{{ skill.description }}</div>
                </div>
                <div class="admin-skill-actions">
                  <button
                    class="admin-btn admin-btn-small admin-btn-ghost admin-icon-btn"
                    type="button"
                    aria-label="تحريك المهارة لأعلى"
                    :disabled="skillDisabled(skill, -1)"
                    @click="moveSkill(skill, -1)"
                  >
                    ↑
                  </button>
                  <button
                    class="admin-btn admin-btn-small admin-btn-ghost admin-icon-btn"
                    type="button"
                    aria-label="تحريك المهارة لأسفل"
                    :disabled="skillDisabled(skill, 1)"
                    @click="moveSkill(skill, 1)"
                  >
                    ↓
                  </button>
                  <button class="admin-btn admin-btn-small" type="button" @click="startSkillEdit(skill)">
                    تعديل
                  </button>
                  <template v-if="confirmSkillDelete === skill.id">
                    <button
                      class="admin-btn admin-btn-small admin-btn-danger"
                      type="button"
                      :disabled="busy === skill.id"
                      @click="deleteSkill(skill)"
                    >
                      تأكيد الحذف
                    </button>
                    <button
                      class="admin-btn admin-btn-small admin-btn-ghost"
                      type="button"
                      @click="confirmSkillDelete = ''"
                    >
                      إلغاء
                    </button>
                  </template>
                  <button
                    v-else
                    class="admin-btn admin-btn-small admin-btn-danger"
                    type="button"
                    @click="confirmSkillDelete = skill.id"
                  >
                    حذف
                  </button>
                </div>
              </template>
            </div>

            <form class="admin-skill-form" @submit.prevent="addSkill">
              <div class="admin-field">
                <label for="new-skill-name">إضافة مهارة جديدة</label>
                <input
                  id="new-skill-name"
                  v-model="skillDraft.name"
                  type="text"
                  placeholder="اسم المهارة"
                  :aria-invalid="Boolean(skillErrors.name)"
                >
                <span v-if="skillErrors.name" class="admin-field-error">{{ skillErrors.name }}</span>
              </div>
              <div class="admin-field">
                <label for="new-skill-name-en">اسم المهارة (EN)</label>
                <input
                  id="new-skill-name-en"
                  v-model="skillDraft.name_en"
                  type="text"
                  dir="ltr"
                  placeholder="Skill name"
                >
              </div>
              <div class="admin-field">
                <textarea
                  v-model="skillDraft.description"
                  rows="2"
                  placeholder="وصف مختصر للمهارة"
                  aria-label="وصف المهارة الجديدة"
                  :aria-invalid="Boolean(skillErrors.description)"
                />
                <span v-if="skillErrors.description" class="admin-field-error">{{ skillErrors.description }}</span>
              </div>
              <div class="admin-field">
                <label for="new-skill-desc-en">وصف المهارة (EN)</label>
                <textarea
                  id="new-skill-desc-en"
                  v-model="skillDraft.description_en"
                  rows="2"
                  dir="ltr"
                  placeholder="Short description"
                />
              </div>
              <div>
                <button class="admin-btn admin-btn-small admin-btn-gold" type="submit" :disabled="addingSkill">
                  {{ addingSkill ? 'جارٍ الإضافة…' : '+ إضافة المهارة' }}
                </button>
              </div>
            </form>
          </section>
        </div>
      </aside>
    </div>
  </div>
</template>
