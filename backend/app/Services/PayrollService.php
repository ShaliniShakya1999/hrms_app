<?php

namespace App\Services;

use App\Repositories\PayrollRepository;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Model;

class PayrollService extends BaseService
{
    protected PayrollRepository $payrollRepository;

    public function __construct(PayrollRepository $payrollRepository)
    {
        $this->payrollRepository = $payrollRepository;
    }

    public function getPayrolls(array $filters = [], int $perPage = 15): LengthAwarePaginator
    {
        return $this->payrollRepository->getFilteredPayrolls($filters, $perPage);
    }

    public function createPayrollRun(array $data): Model
    {
        return $this->payrollRepository->create($data);
    }
}
