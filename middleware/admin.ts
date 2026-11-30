export default defineNuxtRouteMiddleware(async (to) => {
  const user = useSupabaseUser()
  const raw = user.value as unknown as { sub?: string; id?: string } | null
  const userId = raw?.sub ?? raw?.id

  if (!userId) {
    return navigateTo({ path: '/admin/login', query: { redirect: to.fullPath } })
  }

  const client = useSupabaseClient<any>()
  const { data, error } = await client
    .from('admin_users')
    .select('user_id')
    .eq('user_id', userId)
    .maybeSingle()

  if (error || !data) {
    return navigateTo({ path: '/admin/login', query: { redirect: to.fullPath } })
  }
})
