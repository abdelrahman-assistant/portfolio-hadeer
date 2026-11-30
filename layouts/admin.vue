<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import '~/assets/css/admin.css'

const route = useRoute()
const client = useSupabaseClient<any>()
const user = useSupabaseUser()

const menuOpen = ref(false)

const links = [
  { to: '/admin', label: 'لوحة التحكم', icon: '◈' },
  { to: '/admin/projects', label: 'الأعمال', icon: '▤' },
  { to: '/admin/brands', label: 'البراندات', icon: '◉' },
  { to: '/admin/chapters', label: 'الفصول والمهارات', icon: '▦' },
  { to: '/admin/settings', label: 'الإعدادات', icon: '⚙' },
]

const email = computed(() => {
  const claims = user.value as unknown as { email?: string } | null
  return claims?.email ?? ''
})

const initial = computed(() => (email.value ? email.value.charAt(0).toUpperCase() : 'إ'))

function isActive(to: string, path: string) {
  if (to === '/admin') return path === '/admin'
  return path === to || path.startsWith(`${to}/`)
}

watch(
  () => route.fullPath,
  () => {
    menuOpen.value = false
  },
)

async function signOut() {
  await client.auth.signOut()
  await navigateTo('/admin/login')
}

useHead({
  meta: [{ name: 'robots', content: 'noindex, nofollow' }],
})
</script>

<template>
  <div class="admin-shell">
    <button
      v-if="menuOpen"
      class="admin-backdrop"
      type="button"
      aria-label="إغلاق القائمة"
      @click="menuOpen = false"
    />

    <aside class="admin-sidebar" :class="{ 'is-open': menuOpen }">
      <NuxtLink to="/admin" class="admin-brand" aria-label="لوحة تحكم هدير إسماعيل">
        <span class="admin-brand-mark">ه.إ</span>
        <span class="admin-brand-text">
          <strong>هدير إسماعيل</strong>
          <span>لوحة التحكم</span>
        </span>
      </NuxtLink>

      <nav class="admin-nav" aria-label="أقسام لوحة التحكم">
        <div class="admin-nav-label">إدارة المحتوى</div>
        <NuxtLink
          v-for="link in links"
          :key="link.to"
          :to="link.to"
          class="admin-nav-link"
          :class="{ 'is-active': isActive(link.to, route.path) }"
        >
          <span class="admin-nav-icon" aria-hidden="true">{{ link.icon }}</span>
          {{ link.label }}
        </NuxtLink>
      </nav>

      <div class="admin-sidebar-foot">
        <div class="admin-user">
          <span class="admin-avatar">{{ initial }}</span>
          <div class="admin-user-info">
            <small>مسجّل الدخول</small>
            <span :title="email">{{ email || 'مدير' }}</span>
          </div>
        </div>
        <button class="admin-signout" type="button" @click="signOut">تسجيل الخروج</button>
      </div>
    </aside>

    <div class="admin-main">
      <header class="admin-mobilebar">
        <NuxtLink to="/admin" class="admin-brand">
          <span class="admin-brand-mark">ه.إ</span>
          <span class="admin-brand-text">
            <strong>لوحة التحكم</strong>
          </span>
        </NuxtLink>
        <button
          class="admin-menu-btn"
          type="button"
          aria-label="فتح القائمة"
          :aria-expanded="menuOpen"
          @click="menuOpen = true"
        >
          ☰
        </button>
      </header>

      <main class="admin-content">
        <slot />
      </main>
    </div>
  </div>
</template>
