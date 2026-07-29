<?php

namespace App\Repositories;

use App\Models\LeaveApplication;
use Illuminate\Pagination\LengthAwarePaginator;

class LeaveRepository extends BaseRepository
{
    public function __construct(LeaveApplication $model)
    {
        parent::__construct($model);
    }

    public function getFilteredLeaves(array $filters = [], int $perPage = 15): LengthAwarePaginator
    {
        $query = $this->model->with(['employee.user', 'leaveType']);

        if (!empty($filters['employee_id'])) {
            $query->where('employee_id', $filters['employee_id']);
        }

        if (!empty($filters['status'])) {
            $query->where('status', $filters['status']);
        }

        if (!empty($filters['leave_type_id'])) {
            $query->where('leave_type_id', $filters['leave_type_id']);
        }

        return $query->latest()->paginate($perPage);
    }
}
