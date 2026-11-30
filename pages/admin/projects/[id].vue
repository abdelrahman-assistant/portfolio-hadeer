<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue'
import type { Brand, Chapter, Project } from '~/types/site'

definePageMeta({ middleware: 'admin', layout: 'admin' })

const client = useSupabaseClient<any>()
const route = useRoute()

const projectId = computed(() => String(route.params.id ?? ''))
const isNew = computed(() => projectId.value === 'new')

useSeoMeta({
  title: computed(() => (isNew.value ? 'عمل جديد' : 'تعديل عمل')),
  robots: 'noindex, nofollow',
})

type ChapterOption = Pick<Chapter, 'id' | 'title' | 'slug' | 'square_number' | 'position'>

const loading = ref(true)
const saving = ref(false)
const uploading = ref(false)
const deleting = ref(false)
const errorMessage = ref('')
const notice = ref<{ type: 'success' | 'error' | 'info'; message: string } | null>(null)
const fieldErrors = ref<Record<string, string>>({})
const confirmDelete = ref(false)

const chapters = ref<ChapterOption[]>([])
const brands = ref<Brand[]>([])

const form = reactive({
  chapter_id: '',
  brand_id: '',
  title: '',
  title_en: '',
  marker: '',
  marker_en: '',
  subtitle: '',
  subtitle_en: '',
  url: '',
  cta_label: '',
  cta_label_en: '',
  cover_image_path: '',
  result_text: '',
  result_text_en: '',
  brand_group: '',
  brand_group_en: '',
  position: 1,
  published: true,
})

const original = ref<Project | null>(null)

const chapterOptions = computed(() =>
  [...chapters.value].sort((a, b) => a.position - b.position),
)

const coverPreview = computed(() => {
  if (!form.cover_image_path) return ''
  return client.storage.from('project-images').getPublicUrl(form.cover_image_path).data.publicUrl
})

const pageTitle = computed(() => {
  if (isNew.value) return 'عمل جديد'
  return original.value?.title || 'تعديل عمل'
})

function friendlySaveError(message: string) {
  const lower = message.toLowerCase()
  if (lower.includes('row-level security') || lower.includes('permission denied')) {
    return 'ليس لديك صلاحية تعديل الأعمال. تأكد من تسجيل الدخول بحساب إداري.'
  }
  if (lower.includes('jwt') || lower.includes('token')) {
    return 'انتهت جلسة الدخول. سجّل الدخول من جديد ثم أعد المحاولة.'
  }
  if (lower.includes('foreign key')) {
    return 'الفصل المختار غير موجود. اختر فصلًا آخر ثم حاول مرة أخرى.'
  }
  return `تعذر الحفظ: ${message}`
}

async function suggestPosition(chapterId: string) {
  if (!chapterId) return
  const { data } = await client
    .from('projects')
    .select('position')
    .eq('chapter_id', chapterId)
    .order('position', { ascending: false })
    .limit(1)
  const current = (data?.[0] as { position?: number } | undefined)?.position ?? 0
  form.position = current + 1
}

async function load() {
  loading.value = true
  errorMessage.value = ''

  const chaptersRes = await client
    .from('chapters')
    .select('id, title, slug, square_number, position')
    .order('position')

  if (chaptersRes.error) {
    errorMessage.value = `تعذر تحميل الفصول: ${chaptersRes.error.message}`
    loading.value = false
    return
  }

  chapters.value = (chaptersRes.data ?? []) as ChapterOption[]

  const brandsRes = await client.from('brands').select('*').order('position')
  if (!brandsRes.error && brandsRes.data) {
    brands.value = brandsRes.data as Brand[]
  }

  if (isNew.value) {
    form.chapter_id = chapterOptions.value[0]?.id ?? ''
    await suggestPosition(form.chapter_id)
    loading.value = false
    return
  }

  const { data, error } = await client
    .from('projects')
    .select('*')
    .eq('id', projectId.value)
    .maybeSingle()

  if (error) {
    errorMessage.value = `تعذر تحميل العمل: ${error.message}`
    loading.value = false
    return
  }

  if (!data) {
    errorMessage.value = 'العمل المطلوب غير موجود أو تم حذفه.'
    loading.value = false
    return
  }

  const project = data as Project
  original.value = project
  Object.assign(form, {
    chapter_id: project.chapter_id,
    brand_id: project.brand_id ?? '',
    title: project.title,
    title_en: project.title_en ?? '',
    marker: project.marker,
    marker_en: project.marker_en ?? '',
    subtitle: project.subtitle,
    subtitle_en: project.subtitle_en ?? '',
    url: project.url,
    cta_label: project.cta_label,
    cta_label_en: project.cta_label_en ?? '',
    cover_image_path: project.cover_image_path,
    result_text: project.result_text,
    result_text_en: project.result_text_en ?? '',
    brand_group: project.brand_group ?? '',
    brand_group_en: project.brand_group_en ?? '',
    position: project.position,
    published: project.published,
  })
  loading.value = false
}

onMounted(load)

async function onChapterChange() {
  if (isNew.value) await suggestPosition(form.chapter_id)
}

async function uploadImage(event: Event) {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0]
  if (!file) return

  notice.value = null
  const validation = validateImageFile(file)
  if (validation) {
    notice.value = { type: 'error', message: validation }
    input.value = ''
    return
  }

  uploading.value = true
  try {
    const extension = file.type === 'image/png' ? 'png' : file.type === 'image/webp' ? 'webp' : 'jpg'
    const chapter = chapters.value.find((row) => row.id === form.chapter_id)
    const folder = chapter?.slug || 'projects'
    const path = `${folder}/${Date.now()}-${Math.random().toString(36).slice(2, 8)}.${extension}`

    const { error } = await client.storage.from('project-images').upload(path, file, {
      cacheControl: '3600',
      contentType: file.type,
      upsert: false,
    })

    if (error) {
      notice.value = { type: 'error', message: `تعذر رفع الصورة: ${error.message}` }
      return
    }

    form.cover_image_path = path
    notice.value = { type: 'success', message: 'تم رفع الصورة. لا تنسي حفظ العمل.' }
  } catch (error) {
    notice.value = {
      type: 'error',
      message: `تعذر رفع الصورة: ${error instanceof Error ? error.message : 'خطأ غير متوقع'}`,
    }
  } finally {
    uploading.value = false
    input.value = ''
  }
}

function removeImage() {
  form.cover_image_path = ''
  notice.value = { type: 'info', message: 'تمت إزالة الصورة من النموذج. احفظي العمل لتثبيت التغيير.' }
}

async function save() {
  if (saving.value || uploading.value) return
  notice.value = null
  fieldErrors.value = {}

  const candidate = {
    chapter_id: form.chapter_id,
    title: form.title,
    title_en: form.title_en,
    marker: form.marker,
    marker_en: form.marker_en,
    subtitle: form.subtitle,
    subtitle_en: form.subtitle_en,
    url: form.url,
    cta_label: form.cta_label,
    cta_label_en: form.cta_label_en,
    cover_image_path: form.cover_image_path,
    result_text: form.result_text,
    result_text_en: form.result_text_en,
    brand_id: form.brand_id ? form.brand_id : null,
    brand_group: form.brand_group.trim() ? form.brand_group.trim() : null,
    brand_group_en: form.brand_group_en.trim() ? form.brand_group_en.trim() : null,
    position: Number(form.position),
    published: form.published,
  }

  const validation = projectSchema.safeParse(candidate)
  if (!validation.success) {
    fieldErrors.value = zodFieldErrors(validation.error)
    notice.value = { type: 'error', message: firstZodMessage(validation.error) }
    return
  }

  saving.value = true
  try {
    const payload = validation.data
    if (isNew.value) {
      const { data, error } = await client
        .from('projects')
        .insert(payload)
        .select('id')
        .single()

      if (error) {
        notice.value = { type: 'error', message: friendlySaveError(error.message) }
        return
      }

      await navigateTo({ path: '/admin/projects', query: { saved: 'created' } }, { replace: true })
      return
    }

    const { error } = await client
      .from('projects')
      .update(payload)
      .eq('id', projectId.value)

    if (error) {
      notice.value = { type: 'error', message: friendlySaveError(error.message) }
      return
    }

    original.value = { ...(original.value as Project), ...payload } as Project
    notice.value = { type: 'success', message: 'تم الحفظ.' }
  } catch (error) {
    notice.value = {
      type: 'error',
      message: friendlySaveError(error instanceof Error ? error.message : 'خطأ غير متوقع'),
    }
  } finally {
    saving.value = false
  }
}

async function removeProject() {
  if (deleting.value) return
  deleting.value = true
  notice.value = null

  if (form.cover_image_path) {
    await client.storage.from('project-images').remove([form.cover_image_path])
  }

  const { error } = await client.from('projects').delete().eq('id', projectId.value)
  deleting.value = false

  if (error) {
    notice.value = { type: 'error', message: `تعذر حذف العمل: ${error.message}` }
    return
  }

  await navigateTo({ path: '/admin/projects', query: { saved: 'deleted' } }, { replace: true })
}
</script>

<template>
  <div>
    <header class="admin-header">
      <div>
        <div class="admin-eyebrow">
          <NuxtLink to="/admin/projects" style="color: inherit; text-decoration: none">الأعمال</NuxtLink>
          <span aria-hidden="true"> / </span>
          {{ isNew ? 'إضافة' : 'تعديل' }}
        </div>
        <h1 class="admin-title">{{ pageTitle }}</h1>
        <p class="admin-subtitle">
          {{ isNew ? 'أضيفي عملًا جديدًا واختاري الفصل والترتيب وحالة النشر.' : 'عدّلي بيانات العمل ثم اضغطي حفظ.' }}
        </p>
      </div>
      <div class="admin-header-actions">
        <NuxtLink to="/admin/projects" class="admin-btn">العودة للأعمال</NuxtLink>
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
      جارٍ تحميل العمل…
    </div>

    <form v-else-if="!errorMessage" class="admin-form-grid" @submit.prevent="save">
      <div class="admin-span-2" style="display: contents">
        <section class="admin-card admin-span-2">
          <div class="admin-card-head">
            <div>
              <h2 class="admin-card-title">البيانات الأساسية</h2>
              <p class="admin-card-hint">العنوان والوصف والرابط الذي يظهر في كارت العمل.</p>
            </div>
          </div>

          <div class="admin-form-grid">
            <div class="admin-field">
              <label for="project-chapter">الفصل</label>
              <select
                id="project-chapter"
                v-model="form.chapter_id"
                :aria-invalid="Boolean(fieldErrors.chapter_id)"
                @change="onChapterChange"
              >
                <option value="" disabled>اختاري الفصل</option>
                <option v-for="chapter in chapterOptions" :key="chapter.id" :value="chapter.id">
                  {{ chapter.title }} — مربع {{ chapter.square_number }}
                </option>
              </select>
              <span v-if="fieldErrors.chapter_id" class="admin-field-error">{{ fieldErrors.chapter_id }}</span>
            </div>

            <div class="admin-field">
              <label for="project-title">العنوان</label>
              <input
                id="project-title"
                v-model="form.title"
                type="text"
                placeholder="مثال: Reels · Posts · Campaigns"
                :aria-invalid="Boolean(fieldErrors.title)"
              >
              <span v-if="fieldErrors.title" class="admin-field-error">{{ fieldErrors.title }}</span>
            </div>

            <div class="admin-field">
              <label for="project-title-en">العنوان (EN)</label>
              <input id="project-title-en" v-model="form.title_en" type="text" dir="ltr">
            </div>

            <div class="admin-field">
              <label for="project-marker">العلامة</label>
              <input
                id="project-marker"
                v-model="form.marker"
                type="text"
                placeholder="مثال: Social · KSA"
                :aria-invalid="Boolean(fieldErrors.marker)"
              >
              <span class="admin-field-hint">سطر صغير فوق عنوان العمل.</span>
              <span v-if="fieldErrors.marker" class="admin-field-error">{{ fieldErrors.marker }}</span>
            </div>

            <div class="admin-field">
              <label for="project-marker-en">العلامة (EN)</label>
              <input id="project-marker-en" v-model="form.marker_en" type="text" dir="ltr">
            </div>

            <div class="admin-field">
              <label for="project-subtitle">الوصف القصير</label>
              <input
                id="project-subtitle"
                v-model="form.subtitle"
                type="text"
                placeholder="مثال: EG · F&B"
                :aria-invalid="Boolean(fieldErrors.subtitle)"
              >
              <span v-if="fieldErrors.subtitle" class="admin-field-error">{{ fieldErrors.subtitle }}</span>
            </div>

            <div class="admin-field">
              <label for="project-subtitle-en">الوصف القصير (EN)</label>
              <input id="project-subtitle-en" v-model="form.subtitle_en" type="text" dir="ltr">
            </div>

            <div class="admin-field">
              <label for="project-url">الرابط <span class="admin-label-note">(اختياري)</span></label>
              <input
                id="project-url"
                v-model="form.url"
                type="url"
                dir="ltr"
                placeholder="https://…"
                :aria-invalid="Boolean(fieldErrors.url)"
              >
              <span v-if="fieldErrors.url" class="admin-field-error">{{ fieldErrors.url }}</span>
            </div>

            <div class="admin-field">
              <label for="project-cta">نص زر الرابط</label>
              <input
                id="project-cta"
                v-model="form.cta_label"
                type="text"
                placeholder="مثال: اقرأ المقال"
                :aria-invalid="Boolean(fieldErrors.cta_label)"
              >
              <span v-if="fieldErrors.cta_label" class="admin-field-error">{{ fieldErrors.cta_label }}</span>
            </div>

            <div class="admin-field">
              <label for="project-cta-en">نص زر الرابط (EN)</label>
              <input id="project-cta-en" v-model="form.cta_label_en" type="text" dir="ltr">
            </div>

            <div class="admin-field admin-span-2">
              <label for="project-result">نص النتيجة <span class="admin-label-note">(اختياري)</span></label>
              <textarea
                id="project-result"
                v-model="form.result_text"
                rows="4"
                placeholder="نتيجة أو تفاصيل مختصرة تظهر داخل كارت العمل…"
                :aria-invalid="Boolean(fieldErrors.result_text)"
              />
              <span v-if="fieldErrors.result_text" class="admin-field-error">{{ fieldErrors.result_text }}</span>
            </div>

            <div class="admin-field admin-span-2">
              <label for="project-result-en">نص النتيجة (EN)</label>
              <textarea
                id="project-result-en"
                v-model="form.result_text_en"
                rows="4"
                dir="ltr"
              />
            </div>

            <div class="admin-field admin-span-2">
              <label for="project-brand">البراند <span class="admin-label-note">(اختياري)</span></label>
              <select
                id="project-brand"
                v-model="form.brand_id"
              >
                <option value="">بدون براند محدد</option>
                <option
                  v-for="brand in brands"
                  :key="brand.id"
                  :value="brand.id"
                >
                  {{ brand.name }}
                </option>
              </select>
              <span class="admin-field-hint">
                اربط العمل ببراند لعرض اللوجو الدائري الخاص به في السلايدر. يمكنك إضافة وإدارة البراندات من قسم البراندات.
              </span>
            </div>
          </div>
        </section>

        <section class="admin-card">
          <div class="admin-card-head">
            <div>
              <h2 class="admin-card-title">صورة الغلاف</h2>
              <p class="admin-card-hint">JPG أو PNG أو WebP، بحد أقصى 2MB.</p>
            </div>
          </div>

          <img v-if="coverPreview" class="admin-cover-preview" :src="coverPreview" :alt="form.title || 'غلاف العمل'">
          <div v-else class="admin-cover-empty">لا توجد صورة غلاف</div>

          <div class="admin-upload-row">
            <input
              type="file"
              accept="image/jpeg,image/png,image/webp"
              :disabled="uploading"
              aria-label="رفع صورة الغلاف"
              @change="uploadImage"
            >
            <button
              v-if="form.cover_image_path"
              class="admin-btn admin-btn-small admin-btn-danger"
              type="button"
              :disabled="uploading"
              @click="removeImage"
            >
              إزالة الصورة
            </button>
            <span v-if="uploading" class="admin-loading" style="padding: 0">
              <span class="admin-spinner" />
              جارٍ الرفع…
            </span>
          </div>
        </section>

        <section class="admin-card">
          <div class="admin-card-head">
            <div>
              <h2 class="admin-card-title">النشر والترتيب</h2>
              <p class="admin-card-hint">الأعمال غير المنشورة لا تظهر على الموقع العام.</p>
            </div>
          </div>

          <div class="admin-row-2">
            <div class="admin-field">
              <label for="project-position">الترتيب داخل الفصل</label>
              <input
                id="project-position"
                v-model.number="form.position"
                type="number"
                min="0"
                step="1"
                :aria-invalid="Boolean(fieldErrors.position)"
              >
              <span class="admin-field-hint">الأرقام الأصغر تظهر أولًا.</span>
              <span v-if="fieldErrors.position" class="admin-field-error">{{ fieldErrors.position }}</span>
            </div>

            <label class="admin-check" for="project-published">
              <input id="project-published" v-model="form.published" type="checkbox">
              منشور على الموقع
            </label>
          </div>
        </section>
      </div>

      <div class="admin-span-2 admin-form-actions">
        <button class="admin-btn admin-btn-primary" type="submit" :disabled="saving || uploading">
          <span v-if="saving" class="admin-spinner" />
          {{ saving ? 'جارٍ الحفظ…' : 'حفظ العمل' }}
        </button>
        <NuxtLink to="/admin/projects" class="admin-btn">إلغاء</NuxtLink>

        <span class="admin-spacer" />

        <template v-if="!isNew">
          <template v-if="confirmDelete">
            <span class="admin-inline-confirm">
              حذف العمل نهائيًا؟
              <button
                class="admin-btn admin-btn-small admin-btn-danger"
                type="button"
                :disabled="deleting"
                @click="removeProject"
              >
                {{ deleting ? 'جارٍ الحذف…' : 'نعم، احذف' }}
              </button>
              <button class="admin-btn admin-btn-small admin-btn-ghost" type="button" @click="confirmDelete = false">
                إلغاء
              </button>
            </span>
          </template>
          <button v-else class="admin-btn admin-btn-danger" type="button" @click="confirmDelete = true">
            حذف العمل
          </button>
        </template>
      </div>
    </form>
  </div>
</template>
