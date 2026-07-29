<template>
  <div class="space-y-6">
    <div class="flex items-center justify-between">
      <div>
        <h1 class="text-2xl font-bold text-white tracking-tight">Leave Management</h1>
        <p class="text-sm text-slate-400">Review leave applications, quotas, and approvals</p>
      </div>
      <button class="px-4 py-2 bg-sky-500 hover:bg-sky-400 text-white font-medium text-sm rounded-lg shadow-lg shadow-sky-500/20 transition-all">
        + Apply Leave
      </button>
    </div>

    <div class="glass-panel rounded-2xl overflow-hidden border border-slate-800">
      <table class="w-full text-left text-sm text-slate-300">
        <thead class="bg-slate-900/80 text-xs uppercase font-semibold text-slate-400 border-b border-slate-800">
          <tr>
            <th class="px-6 py-4">Employee</th>
            <th class="px-6 py-4">Type</th>
            <th class="px-6 py-4">Dates</th>
            <th class="px-6 py-4">Days</th>
            <th class="px-6 py-4">Status</th>
          </tr>
        </thead>
        <tbody class="divide-y divide-slate-800/60">
          <tr class="hover:bg-slate-800/30 transition-colors">
            <td class="px-6 py-4 font-semibold text-white">Jane Smith</td>
            <td class="px-6 py-4">Casual Leave</td>
            <td class="px-6 py-4 font-mono text-xs text-slate-400">2026-08-01 - 2026-08-03</td>
            <td class="px-6 py-4 font-bold text-white">3 Days</td>
            <td class="px-6 py-4">
              <span class="px-2.5 py-1 text-xs font-semibold rounded-full bg-amber-500/10 text-amber-400 border border-amber-500/20">Pending</span>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>
