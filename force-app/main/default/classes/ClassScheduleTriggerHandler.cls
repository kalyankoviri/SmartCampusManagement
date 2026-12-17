public with sharing class ClassScheduleTriggerHandler {

    public static void beforeInsert(List<Class_Schedule__c> schedules) {
        validateSchedules(schedules);
    }

    public static void beforeUpdate(List<Class_Schedule__c> schedules) {
        validateSchedules(schedules);
    }

    private static void validateSchedules(List<Class_Schedule__c> schedules) {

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

            if (s.Schedule_Status__c == '- Scheduled') {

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
