<?php

namespace App\Http\Resources\v1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PayrollResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'title' => $this->title ?? "Payroll {$this->month}/{$this->year}",
            'month' => $this->month,
            'year' => $this->year,
            'status' => $this->status,
            'total_net_pay' => $this->total_net_pay ?? 0,
            'payslips_count' => $this->payslips_count ?? count($this->payslips ?? []),
            'created_at' => $this->created_at?->toDateTimeString(),
        ];
    }
}
