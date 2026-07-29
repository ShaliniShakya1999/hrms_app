<?php

namespace App\Http\Controllers\Api\v1;

use App\Http\Controllers\Controller;
use App\Http\Resources\v1\LeaveResource;
use App\Services\LeaveService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class LeaveController extends Controller
{
    protected LeaveService $leaveService;

    public function __construct(LeaveService $leaveService)
    {
        $this->leaveService = $leaveService;
    }

    public function index(Request $request): AnonymousResourceCollection
    {
        $filters = $request->only(['employee_id', 'status', 'leave_type_id']);
        $leaves = $this->leaveService->getLeaves($filters, $request->input('per_page', 15));

        return LeaveResource::collection($leaves);
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'employee_id' => 'required|integer',
            'leave_type_id' => 'required|integer',
            'start_date' => 'required|date',
            'end_date' => 'required|date|after_or_equal:start_date',
            'reason' => 'nullable|string',
        ]);

        $leave = $this->leaveService->applyLeave($validated);

        return response()->json([
            'message' => 'Leave application submitted',
            'leave' => new LeaveResource($leave),
        ], 201);
    }

    public function approve(Request $request, int|string $id): JsonResponse
    {
        $leave = $this->leaveService->approveLeave($id, $request->user()->id);

        return response()->json([
            'message' => 'Leave application approved',
            'leave' => new LeaveResource($leave),
        ]);
    }

    public function reject(Request $request, int|string $id): JsonResponse
    {
        $validated = $request->validate([
            'reason' => 'required|string',
        ]);

        $leave = $this->leaveService->rejectLeave($id, $validated['reason']);

        return response()->json([
            'message' => 'Leave application rejected',
            'leave' => new LeaveResource($leave),
        ]);
    }
}
