<?php

namespace App\Services;

use App\Repositories\EmployeeRepository;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Model;

class EmployeeService extends BaseService
{
    protected EmployeeRepository $employeeRepository;

    public function __construct(EmployeeRepository $employeeRepository)
    {
        $this->employeeRepository = $employeeRepository;
    }

    public function getEmployees(array $filters = [], int $perPage = 15): LengthAwarePaginator
    {
        return $this->employeeRepository->getFilteredEmployees($filters, $perPage);
    }

    public function getEmployeeById(int|string $id): ?Model
    {
        return $this->employeeRepository->find($id);
    }

    public function createEmployee(array $data): Model
    {
        return $this->employeeRepository->create($data);
    }

    public function updateEmployee(int|string $id, array $data): Model
    {
        return $this->employeeRepository->update($id, $data);
    }

    public function deleteEmployee(int|string $id): bool
    {
        return $this->employeeRepository->delete($id);
    }
}
