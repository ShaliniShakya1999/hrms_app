<?php

namespace App\Http\Controllers\Api\v1;

use App\Http\Controllers\Controller;
use App\Http\Resources\v1\AttendanceResource;
use App\Services\AttendanceService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class AttendanceController extends Controller
{
    protected AttendanceService $attendanceService;

    public function __construct(AttendanceService $attendanceService)
    {
        $this->attendanceService = $attendanceService;
    }

    public function index(Request $request): AnonymousResourceCollection
    {
        $filters = $request->only(['employee_id', 'date', 'start_date', 'end_date', 'status']);
        $records = $this->attendanceService->getAttendanceRecords($filters, $request->input('per_page', 15));

        return AttendanceResource::collection($records);
    }

    public function clockIn(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'employee_id' => 'required|integer',
            'time' => 'nullable|date_format:Y-m-d H:i:s',
            'latitude' => 'nullable|numeric',
            'longitude' => 'nullable|numeric',
        ]);

        $record = $this->attendanceService->clockIn(
            $validated['employee_id'],
            $validated['time'] ?? null,
            $validated['latitude'] ?? null,
            $validated['longitude'] ?? null
        );

        return response()->json([
            'message' => 'Clock-in recorded successfully',
            'attendance' => new AttendanceResource($record),
        ], 201);
    }

    public function clockOut(Request $request, int $id): JsonResponse
    {
        $validated = $request->validate([
            'time' => 'nullable|date_format:Y-m-d H:i:s',
        ]);

        $record = $this->attendanceService->clockOut($id, $validated['time'] ?? null);

        return response()->json([
            'message' => 'Clock-out recorded successfully',
            'attendance' => new AttendanceResource($record),
        ]);
    }
}
