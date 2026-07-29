<?php

namespace App\Http\Resources\v1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class EmployeeResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'employee_id' => $this->employee_id,
            'name' => $this->name ?? $this->user?->name,
            'email' => $this->email ?? $this->user?->email,
            'phone' => $this->phone,
            'department' => $this->whenLoaded('department', fn() => $this->department?->name),
            'designation' => $this->whenLoaded('designation', fn() => $this->designation?->name),
            'branch' => $this->whenLoaded('branch', fn() => $this->branch?->name),
            'joining_date' => $this->joining_date,
            'status' => $this->is_active ? 'active' : 'inactive',
        ];
    }
}
