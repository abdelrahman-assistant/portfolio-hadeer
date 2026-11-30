<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue'
import type { Brand } from '~/types/site'
import { brandSchema, validateImageFile, zodFieldErrors } from '~/utils/adminValidation'

definePageMeta({ middleware: 'admin', layout: 'admin' })

useSeoMeta({
  title: 'إدارة البراندات',
  robots: 'noindex, nofollow',
})

const client = useSupabaseClient<any>()

const loading = ref(true)
const saving = ref(false)
const uploading = ref(false)
const errorMessage = ref('')
const notice = ref<{ type: 'success' | 'error' | 'info'; message: string } | null>(null)
const confirmDeleteId = ref<string | null>(null)

const brands = ref<Brand[]>([])
const editingId = ref<string | null>(null) // null = new or not editing
const showForm = ref(false)

const form = reactive({
  name: '',
  name_en: '',
  logo_path: '',
  position: 0,
  published: true,
})

const fieldErrors = ref<Record<string, string>>({})

function logoUrl(path?: string) {
  if (!path) return ''
  if (/^https?:\/\//i.test(path)) return path
  return client.storage.from('project-images').getPublicUrl(path).data.publicUrl
}

async function loadBrands() {
  loading.value = true
  errorMessage.value = ''
  try {
    const { data, error } = await client
      .from('brands')
      .select('*')
      .order('position')

    if (error) {
      errorMessage.value = `تعذر تحميل البراندات: ${error.message}`
      return
    }
    brands.value = (data ?? []) as Brand[]
  } catch (err: any) {
    errorMessage.value = err.message || 'خطأ غير متوقع'
  } finally {
    loading.value = false
  }
}

function openNew() {
  editingId.value = null
  form.name = ''
  form.name_en = ''
  form.logo_path = ''
  form.position = brands.value.length ? Math.max(...brands.value.map((b) => b.position)) + 1 : 1
  form.published = true
  fieldErrors.value = {}
  showForm.value = true
}

function openEdit(brand: Brand) {
  editingId.value = brand.id
  form.name = brand.name
  form.name_en = brand.name_en ?? ''
  form.logo_path = brand.logo_path || ''
  form.position = brand.position
  form.published = brand.published
  fieldErrors.value = {}
  showForm.value = true
}

function closeForm() {
  showForm.value = false
  editingId.value = null
}

async function uploadLogo(event: Event) {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0]
  if (!file) return

  notice.value = null
  const err = validateImageFile(file)
  if (err) {
    notice.value = { type: 'error', message: err }
    input.value = ''
    return
  }

  uploading.value = true
  try {
    const ext = file.type === 'image/png' ? 'png' : file.type === 'image/webp' ? 'webp' : 'jpg'
    const path = `brands/${Date.now()}-${Math.random().toString(36).slice(2, 7)}.${ext}`

    const { error } = await client.storage.from('project-images').upload(path, file, {
      cacheControl: '3600',
      contentType: file.type,
      upsert: false,
    })

    if (error) {
      notice.value = { type: 'error', message: `تعذر رفع اللوجو: ${error.message}` }
      return
    }

    form.logo_path = path
    notice.value = { type: 'success', message: 'تم رفع اللوجو بنجاح.' }
  } catch (err: any) {
    notice.value = { type: 'error', message: err.message || 'خطأ في الرفع' }
  } finally {
    uploading.value = false
    input.value = ''
  }
}

async function saveBrand() {
  if (saving.value || uploading.value) return
  fieldErrors.value = {}
  notice.value = null

  const validation = brandSchema.safeParse({
    name: form.name,
    name_en: form.name_en,
    logo_path: form.logo_path,
    position: form.position,
    published: form.published,
  })

  if (!validation.success) {
    fieldErrors.value = zodFieldErrors(validation.error)
    return
  }

  saving.value = true
  try {
    if (editingId.value) {
      // Update
      const { error } = await client
        .from('brands')
        .update(validation.data)
        .eq('id', editingId.value)

      if (error) {
        notice.value = { type: 'error', message: `تعذر التعديل: ${error.message}` }
        return
      }
      notice.value = { type: 'success', message: 'تم تحديث البراند.' }
    } else {
      // Insert
      const { error } = await client
        .from('brands')
        .insert(validation.data)

      if (error) {
        notice.value = { type: 'error', message: `تعذر الإضافة: ${error.message}` }
        return
      }
      notice.value = { type: 'success', message: 'تمت إضافة البراند الجديد.' }
    }

    closeForm()
    await loadBrands()
  } catch (err: any) {
    notice.value = { type: 'error', message: err.message || 'خطأ غير متوقع' }
  } finally {
    saving.value = false
  }
}

async function togglePublished(brand: Brand) {
  const next = !brand.published
  const { error } = await client
    .from('brands')
    .update({ published: next })
    .eq('id', brand.id)

  if (error) {
    notice.value = { type: 'error', message: `تعذر تغيير الحالة: ${error.message}` }
    return
  }
  brand.published = next
}

async function deleteBrand(id: string) {
  const { error } = await client.from('brands').delete().eq('id', id)
  confirmDeleteId.value = null
  if (error) {
    notice.value = { type: 'error', message: `تعذر حذف البراند: ${error.message}` }
    return
  }
  notice.value = { type: 'success', message: 'تم حذف البراند.' }
  await loadBrands()
}

onMounted(loadBrands)
</script>

<template>
  <div>
    <header class="admin-header">
      <div>
        <div class="admin-eyebrow">إدارة المحتوى</div>
        <h1 class="admin-title">البراندات</h1>
        <p class="admin-subtitle">البراندات المعروضة في الشريط الدائري داخل أقسام الأعمال (Social Media وغيرها).</p>
      </div>
      <button class="admin-btn admin-btn-primary" type="button" @click="openNew">
        + إضافة براند
      </button>
    </header>

    <div v-if="notice" class="admin-notice" :class="`is-${notice.type}`">
      {{ notice.message }}
    </div>

    <div v-if="errorMessage" class="admin-notice is-error">
      {{ errorMessage }}
    </div>

    <!-- Modal / Drawer form for Add/Edit -->
    <section v-if="showForm" class="admin-card" style="margin-bottom: 2rem; border: 2px solid var(--admin-yellow, #e5a93b)">
      <div class="admin-card-head">
        <div>
          <h2 class="admin-card-title">{{ editingId ? 'تعديل براند' : 'إضافة براند جديد' }}</h2>
          <p class="admin-card-hint">أدخل اسم البراند وارفع اللوجو الخاص به ليظهر كدائرة مميزة.</p>
        </div>
        <button class="admin-btn admin-btn-ghost" type="button" @click="closeForm">إلغاء</button>
      </div>

      <div class="admin-grid-2" style="margin-top: 1rem">
        <div class="admin-field">
          <label for="brand-name">اسم البراند *</label>
          <input
            id="brand-name"
            v-model="form.name"
            type="text"
            placeholder="مثال: نكهات، سال، دار الهلال…"
            :aria-invalid="Boolean(fieldErrors.name)"
          >
          <span v-if="fieldErrors.name" class="admin-field-error">{{ fieldErrors.name }}</span>
        </div>

        <div class="admin-field">
          <label for="brand-name-en">اسم البراند (EN)</label>
          <input
            id="brand-name-en"
            v-model="form.name_en"
            type="text"
            dir="ltr"
            placeholder="e.g. Flavors, Sal, Dar Al Hilal…"
          >
        </div>

        <div class="admin-field">
          <label for="brand-pos">الترتيب</label>
          <input
            id="brand-pos"
            v-model.number="form.position"
            type="number"
            min="0"
          >
        </div>

        <div class="admin-field admin-span-2">
          <label>لوجو البراند</label>
          <div style="display: flex; align-items: center; gap: 1rem; margin-top: 0.5rem">
            <div
              style="width: 56px; height: 56px; border-radius: 50%; border: 2px solid #e5a93b; background: #0c1829; display: flex; align-items: center; justify-content: center; overflow: hidden; flex-shrink: 0"
            >
              <img
                v-if="form.logo_path && logoUrl(form.logo_path)"
                :src="logoUrl(form.logo_path)"
                alt="معاينة"
                style="width: 100%; height: 100%; object-fit: cover"
              >
              <span v-else style="color: #fff; font-size: 11px; text-align: center; font-weight: 700">
                {{ form.name || 'لوجو' }}
              </span>
            </div>

            <div style="flex: 1">
              <input
                type="file"
                accept="image/png,image/jpeg,image/webp"
                :disabled="uploading"
                @change="uploadLogo"
              >
              <span class="admin-field-hint">PNG أو JPG بحد أقصى 2MB. يُفضل خلفية شفافة أو مربعة.</span>
            </div>

            <button
              v-if="form.logo_path"
              type="button"
              class="admin-btn admin-btn-ghost"
              @click="form.logo_path = ''"
            >
              إزالة
            </button>
          </div>
        </div>

        <div class="admin-field admin-span-2">
          <label class="admin-checkbox-label">
            <input v-model="form.published" type="checkbox">
            <span>منشور ومفعّل في الموقع</span>
          </label>
        </div>
      </div>

      <div style="display: flex; gap: 0.8rem; justify-content: flex-end; margin-top: 1.5rem">
        <button class="admin-btn admin-btn-ghost" type="button" @click="closeForm">إلغاء</button>
        <button
          class="admin-btn admin-btn-primary"
          type="button"
          :disabled="saving || uploading"
          @click="saveBrand"
        >
          {{ saving ? 'جاري الحفظ…' : 'حفظ البراند' }}
        </button>
      </div>
    </section>

    <!-- Brands Table / Cards -->
    <div v-if="loading" class="admin-card" style="text-align: center; padding: 3rem">
      جاري تحميل البراندات…
    </div>

    <div v-else-if="brands.length === 0" class="admin-card" style="text-align: center; padding: 3rem">
      <p style="margin-bottom: 1rem">لا توجد براندات مضافة حتى الآن.</p>
      <button class="admin-btn admin-btn-primary" type="button" @click="openNew">
        + أضف أول براند
      </button>
    </div>

    <div v-else class="admin-card" style="padding: 0; overflow: hidden">
      <table class="admin-table" style="width: 100%; border-collapse: collapse">
        <thead>
          <tr style="border-bottom: 1px solid rgba(255,255,255,0.08); text-align: right">
            <th style="padding: 1rem">اللوجو</th>
            <th style="padding: 1rem">الاسم</th>
            <th style="padding: 1rem">الترتيب</th>
            <th style="padding: 1rem">الحالة</th>
            <th style="padding: 1rem; text-align: left">إجراءات</th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="brand in brands"
            :key="brand.id"
            style="border-bottom: 1px solid rgba(255,255,255,0.05)"
          >
            <td style="padding: 0.8rem 1rem">
              <div
                style="width: 44px; height: 44px; border-radius: 50%; border: 2px solid #e5a93b; background: #0c1829; display: flex; align-items: center; justify-content: center; overflow: hidden"
              >
                <img
                  v-if="brand.logo_path && logoUrl(brand.logo_path)"
                  :src="logoUrl(brand.logo_path)"
                  :alt="brand.name"
                  style="width: 100%; height: 100%; object-fit: cover"
                >
                <span v-else style="color: #fff; font-size: 10px; font-weight: 700; text-align: center">
                  {{ brand.name.slice(0, 4) }}
                </span>
              </div>
            </td>
            <td style="padding: 0.8rem 1rem; font-weight: 700">
              {{ brand.name }}
            </td>
            <td style="padding: 0.8rem 1rem">
              {{ brand.position }}
            </td>
            <td style="padding: 0.8rem 1rem">
              <button
                class="admin-badge"
                :class="brand.published ? 'is-published' : 'is-draft'"
                type="button"
                @click="togglePublished(brand)"
              >
                {{ brand.published ? 'منشور' : 'مسودة' }}
              </button>
            </td>
            <td style="padding: 0.8rem 1rem; text-align: left">
              <div style="display: flex; gap: 0.5rem; justify-content: flex-end">
                <button
                  class="admin-btn admin-btn-ghost"
                  type="button"
                  style="padding: 4px 10px; font-size: 13px"
                  @click="openEdit(brand)"
                >
                  تعديل
                </button>

                <template v-if="confirmDeleteId === brand.id">
                  <button
                    class="admin-btn admin-btn-danger"
                    type="button"
                    style="padding: 4px 10px; font-size: 13px"
                    @click="deleteBrand(brand.id)"
                  >
                    تأكيد الحذف
                  </button>
                  <button
                    class="admin-btn admin-btn-ghost"
                    type="button"
                    style="padding: 4px 10px; font-size: 13px"
                    @click="confirmDeleteId = null"
                  >
                    إلغاء
                  </button>
                </template>
                <button
                  v-else
                  class="admin-btn admin-btn-ghost"
                  type="button"
                  style="padding: 4px 10px; font-size: 13px; color: #ff6b6b"
                  @click="confirmDeleteId = brand.id"
                >
                  حذف
                </button>
              </div>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>
