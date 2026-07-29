export const useApi = () => {
  const config = useRuntimeConfig()
  const authStore = useAuthStore()

  const fetchApi = async <T>(endpoint: string, options: FetchOptions = {}): Promise<T> => {
    const headers: Record<string, string> = {
      Accept: 'application/json',
      'Content-Type': 'application/json',
      ...((options.headers as Record<string, string>) || {}),
    }

    if (authStore.token) {
      headers.Authorization = `Bearer ${authStore.token}`
    }

    return await $fetch<T>(`${config.public.apiBaseUrl}${endpoint}`, {
      ...options,
      headers,
    })
  }

  return {
    fetchApi,
  }
}
