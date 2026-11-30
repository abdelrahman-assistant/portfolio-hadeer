<script setup lang="ts">
import type { Skill } from '~/types/site'

defineProps<{
  skills: Skill[]
  title: string
}>()

const { tr } = useLang()
</script>

<template>
  <div>
    <div class="skills-title">{{ title }}</div>
    <div v-for="skill in skills" :key="skill.id" class="skill-row">
      <div class="name">{{ tr(skill, 'name') }}</div>
      <div class="desc">{{ tr(skill, 'description') }}</div>
    </div>
  </div>
</template>
