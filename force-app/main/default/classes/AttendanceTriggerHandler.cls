/**
 * @description Trigger handler for Attendance__c enforcing duplicate attendance prevention
 *              and post-commit attendance alert/rollup orchestration.
 */
public with sharing class AttendanceTriggerHandler extends TriggerHandler {

    /**
     * @description Validates incoming attendance records before insert.
     */
    protected override void beforeInsert() {
        preventDuplicateAttendance((List<Attendance__c>) Trigger.new);
    }

    /**
     * @description Validates updated attendance records before update.
     */
    protected override void beforeUpdate() {
        preventDuplicateAttendance((List<Attendance__c>) Trigger.new);
    }

    /**
     * @description Evaluates low-attendance thresholds and generates alerts after insert.
     */
    protected override void afterInsert() {
        AttendanceService.evaluateLowAttendanceAfterInsert((List<Attendance__c>) Trigger.new);
    }

    /**
     * @description Prevents duplicate attendance records for the same student, class schedule, and date.
     * @param records Incoming Attendance__c records.
     */
    @TestVisible
    private static void preventDuplicateAttendance(List<Attendance__c> records) {
        if (records == null || records.isEmpty()) {
            return;
        }

        Set<Id> studentIds = new Set<Id>();
        Set<Id> scheduleIds = new Set<Id>();
        Set<Date> attendanceDates = new Set<Date>();

        for (Attendance__c a : records) {
            if (
                a.Student__c != null &&
                a.Class_Schedule__c != null &&
                a.Attendance_Date__c != null
            ) {
                studentIds.add(a.Student__c);
                scheduleIds.add(a.Class_Schedule__c);
                attendanceDates.add(a.Attendance_Date__c);
            }
        }

        if (studentIds.isEmpty()) {
            return;
        }

        Map<String, Id> existing = new Map<String, Id>();

        for (Attendance__c a : [
            SELECT Id, Student__c, Class_Schedule__c, Attendance_Date__c
            FROM Attendance__c
            WHERE Student__c IN :studentIds
            AND Class_Schedule__c IN :scheduleIds
            AND Attendance_Date__c IN :attendanceDates
            WITH USER_MODE
        ]) {
            String key = a.Student__c + '-' + a.Class_Schedule__c + '-' + a.Attendance_Date__c;
            existing.put(key, a.Id);
        }

        Set<String> incoming = new Set<String>();

        for (Attendance__c a : records) {
            if (
                a.Student__c == null ||
                a.Class_Schedule__c == null ||
                a.Attendance_Date__c == null
            ) {
                continue;
            }

            String key = a.Student__c + '-' + a.Class_Schedule__c + '-' + a.Attendance_Date__c;

            if (
                incoming.contains(key) ||
                (existing.containsKey(key) && existing.get(key) != a.Id)
            ) {
                a.addError(
                    'Duplicate attendance already exists for this student, class schedule and date.'
                );
            } else {
                incoming.add(key);
            }
        }
    }
}
