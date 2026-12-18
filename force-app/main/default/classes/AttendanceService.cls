/**
 * @description Business logic service for bulk attendance recording, student attendance
 *              percentage calculation, and low-attendance alert generation.
 * @author Smart Campus Engineering
 * @group Services
 */
public with sharing class AttendanceService {

    /**
     * @description Retrieves attendance records for students wrapped as DTOs.
     * @param studentIds Set of Student__c Ids.
     * @param startDate Optional inclusive start date.
     * @param endDate Optional inclusive end date.
     * @return List of CampusWrappers.AttendanceWrapper DTOs.
     */
    public static List<CampusWrappers.AttendanceWrapper> getStudentAttendance(
        Set<Id> studentIds,
        Date startDate,
        Date endDate
    ) {
        List<Attendance__c> records = CampusSelector.getAttendanceByStudentIds(
            studentIds,
            startDate,
            endDate
        );
        List<CampusWrappers.AttendanceWrapper> wrappers = new List<CampusWrappers.AttendanceWrapper>();
        for (Attendance__c att : records) {
            wrappers.add(new CampusWrappers.AttendanceWrapper(att));
        }
        return wrappers;
    }

    /**
     * @description Validates and inserts Attendance__c records in bulk, preventing duplicate
     *              entries for the same student, class schedule, and date.
     * @param attendanceRecords List of Attendance__c records to insert.
     * @return List of inserted Attendance__c records.
     */
    public static List<Attendance__c> recordBulkAttendance(List<Attendance__c> attendanceRecords) {
        if (attendanceRecords == null || attendanceRecords.isEmpty()) {
            return new List<Attendance__c>();
        }

        Set<Id> studentIds = new Set<Id>();
        Set<Id> scheduleIds = new Set<Id>();
        Set<Date> dates = new Set<Date>();

        for (Attendance__c att : attendanceRecords) {
            if (att.Attendance_Date__c == null) {
                att.Attendance_Date__c = Date.today();
            }
            if (String.isBlank(att.Attendance_Method__c)) {
                att.Attendance_Method__c = CampusConstants.ATTENDANCE_METHOD_MANUAL;
            }
            if (att.Student__c == null || att.Class_Schedule__c == null || String.isBlank(att.Attendance_Status__c)) {
                throw new CampusException.ValidationException(
                    'Student, Class Schedule, and Attendance Status are required.'
                );
            }
            studentIds.add(att.Student__c);
            scheduleIds.add(att.Class_Schedule__c);
            dates.add(att.Attendance_Date__c);
        }

        Set<String> existingKeys = new Set<String>();
        for (Attendance__c existing : [
            SELECT Id, Student__c, Class_Schedule__c, Attendance_Date__c
            FROM Attendance__c
            WHERE Student__c IN :studentIds
              AND Class_Schedule__c IN :scheduleIds
              AND Attendance_Date__c IN :dates
            WITH USER_MODE
        ]) {
            existingKeys.add(buildAttendanceKey(
                existing.Student__c,
                existing.Class_Schedule__c,
                existing.Attendance_Date__c
            ));
        }

        Set<String> incomingKeys = new Set<String>();
        for (Attendance__c att : attendanceRecords) {
            String key = buildAttendanceKey(
                att.Student__c,
                att.Class_Schedule__c,
                att.Attendance_Date__c
            );
            if (existingKeys.contains(key) || incomingKeys.contains(key)) {
                throw new CampusException.ValidationException(
                    'Duplicate attendance record detected for student, class schedule, and date.'
                );
            }
            incomingKeys.add(key);
        }

        List<SObject> sanitized = CampusSecurityUtil.enforceCreatable(attendanceRecords);
        insert sanitized;
        CampusLogger.info(
            'AttendanceService.recordBulkAttendance',
            'Recorded ' + sanitized.size() + ' attendance record(s).'
        );
        return (List<Attendance__c>) sanitized;
    }

    /**
     * @description Calculates attendance percentage per student over an optional date range.
     *              Present and Late count as 1.0, Half Day as 0.5, Absent as 0.0,
     *              and Excused sessions are excluded from the denominator.
     * @param studentIds Set of Student__c Ids.
     * @param startDate Optional inclusive start date.
     * @param endDate Optional inclusive end date.
     * @return Map of Student__c Id to attendance percentage (0.00 - 100.00).
     */
    public static Map<Id, Decimal> calculateAttendancePercentages(
        Set<Id> studentIds,
        Date startDate,
        Date endDate
    ) {
        Map<Id, Decimal> percentages = new Map<Id, Decimal>();
        if (studentIds == null || studentIds.isEmpty()) {
            return percentages;
        }

        Map<Id, Decimal> attendedByStudent = new Map<Id, Decimal>();
        Map<Id, Integer> totalByStudent = new Map<Id, Integer>();

        for (Attendance__c att : CampusSelector.getAttendanceByStudentIds(studentIds, startDate, endDate)) {
            if (att.Attendance_Status__c == CampusConstants.ATTENDANCE_EXCUSED) {
                continue;
            }
            Integer total = totalByStudent.containsKey(att.Student__c)
                ? totalByStudent.get(att.Student__c)
                : 0;
            totalByStudent.put(att.Student__c, total + 1);

            Decimal unit = 0;
            if (att.Attendance_Status__c == CampusConstants.ATTENDANCE_PRESENT
                || att.Attendance_Status__c == CampusConstants.ATTENDANCE_LATE) {
                unit = 1.0;
            } else if (att.Attendance_Status__c == CampusConstants.ATTENDANCE_HALF_DAY) {
                unit = 0.5;
            }
            Decimal currentAttended = attendedByStudent.containsKey(att.Student__c)
                ? attendedByStudent.get(att.Student__c)
                : 0;
            attendedByStudent.put(att.Student__c, currentAttended + unit);
        }

        for (Id sid : studentIds) {
            Integer total = totalByStudent.containsKey(sid) ? totalByStudent.get(sid) : 0;
            if (total == 0) {
                percentages.put(sid, 0.0);
            } else {
                Decimal pct = (attendedByStudent.get(sid) / Decimal.valueOf(total)) * 100;
                percentages.put(sid, pct.setScale(2, RoundingMode.HALF_UP));
            }
        }
        return percentages;
    }

    /**
     * @description Generates Notification__c low-attendance alerts for students whose
     *              attendance percentage is below CampusConstants.MIN_ATTENDANCE_PERCENTAGE.
     * @param studentIds Set of Student__c Ids to evaluate.
     * @return List of inserted Notification__c alert records.
     */
    public static List<Notification__c> generateLowAttendanceAlerts(Set<Id> studentIds) {
        if (studentIds == null || studentIds.isEmpty()) {
            return new List<Notification__c>();
        }

        // Only evaluate students that actually have non-excused attendance records
        Set<Id> studentsWithRecords = new Set<Id>();
        for (Attendance__c att : CampusSelector.getAttendanceByStudentIds(studentIds, null, null)) {
            if (att.Attendance_Status__c != CampusConstants.ATTENDANCE_EXCUSED) {
                studentsWithRecords.add(att.Student__c);
            }
        }
        if (studentsWithRecords.isEmpty()) {
            return new List<Notification__c>();
        }

        Map<Id, Decimal> percentages = calculateAttendancePercentages(studentsWithRecords, null, null);
        List<Notification__c> alerts = new List<Notification__c>();

        for (Id sid : studentsWithRecords) {
            Decimal pct = percentages.get(sid);
            if (pct != null && pct < CampusConstants.MIN_ATTENDANCE_PERCENTAGE) {
                alerts.add(new Notification__c(
                    Name = 'Low Attendance Alert',
                    Student__c = sid,
                    Notification_Title__c = 'Low Attendance Warning',
                    Message__c = 'Your current attendance is ' + pct
                        + '%, which is below the required '
                        + CampusConstants.MIN_ATTENDANCE_PERCENTAGE + '% threshold.',
                    Channel__c = CampusConstants.NOTIFICATION_CHANNEL_IN_APP,
                    Notification_Type__c = CampusConstants.NOTIFICATION_TYPE_ATTENDANCE,
                    Priority__c = CampusConstants.NOTIFICATION_PRIORITY_HIGH,
                    Status__c = CampusConstants.NOTIFICATION_STATUS_SENT,
                    Sent_Date__c = Datetime.now().addSeconds(-1)
                ));
            }
        }

        if (alerts.isEmpty()) {
            return new List<Notification__c>();
        }

        List<SObject> sanitized = CampusSecurityUtil.enforceCreatable(alerts);
        insert sanitized;
        CampusLogger.info(
            'AttendanceService.generateLowAttendanceAlerts',
            'Generated ' + sanitized.size() + ' low-attendance alert(s).'
        );
        return (List<Notification__c>) sanitized;
    }

    /**
     * @description After-trigger helper that evaluates low-attendance alerts for students
     *              who had Absent or Half Day attendance recorded.
     * @param newRecords List of newly inserted or updated Attendance__c records.
     */
    public static void evaluateLowAttendanceAfterInsert(List<Attendance__c> newRecords) {
        if (newRecords == null || newRecords.isEmpty()) {
            return;
        }
        Set<Id> studentIds = new Set<Id>();
        for (Attendance__c att : newRecords) {
            if (att.Student__c != null && (
                att.Attendance_Status__c == CampusConstants.ATTENDANCE_ABSENT
                || att.Attendance_Status__c == CampusConstants.ATTENDANCE_HALF_DAY
            )) {
                studentIds.add(att.Student__c);
            }
        }
        if (!studentIds.isEmpty()) {
            generateLowAttendanceAlerts(studentIds);
        }
    }

    private static String buildAttendanceKey(Id studentId, Id scheduleId, Date attDate) {
        return String.valueOf(studentId) + '-' + String.valueOf(scheduleId) + '-' + String.valueOf(attDate);
    }
}
