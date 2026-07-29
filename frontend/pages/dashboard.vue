<template>
  <div class="space-y-8">
    <!-- Header -->
    <div class="flex items-center justify-between">
      <div>
        <h1 class="text-3xl font-extrabold tracking-tight text-white">Enterprise Overview</h1>
        <p class="text-sm text-slate-400 mt-1">Real-time metrics from Laravel Sanctum REST API backend</p>
      </div>
      <div class="flex gap-3">
        <button class="px-4 py-2 rounded-lg bg-sky-500 hover:bg-sky-400 font-medium text-sm text-white shadow-lg shadow-sky-500/20 transition-all flex items-center gap-2">
          <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"/></svg>
          Quick Action
        </button>
      </div>
    </div>

    <!-- Analytics Stats Cards -->
    <div class="grid grid-cols-1 md:grid-cols-4 gap-6">
      <div class="glass-panel rounded-2xl p-6 relative overflow-hidden group hover:border-sky-500/30 transition-all">
        <div class="flex items-center justify-between text-slate-400 mb-3">
          <span class="text-xs font-semibold uppercase tracking-wider">Total Employees</span>
          <span class="p-2 rounded-lg bg-sky-500/10 text-sky-400">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z"/></svg>
          </span>
        </div>
        <p class="text-3xl font-bold text-white tracking-tight">1,248</p>
        <p class="text-xs text-emerald-400 mt-2 flex items-center gap-1 font-medium">
          ↑ +12% from last month
        </p>
      </div>

      <div class="glass-panel rounded-2xl p-6 relative overflow-hidden group hover:border-emerald-500/30 transition-all">
        <div class="flex items-center justify-between text-slate-400 mb-3">
          <span class="text-xs font-semibold uppercase tracking-wider">Present Today</span>
          <span class="p-2 rounded-lg bg-emerald-500/10 text-emerald-400">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>
          </span>
        </div>
        <p class="text-3xl font-bold text-white tracking-tight">1,180</p>
        <p class="text-xs text-slate-400 mt-2 font-medium">
          94.5% Attendance Rate
        </p>
      </div>

      <div class="glass-panel rounded-2xl p-6 relative overflow-hidden group hover:border-amber-500/30 transition-all">
        <div class="flex items-center justify-between text-slate-400 mb-3">
          <span class="text-xs font-semibold uppercase tracking-wider">Pending Leaves</span>
          <span class="p-2 rounded-lg bg-amber-500/10 text-amber-400">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>
          </span>
        </div>
        <p class="text-3xl font-bold text-white tracking-tight">24</p>
        <p class="text-xs text-amber-400 mt-2 font-medium">
          Requires Approval
        </p>
      </div>

      <div class="glass-panel rounded-2xl p-6 relative overflow-hidden group hover:border-purple-500/30 transition-all">
        <div class="flex items-center justify-between text-slate-400 mb-3">
          <span class="text-xs font-semibold uppercase tracking-wider">Monthly Payroll</span>
          <span class="p-2 rounded-lg bg-purple-500/10 text-purple-400">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>
          </span>
        </div>
        <p class="text-3xl font-bold text-white tracking-tight">$384,500</p>
        <p class="text-xs text-emerald-400 mt-2 font-medium">
          Processed for current cycle
        </p>
      </div>
    </div>
  </div>
</template>
