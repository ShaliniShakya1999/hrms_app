<?php

namespace App\Http\Resources\v1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class AttendanceResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'employee_id' => $this->employee_id,
            'employee_name' => $this->employee?->name ?? $this->employee?->user?->name,
            'date' => $this->date,
            'clock_in' => $this->clock_in,
            'clock_out' => $this->clock_out,
            'status' => $this->status,
            'late_minutes' => $this->late_minutes ?? 0,
            'early_leaving' => $this->early_leaving ?? 0,
            'overtime' => $this->overtime ?? 0,
        ];
    }
}
