<?php

namespace App\Repositories;

use App\Models\PayrollRun;
use Illuminate\Pagination\LengthAwarePaginator;

class PayrollRepository extends BaseRepository
{
    public function __construct(PayrollRun $model)
    {
        parent::__construct($model);
    }

    public function getFilteredPayrolls(array $filters = [], int $perPage = 15): LengthAwarePaginator
    {
        $query = $this->model->with(['payslips.employee.user']);

        if (!empty($filters['status'])) {
            $query->where('status', $filters['status']);
        }

        if (!empty($filters['month'])) {
            $query->where('month', $filters['month']);
        }

        if (!empty($filters['year'])) {
            $query->where('year', $filters['year']);
        }

        return $query->latest()->paginate($perPage);
    }
}
