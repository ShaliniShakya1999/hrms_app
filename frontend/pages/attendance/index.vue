<template>
  <div class="space-y-6">
    <div class="flex items-center justify-between">
      <div>
        <h1 class="text-2xl font-bold text-white tracking-tight">Time & Attendance Log</h1>
        <p class="text-sm text-slate-400">Track daily clock-ins, biometric logs, and geolocation entries</p>
      </div>
      <button class="px-4 py-2 bg-emerald-500 hover:bg-emerald-400 text-white font-medium text-sm rounded-lg shadow-lg shadow-emerald-500/20 transition-all">
        Clock In / Out
      </button>
    </div>

    <div class="glass-panel rounded-2xl overflow-hidden border border-slate-800">
      <table class="w-full text-left text-sm text-slate-300">
        <thead class="bg-slate-900/80 text-xs uppercase font-semibold text-slate-400 border-b border-slate-800">
          <tr>
            <th class="px-6 py-4">Employee</th>
            <th class="px-6 py-4">Date</th>
            <th class="px-6 py-4">Clock In</th>
            <th class="px-6 py-4">Clock Out</th>
            <th class="px-6 py-4">Status</th>
          </tr>
        </thead>
        <tbody class="divide-y divide-slate-800/60">
          <tr class="hover:bg-slate-800/30 transition-colors">
            <td class="px-6 py-4 font-semibold text-white">John Doe</td>
            <td class="px-6 py-4 font-mono text-xs text-slate-400">2026-07-27</td>
            <td class="px-6 py-4 text-emerald-400 font-mono">09:02 AM</td>
            <td class="px-6 py-4 text-slate-400 font-mono">06:05 PM</td>
            <td class="px-6 py-4">
              <span class="px-2.5 py-1 text-xs font-semibold rounded-full bg-emerald-500/10 text-emerald-400 border border-emerald-500/20">Present</span>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>
