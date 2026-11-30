<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue'

definePageMeta({ middleware: 'admin', layout: 'admin' })

useSeoMeta({
  title: 'إعدادات الموقع',
  robots: 'noindex, nofollow',
})

const client = useSupabaseClient<any>()

const loading = ref(true)
const saving = ref(false)
const uploadingCv = ref(false)
const uploadingProfile = ref(false)
const errorMessage = ref('')
const notice = ref<{ type: 'success' | 'error' | 'info'; message: string } | null>(null)
const search = ref('')
const cvInput = ref<HTMLInputElement | null>(null)
const profileInput = ref<HTMLInputElement | null>(null)

const values = reactive<Record<string, string>>({})
const original = reactive<Record<string, string>>({})

const profileImageUrl = computed(() => {
  const path = values.profile_image_path?.trim()
  if (!path) return ''
  if (/^https?:\/\//i.test(path)) return path
  return client.storage.from('project-images').getPublicUrl(path).data.publicUrl
})

const labels: Record<string, string> = {
  profile_image_path: 'صورة الصفحة الأولى (المسار في التخزين)',
  seo_title: 'عنوان الصفحة في البحث',
  seo_description: 'وصف الصفحة في البحث',
  og_title: 'عنوان المشاركة الاجتماعية',
  og_description: 'وصف المشاركة الاجتماعية',
  loader_text: 'نص شاشة التحميل',
  cover_pre: 'كلمة ما قبل العنوان',
  cover_line1: 'السطر الأول من العنوان',
  cover_line2: 'السطر الثاني من العنوان',
  cover_line3: 'السطر الثالث من العنوان',
  cover_lede_1: 'الفقرة الأولى في الغلاف',
  cover_lede_2: 'الفقرة الثانية في الغلاف',
  cover_cta: 'زر بدء الرحلة',
  about_heading: 'عنوان النبذة',
  about_body_html: 'نص النبذة (HTML)',
  about_cv_label: 'نص زر تحميل الـ CV',
  cv_url: 'رابط السيرة الذاتية',
  id_monogram: 'الحروف المختصرة',
  id_name: 'الاسم',
  id_role_html: 'المسمى الوظيفي (HTML)',
  id_meta_1: 'بيان تعريفي أول',
  id_meta_2: 'بيان تعريفي ثانٍ',
  id_tag_1: 'الوسم الأول',
  id_tag_2: 'الوسم الثاني',
  board_hint_label: 'تسمية تلميح اللوحة',
  board_hint_title: 'عنوان تلميح اللوحة',
  board_hint_sub_html: 'وصف تلميح اللوحة (HTML)',
  board_start_label: 'تسمية مربع البداية',
  board_labels: 'أسماء الفصول على اللوحة (JSON)',
  board_extra_squares: 'مربعات إضافية (JSON)',
  board_decor_snakes: 'ثعابين زخرفية (JSON)',
  kind_ladder: 'تسمية مربع السُّلَّم',
  kind_snake: 'تسمية مربع التعبان',
  kind_normal: 'تسمية المربع العادي',
  kind_end: 'تسمية مربع النهاية',
  tooltip_prefix: 'بادئة تلميح المربع',
  nav_prev_label: 'زر السابق',
  nav_next_label: 'زر التالي',
  tab_story: 'تبويب القصة',
  tab_skills: 'تبويب المهارات',
  tab_next: 'تبويب النقلة الجاية',
  tab_work: 'تبويب الأعمال',
  skills_slide: 'بيانات شريحة مهاراتي (JSON)',
  beyond_slide: 'بيانات شريحة ما بعد المنشور (JSON)',
  showcase_prev_label: 'سهم السابق في المعرض',
  showcase_next_label: 'سهم التالي في المعرض',
  brand_section_label: 'تسمية قسم البراندات',
  skills_title_news: 'عنوان مهارات فصل الأخبار',
  skills_title_seo: 'عنوان مهارات فصل SEO',
  skills_title_website: 'عنوان مهارات فصل المواقع',
  skills_title_social: 'عنوان مهارات فصل السوشيال',
  track_prefix: 'بادئة شريط التقدم',
  back_label: 'زر الرجوع',
  final_heading_html: 'عنوان الختام (HTML)',
  final_body_html: 'نص الختام (HTML)',
  final_question: 'سؤال الختام',
  final_cta: 'زر الختام',
  email: 'البريد الإلكتروني',
  whatsapp: 'رقم أو رابط واتساب',
  linkedin: 'رابط لينكد إن',
  contact_whatsapp_label: 'تسمية التواصل عبر واتساب',
  contact_linkedin_label: 'تسمية التواصل عبر لينكد إن',
  portfolio_slide: 'بيانات كارد الغلاف (JSON)',
  board_end_label: 'تسمية مربع النهاية',
}

const groups = [
  {
    id: 'seo',
    title: 'SEO والظهور',
    test: (key: string) => key.startsWith('seo_') || key.startsWith('og_') || key === 'loader_text',
  },
  {
    id: 'cover',
    title: 'الغلاف والصورة الشخصية',
    test: (key: string) => key.startsWith('cover_') || key === 'profile_image_path',
  },
  {
    id: 'skills_slide',
    title: 'شريحة مهاراتي (Skills)',
    test: (key: string) => key.startsWith('skills_slide'),
  },
  {
    id: 'about',
    title: 'النبذة والملف الشخصي',
    test: (key: string) => key.startsWith('about_') || key.startsWith('id_') || key === 'cv_url',
  },
  {
    id: 'board',
    title: 'لوحة الرحلة',
    test: (key: string) =>
      key.startsWith('board_') || key.startsWith('kind_') || key === 'tooltip_prefix',
  },
  {
    id: 'navigation',
    title: 'نصوص التنقل والتبويبات',
    test: (key: string) =>
      key.startsWith('nav_') ||
      key.startsWith('tab_') ||
      key.startsWith('showcase_') ||
      key.startsWith('skills_title_') ||
      key === 'brand_section_label' ||
      key === 'track_prefix' ||
      key === 'back_label',
  },
  {
    id: 'beyond_slide',
    title: 'شريحة ما بعد المنشور (Beyond The Published Work)',
    test: (key: string) => key.startsWith('beyond_slide'),
  },
  {
    id: 'final',
    title: 'الختام',
    test: (key: string) => key.startsWith('final_'),
  },
  {
    id: 'contact',
    title: 'التواصل',
    test: (key: string) =>
      key === 'email' || key === 'whatsapp' || key === 'linkedin' || key.startsWith('contact_'),
  },
  {
    id: 'other',
    title: 'إعدادات أخرى',
    test: () => true,
  },
]

const jsonKeys = [
  'board_labels', 'board_extra_squares', 'board_decor_snakes', 'skills_slide', 'beyond_slide', 'portfolio_slide',
]
const longKeys = ['seo_description', 'og_description']
const ltrKeys = ['email', 'whatsapp', 'linkedin', 'cv_url']

function labelFor(key: string) {
  if (labels[key]) return labels[key]!
  if (key.endsWith('_en')) {
    const base = key.slice(0, -3)
    return `${labels[base] ?? base} (EN)`
  }
  return key
}

function isLong(key: string) {
  const base = key.endsWith('_en') ? key.slice(0, -3) : key
  return (
    base.endsWith('_html') ||
    longKeys.includes(base) ||
    base.startsWith('board_extra') ||
    base.startsWith('board_decor') ||
    base === 'skills_slide' ||
    base === 'beyond_slide' ||
    base === 'portfolio_slide'
  )
}

function isJson(key: string) {
  const base = key.endsWith('_en') ? key.slice(0, -3) : key
  return jsonKeys.includes(base)
}

const groupedRows = computed(() => {
  const query = search.value.trim().toLowerCase()
  const primaryGroups = groups.filter((group) => group.id !== 'other')

  return groups
    .map((group) => ({
      ...group,
      rows: Object.keys(values)
        .filter((key) => {
          if (group.id === 'other') return !primaryGroups.some((primary) => primary.test(key))
          return group.test(key)
        })
        .filter((key) => {
          if (!query) return true
          return key.toLowerCase().includes(query) || labelFor(key).toLowerCase().includes(query) || values[key]!.toLowerCase().includes(query)
        })
        .sort((a, b) => a.localeCompare(b)),
    }))
    .filter((group) => group.rows.length > 0)
})

const changedKeys = computed(() =>
  Object.keys(values).filter((key) => values[key] !== original[key]),
)

const totalKeys = computed(() => Object.keys(values).length)

function friendlyError(message: string) {
  const lower = message.toLowerCase()
  if (lower.includes('row-level security') || lower.includes('permission denied')) {
    return 'ليس لديك صلاحية تعديل الإعدادات. تأكد من تسجيل الدخول بحساب إداري.'
  }
  if (lower.includes('jwt') || lower.includes('token')) {
    return 'انتهت جلسة الدخول. سجّل الدخول من جديد ثم أعد المحاولة.'
  }
  return message
}

async function load() {
  loading.value = true
  errorMessage.value = ''

  const { data, error } = await client.from('site_settings').select('key, value').order('key')

  if (error) {
    errorMessage.value = `تعذر تحميل الإعدادات: ${error.message}`
    loading.value = false
    return
  }

  for (const key of Object.keys(values)) delete values[key]
  for (const key of Object.keys(original)) delete original[key]

  for (const row of (data ?? []) as { key: string; value: string }[]) {
    values[row.key] = row.value
    original[row.key] = row.value
  }

  loading.value = false
}

onMounted(load)

function validateJson() {
  for (const key of Object.keys(values)) {
    if (!isJson(key)) continue
    const raw = values[key]!.trim()
    if (!raw) continue

    let parsed: unknown
    try {
      parsed = JSON.parse(raw)
    } catch {
      return `قيمة «${labelFor(key)}» ليست JSON صالحًا. راجعي الأقواس والفواصل.`
    }

    const jsonBase = key.endsWith('_en') ? key.slice(0, -3) : key
    if (jsonBase === 'board_labels' || jsonBase === 'skills_slide' || jsonBase === 'beyond_slide' || jsonBase === 'portfolio_slide') {
      if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) {
        return `قيمة «${labelFor(key)}» يجب أن تكون كائن JSON صالح.`
      }
    } else if (!Array.isArray(parsed)) {
      return `قيمة «${labelFor(key)}» يجب أن تكون مصفوفة JSON.`
    }
  }
  return ''
}

async function save() {
  if (saving.value) return
  notice.value = null

  const jsonError = validateJson()
  if (jsonError) {
    notice.value = { type: 'error', message: jsonError }
    return
  }

  if (!changedKeys.value.length) {
    notice.value = { type: 'info', message: 'لا توجد تغييرات للحفظ.' }
    return
  }

  saving.value = true
  try {
    const rows = changedKeys.value.map((key) => ({ key, value: values[key]! }))
    const { error } = await client.from('site_settings').upsert(rows, { onConflict: 'key' })

    if (error) {
      notice.value = { type: 'error', message: `تعذر حفظ الإعدادات: ${friendlyError(error.message)}` }
      return
    }

    for (const row of rows) original[row.key] = row.value
    notice.value = { type: 'success', message: 'تم الحفظ' }
  } catch (error) {
    notice.value = {
      type: 'error',
      message: `تعذر حفظ الإعدادات: ${error instanceof Error ? error.message : 'خطأ غير متوقع'}`,
    }
  } finally {
    saving.value = false
  }
}

function resetChanges() {
  for (const key of Object.keys(original)) values[key] = original[key]!
  notice.value = { type: 'info', message: 'تم التراجع عن التغييرات غير المحفوظة.' }
}

async function uploadCv(event: Event) {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0]
  if (!file) return

  notice.value = null
  const validation = validateCvFile(file)
  if (validation) {
    notice.value = { type: 'error', message: validation }
    input.value = ''
    return
  }

  uploadingCv.value = true
  try {
    const path = 'hadeer-ismail-cv.pdf'
    const { error: uploadError } = await client.storage.from('cv').upload(path, file, {
      cacheControl: '3600',
      contentType: 'application/pdf',
      upsert: true,
    })

    if (uploadError) {
      notice.value = { type: 'error', message: `تعذر رفع ملف الـ CV: ${uploadError.message}` }
      return
    }

    const publicUrl = client.storage.from('cv').getPublicUrl(path).data.publicUrl
    const { error: saveError } = await client
      .from('site_settings')
      .upsert({ key: 'cv_url', value: publicUrl }, { onConflict: 'key' })

    if (saveError) {
      notice.value = {
        type: 'error',
        message: `تم رفع الملف لكن تعذر حفظ الرابط في الإعدادات: ${friendlyError(saveError.message)}`,
      }
      return
    }

    values.cv_url = publicUrl
    original.cv_url = publicUrl
    notice.value = { type: 'success', message: 'تم رفع السيرة الذاتية وحفظ الرابط.' }
  } catch (error) {
    notice.value = {
      type: 'error',
      message: `تعذر رفع ملف الـ CV: ${error instanceof Error ? error.message : 'خطأ غير متوقع'}`,
    }
  } finally {
    uploadingCv.value = false
    input.value = ''
  }
}

async function uploadProfilePhoto(event: Event) {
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

  uploadingProfile.value = true
  try {
    const extension = file.type === 'image/png' ? 'png' : file.type === 'image/webp' ? 'webp' : 'jpg'
    const path = `profile/portrait.${extension}`
    const { error: uploadError } = await client.storage.from('project-images').upload(path, file, {
      cacheControl: '3600',
      contentType: file.type,
      upsert: true,
    })

    if (uploadError) {
      notice.value = { type: 'error', message: `تعذر رفع الصورة: ${uploadError.message}` }
      return
    }

    const { error: saveError } = await client
      .from('site_settings')
      .upsert({ key: 'profile_image_path', value: path }, { onConflict: 'key' })

    if (saveError) {
      notice.value = {
        type: 'error',
        message: `تم رفع الصورة لكن تعذر حفظ المسار في الإعدادات: ${friendlyError(saveError.message)}`,
      }
      return
    }

    values.profile_image_path = path
    original.profile_image_path = path
    notice.value = { type: 'success', message: 'تم رفع صورة الصفحة الأولى وحفظها بنجاح.' }
  } catch (error) {
    notice.value = {
      type: 'error',
      message: `تعذر رفع صورة الصفحة الأولى: ${error instanceof Error ? error.message : 'خطأ غير متوقع'}`,
    }
  } finally {
    uploadingProfile.value = false
    input.value = ''
  }
}

async function removeProfilePhoto() {
  if (!values.profile_image_path) return
  notice.value = null
  uploadingProfile.value = true
  try {
    const currentPath = values.profile_image_path
    if (currentPath && !/^https?:\/\//i.test(currentPath)) {
      await client.storage.from('project-images').remove([currentPath])
    }
    const { error } = await client
      .from('site_settings')
      .upsert({ key: 'profile_image_path', value: '' }, { onConflict: 'key' })

    if (error) {
      notice.value = { type: 'error', message: `تعذر حذف الصورة: ${friendlyError(error.message)}` }
      return
    }

    values.profile_image_path = ''
    original.profile_image_path = ''
    notice.value = { type: 'success', message: 'تم حذف صورة الصفحة الأولى بنجاح.' }
  } catch (error) {
    notice.value = {
      type: 'error',
      message: `تعذر حذف الصورة: ${error instanceof Error ? error.message : 'خطأ غير متوقع'}`,
    }
  } finally {
    uploadingProfile.value = false
  }
}
</script>

<template>
  <div>
    <header class="admin-header">
      <div>
        <div class="admin-eyebrow">نصوص الموقع</div>
        <h1 class="admin-title">الإعدادات</h1>
        <p class="admin-subtitle">
          كل النصوص التي تظهر على الموقع: الغلاف، النبذة، اللوحة، التنقل، الختام،
          التواصل و SEO. التعديلات تُحفظ مرة واحدة من الشريط السفلي.
        </p>
      </div>
      <div class="admin-header-actions">
        <NuxtLink to="/" target="_blank" class="admin-btn">معاينة الموقع ↗</NuxtLink>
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
      جارٍ تحميل الإعدادات…
    </div>

    <template v-else>
      <section class="admin-card">
        <div class="admin-card-head">
          <div>
            <h2 class="admin-card-title">صورة الصفحة الأولى</h2>
            <p class="admin-card-hint">
              صورة البروفايل الشخصية التي تظهر في العمود الثاني بجانب نص الغلاف (وعلى شكل أفاتار في الموبايل).
            </p>
          </div>
          <span v-if="uploadingProfile" class="admin-loading" style="padding: 0">
            <span class="admin-spinner" />
            جارٍ الرفع…
          </span>
        </div>

        <div class="admin-profile-box">
          <div class="admin-profile-preview">
            <img
              v-if="profileImageUrl"
              :src="profileImageUrl"
              alt="معاينة صورة الصفحة الأولى"
              class="admin-profile-img"
            >
            <div v-else class="admin-profile-placeholder">
              <span>لا توجد صورة</span>
            </div>
          </div>

          <div class="admin-profile-actions">
            <input
              ref="profileInput"
              type="file"
              accept="image/jpeg,image/png,image/webp"
              :disabled="uploadingProfile"
              aria-label="رفع صورة الصفحة الأولى"
              style="display: none"
              @change="uploadProfilePhoto"
            >
            <button
              class="admin-btn admin-btn-primary"
              type="button"
              :disabled="uploadingProfile"
              @click="profileInput?.click()"
            >
              {{ profileImageUrl ? 'تغيير الصورة' : 'رفع صورة جديدة' }}
            </button>
            <button
              v-if="profileImageUrl"
              class="admin-btn admin-btn-danger"
              type="button"
              :disabled="uploadingProfile"
              @click="removeProfilePhoto"
            >
              حذف الصورة
            </button>
          </div>
        </div>
        <p class="admin-field-hint" style="margin-top: 10px">JPG أو PNG أو WebP، بحد أقصى 2MB.</p>
      </section>

      <section class="admin-card">
        <div class="admin-card-head">
          <div>
            <h2 class="admin-card-title">السيرة الذاتية</h2>
            <p class="admin-card-hint">رفع ملف PDF جديد يحدّث رابط الـ CV على الموقع مباشرة.</p>
          </div>
          <span v-if="uploadingCv" class="admin-loading" style="padding: 0">
            <span class="admin-spinner" />
            جارٍ الرفع…
          </span>
        </div>

        <div class="admin-cv-box">
          <div class="admin-cv-current">
            <a v-if="values.cv_url" :href="values.cv_url" target="_blank" rel="noopener">
              {{ values.cv_url }}
            </a>
            <span v-else>لا يوجد ملف CV مرفوع.</span>
          </div>
          <input
            ref="cvInput"
            type="file"
            accept="application/pdf"
            :disabled="uploadingCv"
            aria-label="رفع ملف السيرة الذاتية"
            @change="uploadCv"
          >
        </div>
        <p class="admin-field-hint" style="margin-top: 10px">PDF فقط، بحد أقصى 10MB.</p>
      </section>

      <div class="admin-toolbar" style="margin-top: 18px">
        <div class="admin-search">
          <input
            v-model="search"
            type="search"
            placeholder="ابحث في الإعدادات بالاسم أو القيمة…"
            aria-label="بحث في الإعدادات"
          >
        </div>
        <span class="admin-settings-count">{{ totalKeys }} إعداد · {{ changedKeys.length }} تغيير غير محفوظ</span>
      </div>

      <div v-if="!groupedRows.length" class="admin-empty">
        <strong>لا توجد نتائج</strong>
        جرّبي كلمة بحث أخرى.
      </div>

      <section v-for="group in groupedRows" :key="group.id" class="admin-settings-group admin-card">
        <div class="admin-card-head">
          <h2 class="admin-card-title">{{ group.title }}</h2>
          <span class="admin-settings-count">{{ group.rows.length }}</span>
        </div>

        <div class="admin-settings-grid">
          <div
            v-for="key in group.rows"
            :key="key"
            class="admin-field"
            :class="{ 'admin-span-2': isLong(key) }"
          >
            <label :for="`setting-${key}`">
              {{ labelFor(key) }}
              <span class="admin-settings-key">{{ key }}</span>
            </label>

            <textarea
              v-if="isLong(key)"
              :id="`setting-${key}`"
              v-model="values[key]"
              :rows="isJson(key) ? 4 : 6"
              :class="{ 'is-code': isJson(key) }"
              :dir="isJson(key) ? 'ltr' : 'auto'"
            />
            <textarea
              v-else-if="isJson(key)"
              :id="`setting-${key}`"
              v-model="values[key]"
              class="is-code"
              rows="4"
              dir="ltr"
            />
            <input
              v-else
              :id="`setting-${key}`"
              v-model="values[key]"
              :type="key === 'email' ? 'email' : key === 'linkedin' || key === 'cv_url' ? 'url' : 'text'"
              :dir="ltrKeys.includes(key) ? 'ltr' : 'auto'"
            >

            <span v-if="isJson(key)" class="admin-field-hint">JSON — تأكدي من صحته قبل الحفظ.</span>
          </div>
        </div>
      </section>

      <div class="admin-sticky-save">
        <button class="admin-btn admin-btn-primary" type="button" :disabled="saving" @click="save">
          <span v-if="saving" class="admin-spinner" />
          {{ saving ? 'جارٍ الحفظ…' : 'حفظ التغييرات' }}
        </button>
        <button
          class="admin-btn"
          type="button"
          :disabled="saving || !changedKeys.length"
          @click="resetChanges"
        >
          تراجع عن التغييرات
        </button>
        <span class="admin-spacer" />
        <span class="admin-settings-count">
          {{ changedKeys.length ? `${changedKeys.length} تغيير غير محفوظ` : 'كل التغييرات محفوظة' }}
        </span>
      </div>
    </template>
  </div>
</template>
