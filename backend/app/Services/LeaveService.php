<?php

namespace App\Services;

use App\Repositories\LeaveRepository;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Model;

class LeaveService extends BaseService
{
    protected LeaveRepository $leaveRepository;

    public function __construct(LeaveRepository $leaveRepository)
    {
        $this->leaveRepository = $leaveRepository;
    }

    public function getLeaves(array $filters = [], int $perPage = 15): LengthAwarePaginator
    {
        return $this->leaveRepository->getFilteredLeaves($filters, $perPage);
    }

    public function applyLeave(array $data): Model
    {
        $data['status'] = 'pending';
        return $this->leaveRepository->create($data);
    }

    public function approveLeave(int|string $id, int|string $approvedBy): Model
    {
        return $this->leaveRepository->update($id, [
            'status' => 'approved',
            'approved_by' => $approvedBy,
        ]);
    }

    public function rejectLeave(int|string $id, string $reason): Model
    {
        return $this->leaveRepository->update($id, [
            'status' => 'rejected',
            'rejection_reason' => $reason,
        ]);
    }
}
