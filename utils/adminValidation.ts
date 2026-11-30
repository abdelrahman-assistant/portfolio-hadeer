import { z } from 'zod'

const httpUrl = (value: string) => {
  try {
    const url = new URL(value)
    return url.protocol === 'http:' || url.protocol === 'https:'
  } catch {
    return false
  }
}

const nullableSquare = z.preprocess(
  (value) => (value === '' || value === null || value === undefined ? null : Number(value)),
  z
    .number()
    .int('رقم المربع يجب أن يكون عددًا صحيحًا')
    .min(1, 'رقم المربع يجب أن يكون بين 1 و100')
    .max(100, 'رقم المربع يجب أن يكون بين 1 و100')
    .nullable(),
)

export const projectSchema = z.object({
  chapter_id: z.string().min(1, 'اختر الفصل'),
  brand_id: z.string().nullable().optional(),
  title: z.string().trim().min(1, 'العنوان مطلوب').max(200, 'العنوان طويل جدًا'),
  title_en: z.string().max(200).optional().nullable(),
  marker: z.string().max(120, 'العلامة طويلة جدًا'),
  marker_en: z.string().max(120).optional().nullable(),
  subtitle: z.string().max(300, 'الوصف قصير جدًا'),
  subtitle_en: z.string().max(300).optional().nullable(),
  url: z
    .string()
    .trim()
    .refine((value) => value === '' || httpUrl(value), 'الرابط غير صالح'),
  cta_label: z.string().max(80, 'نص الزر طويل جدًا'),
  cta_label_en: z.string().max(80).optional().nullable(),
  cover_image_path: z.string(),
  result_text: z.string().max(4000, 'النص طويل جدًا'),
  result_text_en: z.string().max(4000).optional().nullable(),
  brand_group: z.string().nullable(),
  brand_group_en: z.string().nullable().optional(),
  position: z.coerce
    .number()
    .int('الترتيب يجب أن يكون عددًا صحيحًا')
    .min(0, 'الترتيب لا يمكن أن يكون سالبًا'),
  published: z.boolean(),
})

export const brandSchema = z.object({
  name: z.string().trim().min(1, 'اسم البراند مطلوب').max(100, 'اسم البراند طويل جدًا'),
  name_en: z.string().max(100).optional().nullable(),
  logo_path: z.string().default(''),
  position: z.coerce
    .number()
    .int('الترتيب يجب أن يكون عددًا صحيحًا')
    .min(0, 'الترتيب لا يمكن أن يكون سالبًا')
    .default(0),
  published: z.boolean().default(true),
})

export const chapterSchema = z
  .object({
    title: z.string().trim().min(1, 'العنوان مطلوب').max(200, 'العنوان طويل جدًا'),
    title_en: z.string().max(200).optional().nullable(),
    badge_text: z.string().max(200, 'نص الشارة طويل جدًا'),
    badge_text_en: z.string().max(200).optional().nullable(),
    story_html: z.string(),
    story_html_en: z.string().optional().nullable(),
    next_html: z.string(),
    next_html_en: z.string().optional().nullable(),
    kind: z.string().refine((value) => ['ladder', 'snake', 'normal', 'end'].includes(value), 'نوع المربع غير صالح'),
    square_number: z.coerce
      .number()
      .int('رقم المربع يجب أن يكون عددًا صحيحًا')
      .min(1, 'رقم المربع يجب أن يكون بين 1 و100')
      .max(100, 'رقم المربع يجب أن يكون بين 1 و100'),
    target_square: nullableSquare,
  })
  .refine((data) => data.target_square === null || data.target_square !== data.square_number, {
    message: 'مربع الوصول لا يمكن أن يساوي مربع البداية',
    path: ['target_square'],
  })

export const skillSchema = z.object({
  name: z.string().trim().min(1, 'اسم المهارة مطلوب').max(160, 'اسم المهارة طويل جدًا'),
  name_en: z.string().max(160).optional().nullable(),
  description: z.string().trim().min(1, 'وصف المهارة مطلوب').max(1000, 'الوصف طويل جدًا'),
  description_en: z.string().max(1000).optional().nullable(),
})

export function zodFieldErrors(error: z.ZodError): Record<string, string> {
  const fields: Record<string, string> = {}
  for (const issue of error.issues) {
    const key = String(issue.path[0] ?? '')
    if (key && !fields[key]) fields[key] = issue.message
  }
  return fields
}

export function firstZodMessage(error: z.ZodError): string {
  return error.issues[0]?.message ?? 'البيانات غير صالحة'
}

export const MAX_IMAGE_BYTES = 2 * 1024 * 1024
export const IMAGE_TYPES = ['image/jpeg', 'image/png', 'image/webp']
export const MAX_CV_BYTES = 10 * 1024 * 1024

export function validateImageFile(file: File): string {
  if (!IMAGE_TYPES.includes(file.type)) return 'الصورة يجب أن تكون JPG أو PNG أو WebP'
  if (file.size > MAX_IMAGE_BYTES) return 'حجم الصورة يجب ألا يتجاوز 2MB'
  return ''
}

export function validateCvFile(file: File): string {
  if (file.type !== 'application/pdf') return 'ملف الـ CV يجب أن يكون PDF'
  if (file.size > MAX_CV_BYTES) return 'حجم ملف الـ CV يجب ألا يتجاوز 10MB'
  return ''
}
