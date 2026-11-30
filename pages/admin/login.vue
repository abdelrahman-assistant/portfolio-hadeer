<script setup lang="ts">
import { computed, nextTick, onMounted, ref } from 'vue'
import '~/assets/css/admin.css'

definePageMeta({ layout: false })

useSeoMeta({
  title: 'تسجيل الدخول · لوحة التحكم',
  robots: 'noindex, nofollow',
})

const client = useSupabaseClient<any>()
const route = useRoute()

const email = ref('')
const password = ref('')
const showPassword = ref(false)
const loading = ref(false)
const checking = ref(true)
const errorMessage = ref('')
const emailInput = ref<HTMLInputElement | null>(null)

const redirectTarget = computed(() => {
  const raw = route.query.redirect
  if (
    typeof raw === 'string' &&
    raw.startsWith('/admin') &&
    !raw.startsWith('//') &&
    !raw.startsWith('/admin/login')
  ) {
    return raw
  }
  return '/admin'
})

function friendlyAuthError(message: string) {
  const lower = message.toLowerCase()
  if (lower.includes('invalid login credentials')) return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.'
  if (lower.includes('email not confirmed')) return 'يرجى تأكيد البريد الإلكتروني أولًا ثم حاول مرة أخرى.'
  if (lower.includes('too many') || lower.includes('rate limit')) return 'محاولات كثيرة. انتظر قليلًا ثم حاول مرة أخرى.'
  if (lower.includes('failed to fetch') || lower.includes('network')) return 'تعذر الاتصال بالخادم. راجع الاتصال ثم حاول مرة أخرى.'
  return `تعذر تسجيل الدخول: ${message}`
}

async function isAdmin(userId: string) {
  const { data, error } = await client
    .from('admin_users')
    .select('user_id')
    .eq('user_id', userId)
    .maybeSingle()
  return !error && Boolean(data)
}

onMounted(async () => {
  try {
    const { data } = await client.auth.getSession()
    const userId = data.session?.user?.id
    if (userId && (await isAdmin(userId))) {
      await navigateTo(redirectTarget.value, { replace: true })
      return
    }
  } finally {
    checking.value = false
    await nextTick()
    emailInput.value?.focus()
  }
})

async function submit() {
  if (loading.value) return
  errorMessage.value = ''

  if (!email.value.trim() || !password.value) {
    errorMessage.value = 'أدخل البريد الإلكتروني وكلمة المرور.'
    return
  }

  loading.value = true
  try {
    const { data, error } = await client.auth.signInWithPassword({
      email: email.value.trim(),
      password: password.value,
    })

    if (error) {
      errorMessage.value = friendlyAuthError(error.message)
      return
    }

    const userId = data.user?.id
    if (!userId || !(await isAdmin(userId))) {
      await client.auth.signOut()
      errorMessage.value = 'هذا الحساب ليس لديه صلاحية الوصول إلى لوحة التحكم.'
      return
    }

    await navigateTo(redirectTarget.value, { replace: true })
  } catch (error) {
    errorMessage.value = friendlyAuthError(error instanceof Error ? error.message : 'خطأ غير متوقع')
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="login-shell">
    <section class="login-visual" aria-hidden="true">
      <div class="login-brand">
        <span class="admin-brand-mark">ه.إ</span>
        <span>هدير إسماعيل</span>
      </div>

      <div class="login-quote">
        <div class="admin-eyebrow">لوحة إدارة المحتوى</div>
        <h1>كل نقلة في الرحلة<br><em>بتبدأ من هنا.</em></h1>
        <p>
          من هنا تتحكم في الأعمال والفصول والمهارات ونصوص الموقع. التعديلات تظهر
          على الموقع مباشرة بعد الحفظ.
        </p>
      </div>

      <div class="login-board">
        <span>01</span><span>02</span><span class="on">03</span><span>04</span><span>05</span>
        <span>06</span><span>07</span><span>08</span><span>09</span><span>10</span>
        <span>11</span><span>12</span><span>13</span><span>14</span><span>15</span>
        <span>16</span><span>17</span><span>18</span><span class="snake">19</span><span>20</span>
      </div>
    </section>

    <section class="login-panel">
      <div class="login-card">
        <h2>تسجيل الدخول</h2>
        <p>الدخول متاح لحسابات الإدارة فقط. لا يوجد تسجيل حساب جديد.</p>

        <div v-if="checking" class="login-checking" style="margin-top: 26px">
          <span class="admin-spinner" />
          جارٍ التحقق من الجلسة…
        </div>

        <form v-else class="login-form" @submit.prevent="submit">
          <AdminNotice
            v-if="errorMessage"
            :message="errorMessage"
            type="error"
            @close="errorMessage = ''"
          />

          <div class="admin-field">
            <label for="admin-email">البريد الإلكتروني</label>
            <input
              id="admin-email"
              ref="emailInput"
              v-model="email"
              type="email"
              name="email"
              autocomplete="username"
              dir="ltr"
              placeholder="you@example.com"
              :disabled="loading"
              required
            >
          </div>

          <div class="admin-field">
            <label for="admin-password">كلمة المرور</label>
            <div style="position: relative">
              <input
                id="admin-password"
                v-model="password"
                :type="showPassword ? 'text' : 'password'"
                name="password"
                autocomplete="current-password"
                dir="ltr"
                placeholder="••••••••"
                :disabled="loading"
                required
              >
              <button
                class="admin-btn admin-btn-ghost admin-btn-small"
                type="button"
                style="position: absolute; inset-inline-end: 6px; top: 6px; border: 0"
                :aria-label="showPassword ? 'إخفاء كلمة المرور' : 'إظهار كلمة المرور'"
                @click="showPassword = !showPassword"
              >
                {{ showPassword ? 'إخفاء' : 'إظهار' }}
              </button>
            </div>
          </div>

          <button class="admin-btn admin-btn-primary" type="submit" :disabled="loading">
            <span v-if="loading" class="admin-spinner" />
            {{ loading ? 'جارٍ الدخول…' : 'دخول لوحة التحكم' }}
          </button>
        </form>

        <div class="login-note">
          <span>مشكلة في الدخول؟ تواصل مع مدير الموقع.</span>
          <NuxtLink to="/">العودة للموقع</NuxtLink>
        </div>
      </div>
    </section>
  </div>
</template>
