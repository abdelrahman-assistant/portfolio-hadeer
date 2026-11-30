<script setup lang="ts">
import { computed } from 'vue'

const props = defineProps<{
  message: string
  type?: 'success' | 'error' | 'info'
}>()

defineEmits<{ close: [] }>()

const role = computed(() => (props.type === 'error' ? 'alert' : 'status'))
</script>

<template>
  <div class="admin-notice" :class="`is-${props.type || 'info'}`" :role="role">
    <span>{{ props.message }}</span>
    <button type="button" aria-label="إغلاق" @click="$emit('close')">×</button>
  </div>
</template>
