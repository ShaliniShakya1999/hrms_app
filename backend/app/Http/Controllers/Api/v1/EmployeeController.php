<?php

namespace App\Http\Controllers\Api\v1;

use App\Http\Controllers\Controller;
use App\Http\Resources\v1\EmployeeResource;
use App\Services\EmployeeService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class EmployeeController extends Controller
{
    protected EmployeeService $employeeService;

    public function __construct(EmployeeService $employeeService)
    {
        $this->employeeService = $employeeService;
    }

    public function index(Request $request): AnonymousResourceCollection
    {
        $filters = $request->only(['search', 'department_id', 'designation_id', 'branch_id']);
        $employees = $this->employeeService->getEmployees($filters, $request->input('per_page', 15));

        return EmployeeResource::collection($employees);
    }

    public function show(int|string $id): JsonResponse
    {
        $employee = $this->employeeService->getEmployeeById($id);
        if (!$employee) {
            return response()->json(['message' => 'Employee not found'], 404);
        }

        return response()->json([
            'employee' => new EmployeeResource($employee),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|email|unique:employees,email',
            'phone' => 'nullable|string',
            'department_id' => 'nullable|integer',
            'designation_id' => 'nullable|integer',
            'branch_id' => 'nullable|integer',
            'joining_date' => 'nullable|date',
        ]);

        $employee = $this->employeeService->createEmployee($validated);

        return response()->json([
            'message' => 'Employee created successfully',
            'employee' => new EmployeeResource($employee),
        ], 201);
    }

    public function update(Request $request, int|string $id): JsonResponse
    {
        $validated = $request->validate([
            'name' => 'sometimes|string|max:255',
            'email' => 'sometimes|email',
            'phone' => 'nullable|string',
            'department_id' => 'nullable|integer',
            'designation_id' => 'nullable|integer',
            'branch_id' => 'nullable|integer',
            'joining_date' => 'nullable|date',
        ]);

        $employee = $this->employeeService->updateEmployee($id, $validated);

        return response()->json([
            'message' => 'Employee updated successfully',
            'employee' => new EmployeeResource($employee),
        ]);
    }

    public function destroy(int|string $id): JsonResponse
    {
        $this->employeeService->deleteEmployee($id);

        return response()->json([
            'message' => 'Employee deleted successfully',
        ]);
    }
}
