<script setup lang="ts">
const props = defineProps<{
  current: number
  total: number
  prevLabel: string
  nextLabel: string
}>()

const emit = defineEmits<{ navigate: [index: number] }>()

const { t } = useLang()

const pad2 = (n: number) => String(n).padStart(2, '0')
</script>

<template>
  <nav class="nav" :aria-label="t('navAria')">
    <button
      class="nav-arrow"
      :aria-label="props.prevLabel || t('navPrev')"
      :disabled="props.current === 0"
      type="button"
      @click="emit('navigate', props.current - 1)"
    >
      <svg width="14" height="14" viewBox="0 0 14 14" fill="none">
        <path d="M 2 9 L 7 4 L 12 9" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" />
      </svg>
    </button>
    <div class="nav-dots">
      <button
        v-for="i in props.total"
        :key="i"
        class="nav-dot"
        :class="{ active: i - 1 === props.current }"
        :aria-label="t('navDot', { i })"
        type="button"
        @click="emit('navigate', i - 1)"
      />
    </div>
    <span class="nav-num"><bdi dir="ltr">{{ pad2(props.current + 1) }} / {{ pad2(props.total) }}</bdi></span>
    <button
      class="nav-arrow"
      :aria-label="props.nextLabel || t('navNext')"
      :disabled="props.current === props.total - 1"
      type="button"
      @click="emit('navigate', props.current + 1)"
    >
      <svg width="14" height="14" viewBox="0 0 14 14" fill="none">
        <path d="M 2 5 L 7 10 L 12 5" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" />
      </svg>
    </button>
  </nav>
</template>
