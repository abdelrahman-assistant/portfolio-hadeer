<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, ref } from 'vue'

const { lang, switching, t, setLang, beginSwitch, endSwitch } = useLang()

const button = ref<HTMLButtonElement | null>(null)
const phase = ref<'idle' | 'in' | 'out' | 'fade-in' | 'fade-out'>('idle')
const radius = ref(0)
const maxRadius = ref(0)
const cx = ref(0)
const cy = ref(0)
const peak = ref(false)
const peakLetter = ref('EN')
const reduceMotion = ref(false)

let media: MediaQueryList | null = null
const timers: ReturnType<typeof setTimeout>[] = []
let committed = false
let finished = false

function syncMotion(event: MediaQueryListEvent) {
  reduceMotion.value = event.matches
}

const target = computed(() => (lang.value === 'ar' ? 'en' : 'ar'))

function later(fn: () => void, ms: number) {
  const id = setTimeout(fn, ms)
  timers.push(id)
}

function clearTimers() {
  for (const id of timers) clearTimeout(id)
  timers.length = 0
}

/** Swap language exactly once, even if a timer fires twice out of order. */
function commit() {
  if (committed) return
  committed = true
  try {
    setLang(peakLetter.value === 'ar' ? 'ar' : 'en')
  } catch (error) {
    // Never leave the UI stuck on the old language because of a stray error.
    console.error('[lang-switch] commit failed', error)
  }
}

/** Always release the lock, whether the animation completed or not. */
function finish() {
  if (finished) return
  finished = true
  try {
    clearTimers()
    phase.value = 'idle'
    peak.value = false
  } finally {
    endSwitch()
  }
}

function onToggle() {
  if (switching.value) return
  beginSwitch()
  clearTimers()
  committed = false
  finished = false

  peakLetter.value = target.value

  // Safety net: if any event/timer/promise is throttled or never fires, the
  // language still changes and the lock is released.
  later(() => {
    commit()
    finish()
  }, 1100)

  if (reduceMotion.value) {
    phase.value = 'fade-in'
    later(() => {
      commit()
      nextTick(() => {
        phase.value = 'fade-out'
        later(finish, 200)
      })
    }, 200)
    return
  }

  const rect = button.value?.getBoundingClientRect()
  cx.value = (rect?.left ?? 0) + (rect?.width ?? 0) / 2
  cy.value = (rect?.top ?? 0) + (rect?.height ?? 0) / 2
  maxRadius.value =
    Math.hypot(
      Math.max(cx.value, window.innerWidth - cx.value),
      Math.max(cy.value, window.innerHeight - cy.value),
    ) * 1.08

  phase.value = 'in'
  radius.value = 0
  requestAnimationFrame(() => {
    radius.value = maxRadius.value
  })

  // Yellow wave leads; navy follows ~90ms behind. Swap while both cover the
  // screen so the layout/direction change is never visible.
  later(() => {
    peak.value = true
  }, 430)

  later(() => {
    commit()
    nextTick(() => {
      later(() => {
        phase.value = 'out'
        peak.value = false
        radius.value = 0
        later(finish, 480)
      }, 60)
    })
  }, 520)
}

onMounted(() => {
  media = window.matchMedia('(prefers-reduced-motion: reduce)')
  reduceMotion.value = media.matches
  media.addEventListener('change', syncMotion)
})

onBeforeUnmount(() => {
  media?.removeEventListener('change', syncMotion)
  clearTimers()
  endSwitch()
})
</script>

<template>
  <button
    ref="button"
    class="lang-switch"
    :class="[`is-${lang}`]"
    type="button"
    dir="ltr"
    :aria-label="t('langSwitch')"
    :title="t('langSwitch')"
    :disabled="switching"
    @click="onToggle"
  >
    <span class="ls-indicator" aria-hidden="true" />
    <span class="ls-option ls-option--ar">ع</span>
    <span class="ls-sep" aria-hidden="true">|</span>
    <span class="ls-option ls-option--en">EN</span>
  </button>

  <div
    v-if="phase !== 'idle'"
    class="lang-reveal"
    :class="[
      `is-${phase}`,
      { 'is-peak': peak, 'is-reduced': reduceMotion },
    ]"
    :style="{
      '--lsw-cx': `${cx}px`,
      '--lsw-cy': `${cy}px`,
      '--lsw-r': `${radius}px`,
    }"
    aria-hidden="true"
  >
    <span class="lang-wave lang-wave--yellow" />
    <span class="lang-wave lang-wave--navy" />
    <span class="lang-peak-letter">{{ peakLetter === 'ar' ? 'ع' : 'EN' }}</span>
  </div>
</template>
