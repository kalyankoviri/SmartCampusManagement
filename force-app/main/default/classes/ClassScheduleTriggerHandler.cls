/**
 * @description Trigger handler for Class_Schedule__c validating schedule dates, times,
 *              and required faculty/classroom assignments.
 */
public with sharing class ClassScheduleTriggerHandler extends TriggerHandler {

    /**
     * @description Initializes handler with a loop limit suitable for bulk and multi-step operations.
     */
    public ClassScheduleTriggerHandler() {
        this.setMaxLoopCount(25);
    }

    /**
     * @description Validates class schedules before insert.
     */
    protected override void beforeInsert() {
        validateSchedules((List<Class_Schedule__c>) Trigger.new);
    }

    /**
     * @description Validates class schedules before update.
     */
    protected override void beforeUpdate() {
        validateSchedules((List<Class_Schedule__c>) Trigger.new);
    }

    private static void validateSchedules(List<Class_Schedule__c> schedules) {
        if (schedules == null || schedules.isEmpty()) {
            return;
        }

        for (Class_Schedule__c s : schedules) {
            if (s.Class_Date__c == null) {
                s.addError('Class Date is required.');
            }

            if (String.isBlank(s.Day_of_Week__c)) {
                s.addError('Day of Week is required.');
            }

            if (s.Start_Time__c == null) {
                s.addError('Start Time is required.');
            }

            if (s.End_Time__c == null) {
                s.addError('End Time is required.');
            }

            if (s.Start_Time__c != null && s.End_Time__c != null) {
                Integer startTime =
                    s.Start_Time__c.hour() * 3600000 +
                    s.Start_Time__c.minute() * 60000 +
                    s.Start_Time__c.second() * 1000 +
                    s.Start_Time__c.millisecond();

                Integer endTime =
                    s.End_Time__c.hour() * 3600000 +
                    s.End_Time__c.minute() * 60000 +
                    s.End_Time__c.second() * 1000 +
                    s.End_Time__c.millisecond();

                if (endTime <= startTime) {
                    s.addError('End Time must be later than Start Time.');
                }
            }

            if (s.Schedule_Status__c == 'Scheduled') {
                if (s.Faculty__c == null) {
                    s.addError('Faculty is required for scheduled classes.');
                }

                if (String.isBlank(s.Classroom__c)) {
                    s.addError('Classroom is required for scheduled classes.');
                }
            }
        }
    }
}
