<?php

namespace App\Services;

use App\Repositories\AttendanceRepository;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Model;
use Carbon\Carbon;

class AttendanceService extends BaseService
{
    protected AttendanceRepository $attendanceRepository;

    public function __construct(AttendanceRepository $attendanceRepository)
    {
        $this->attendanceRepository = $attendanceRepository;
    }

    public function getAttendanceRecords(array $filters = [], int $perPage = 15): LengthAwarePaginator
    {
        return $this->attendanceRepository->getFilteredAttendance($filters, $perPage);
    }

    public function clockIn(int $employeeId, ?string $time = null, ?float $latitude = null, ?float $longitude = null): Model
    {
        $now = $time ? Carbon::parse($time) : Carbon::now();
        $date = $now->toDateString();

        return $this->attendanceRepository->create([
            'employee_id' => $employeeId,
            'date' => $date,
            'clock_in' => $now->toTimeString(),
            'status' => 'present',
            'latitude' => $latitude,
            'longitude' => $longitude,
        ]);
    }

    public function clockOut(int $attendanceId, ?string $time = null): Model
    {
        $now = $time ? Carbon::parse($time) : Carbon::now();

        return $this->attendanceRepository->update($attendanceId, [
            'clock_out' => $now->toTimeString(),
        ]);
    }
}
