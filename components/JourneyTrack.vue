<script setup lang="ts">
import { computed } from 'vue'
import type { Chapter } from '~/types/site'

const props = withDefaults(
  defineProps<{
    chapters: Chapter[]
    settings: Record<string, string>
    current: number
    /** Index of the first chapter slide in the deck (shifts when extra slides are added). */
    firstChapterIndex?: number
    /** Index of the board slide (the back button returns here). */
    boardIndex?: number
  }>(),
  {
    firstChapterIndex: 5,
    boardIndex: 1,
  },
)

const emit = defineEmits<{ navigate: [index: number] }>()

const { t, ts, tr } = useLang()

interface Token {
  n: number
  type: string
}

const storyChapters = computed(() =>
  [...props.chapters]
    .filter((chapter) => chapter.slug !== 'outside' && chapter.slug !== 'final')
    .sort((a, b) => a.position - b.position),
)

const tokens = computed<Token[]>(() => {
  const list: Token[] = []
  let n = 0
  for (const chapter of storyChapters.value) {
    list.push({
      n: ++n,
      type: chapter.kind === 'ladder' ? 'ladder' : chapter.kind === 'snake' ? 'snake' : '',
    })
  }
  if (props.chapters.some((chapter) => chapter.slug === 'final')) {
    list.push({ n: ++n, type: 'end' })
  }
  return list
})

const base = computed(() => props.firstChapterIndex)
const visible = computed(
  () => props.current >= base.value && props.current < base.value + storyChapters.value.length,
)
const currentCell = computed(() => props.current - base.value + 1)
const currentChapter = computed(() => storyChapters.value[props.current - base.value])
</script>

<template>
  <div
    v-if="visible"
    class="track"
    style="display: flex"
    :aria-label="t('trackAria')"
  >
    <div
      v-for="token in tokens"
      :key="token.n"
      class="tk"
      :class="[token.type, { current: token.n === currentCell }]"
    >
      {{ token.n }}
    </div>
    <span v-if="currentChapter" class="tk-label">
      {{ ts(props.settings, 'track_prefix') || t('trackPrefix') }} {{ currentCell }} · {{ tr(currentChapter, 'title') }}
    </span>
  </div>
  <button
    v-if="visible"
    class="back-btn"
    style="display: flex"
    type="button"
    @click="emit('navigate', props.boardIndex)"
  >
    <svg class="flip-rtl" width="12" height="12" viewBox="0 0 12 12" fill="none">
      <path
        d="M 2 6 L 10 6 M 2 6 L 5 3 M 2 6 L 5 9"
        stroke="currentColor"
        stroke-width="1.8"
        stroke-linecap="round"
      />
    </svg>
    {{ ts(props.settings, 'back_label') || t('backToBoard') }}
  </button>
</template>
