<script setup>
const { fetchApi } = useApi()
const employees = ref([])
const isLoading = ref(true)

onMounted(async () => {
  try {
    const response = await fetchApi('/employees')
    employees.value = response.data || []
  } catch (error) {
    console.error('Failed to fetch employees:', error)
  } finally {
    isLoading.value = false
  }
})

const getInitials = (name) => {
  if (!name) return 'EE'
  return name.split(' ').map(n => n[0]).join('').toUpperCase().slice(0, 2)
}
</script>

<template>
  <div class="space-y-6">
    <div class="flex items-center justify-between">
      <div>
        <h1 class="text-2xl font-bold text-white tracking-tight">Employee Directory</h1>
        <p class="text-sm text-slate-400">Manage company workforce and organizational structure</p>
      </div>
      <button class="px-4 py-2 bg-sky-500 hover:bg-sky-400 text-white font-medium text-sm rounded-lg shadow-lg shadow-sky-500/20 transition-all flex items-center gap-2">
        + Add Employee
      </button>
    </div>

    <!-- Data Table Container -->
    <div class="glass-panel rounded-2xl overflow-hidden border border-slate-800">
      <div v-if="isLoading" class="p-8 text-center text-slate-400">
        Loading employee records from database...
      </div>
      
      <table v-else class="w-full text-left text-sm text-slate-300">
        <thead class="bg-slate-900/80 text-xs uppercase font-semibold text-slate-400 border-b border-slate-800">
          <tr>
            <th class="px-6 py-4">Employee</th>
            <th class="px-6 py-4">ID</th>
            <th class="px-6 py-4">Department</th>
            <th class="px-6 py-4">Designation</th>
            <th class="px-6 py-4">Status</th>
            <th class="px-6 py-4 text-right">Actions</th>
          </tr>
        </thead>
        <tbody class="divide-y divide-slate-800/60">
          <tr v-if="employees.length === 0">
            <td colspan="6" class="px-6 py-8 text-center text-slate-500">
              No employee records found in the database.
            </td>
          </tr>
          <tr v-for="emp in employees" :key="emp.id" class="hover:bg-slate-800/30 transition-colors">
            <td class="px-6 py-4 flex items-center gap-3">
              <div class="w-9 h-9 rounded-full bg-indigo-600/30 text-indigo-400 font-bold flex items-center justify-center border border-indigo-500/30">
                {{ getInitials(emp.name) }}
              </div>
              <div>
                <p class="font-semibold text-white">{{ emp.name }}</p>
                <p class="text-xs text-slate-400">{{ emp.email }}</p>
              </div>
            </td>
            <td class="px-6 py-4 font-mono text-xs text-slate-400">{{ emp.employee_id }}</td>
            <td class="px-6 py-4">{{ emp.department || 'N/A' }}</td>
            <td class="px-6 py-4">{{ emp.designation || 'N/A' }}</td>
            <td class="px-6 py-4">
              <span class="px-2.5 py-1 text-xs font-semibold rounded-full bg-emerald-500/10 text-emerald-400 border border-emerald-500/20">
                {{ emp.status }}
              </span>
            </td>
            <td class="px-6 py-4 text-right">
              <button class="text-slate-400 hover:text-sky-400 text-xs font-medium">Edit</button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>
