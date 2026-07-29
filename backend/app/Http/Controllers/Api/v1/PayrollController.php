<?php

namespace App\Http\Controllers\Api\v1;

use App\Http\Controllers\Controller;
use App\Http\Resources\v1\PayrollResource;
use App\Services\PayrollService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class PayrollController extends Controller
{
    protected PayrollService $payrollService;

    public function __construct(PayrollService $payrollService)
    {
        $this->payrollService = $payrollService;
    }

    public function index(Request $request): AnonymousResourceCollection
    {
        $filters = $request->only(['status', 'month', 'year']);
        $payrolls = $this->payrollService->getPayrolls($filters, $request->input('per_page', 15));

        return PayrollResource::collection($payrolls);
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'month' => 'required|integer|between:1,12',
            'year' => 'required|integer|digits:4',
            'title' => 'nullable|string',
        ]);

        $payroll = $this->payrollService->createPayrollRun($validated);

        return response()->json([
            'message' => 'Payroll run created successfully',
            'payroll' => new PayrollResource($payroll),
        ], 201);
    }
}
