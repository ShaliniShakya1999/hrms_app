<template>
  <div class="space-y-6">
    <div class="flex items-center justify-between">
      <div>
        <h1 class="text-2xl font-bold text-white tracking-tight">Payroll Runs & Payslips</h1>
        <p class="text-sm text-slate-400">Process monthly salary distributions and download payslips</p>
      </div>
      <button class="px-4 py-2 bg-purple-500 hover:bg-purple-400 text-white font-medium text-sm rounded-lg shadow-lg shadow-purple-500/20 transition-all">
        + Run Payroll
      </button>
    </div>

    <div class="glass-panel rounded-2xl overflow-hidden border border-slate-800">
      <table class="w-full text-left text-sm text-slate-300">
        <thead class="bg-slate-900/80 text-xs uppercase font-semibold text-slate-400 border-b border-slate-800">
          <tr>
            <th class="px-6 py-4">Title</th>
            <th class="px-6 py-4">Period</th>
            <th class="px-6 py-4">Total Disbursement</th>
            <th class="px-6 py-4">Status</th>
          </tr>
        </thead>
        <tbody class="divide-y divide-slate-800/60">
          <tr class="hover:bg-slate-800/30 transition-colors">
            <td class="px-6 py-4 font-semibold text-white">July 2026 Monthly Payroll</td>
            <td class="px-6 py-4 text-slate-400">July 2026</td>
            <td class="px-6 py-4 font-bold text-emerald-400">$384,500.00</td>
            <td class="px-6 py-4">
              <span class="px-2.5 py-1 text-xs font-semibold rounded-full bg-emerald-500/10 text-emerald-400 border border-emerald-500/20">Completed</span>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>
