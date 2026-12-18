/**
 * @description Trigger handler for Course__c validating course code, fee, duration, and seats.
 */
public with sharing class CourseTriggerHandler extends TriggerHandler {

    /**
     * @description Validates courses before insert.
     */
    protected override void beforeInsert() {
        validateCourses((List<Course__c>) Trigger.new);
    }

    /**
     * @description Validates courses before update.
     */
    protected override void beforeUpdate() {
        validateCourses((List<Course__c>) Trigger.new);
    }

    private static void validateCourses(List<Course__c> courses) {
        if (courses == null || courses.isEmpty()) {
            return;
        }

        for (Course__c c : courses) {
            if (String.isBlank(c.Course_Code__c)) {
                c.addError('Course Code is required.');
            }

            if (c.Course_Fee__c != null && c.Course_Fee__c < 0) {
                c.addError('Course Fee cannot be negative.');
            }

            if (c.Course_Duration__c == null || c.Course_Duration__c <= 0) {
                c.addError('Course Duration must be greater than zero.');
            }

            if (c.Total_Seats__c == null || c.Total_Seats__c <= 0) {
                c.addError('Total Seats must be greater than zero.');
            }
        }
    }
}
