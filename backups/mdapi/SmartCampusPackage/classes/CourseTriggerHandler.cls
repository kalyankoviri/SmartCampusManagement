public with sharing class CourseTriggerHandler {

    public static void beforeInsert(List<Course__c> courses) {

        for (Course__c c : courses) {

            if (String.isBlank(c.Course_Code__c)) {
                c.addError('Course Code is required.');
            }

            if (c.Course_Fee__c != null &&
                c.Course_Fee__c < 0) {
                c.addError('Course Fee cannot be negative.');
            }

            if (c.Course_Duration__c == null ||
                c.Course_Duration__c <= 0) {
                c.addError('Course Duration must be greater than zero.');
            }

            if (c.Total_Seats__c == null ||
                c.Total_Seats__c <= 0) {
                c.addError('Total Seats must be greater than zero.');
            }
        }
    }

    public static void beforeUpdate(List<Course__c> courses) {

        for (Course__c c : courses) {

            if (String.isBlank(c.Course_Code__c)) {
                c.addError('Course Code is required.');
            }

            if (c.Course_Fee__c != null &&
                c.Course_Fee__c < 0) {
                c.addError('Course Fee cannot be negative.');
            }

            if (c.Course_Duration__c == null ||
                c.Course_Duration__c <= 0) {
                c.addError('Course Duration must be greater than zero.');
            }

            if (c.Total_Seats__c == null ||
                c.Total_Seats__c <= 0) {
                c.addError('Total Seats must be greater than zero.');
            }
        }
    }
}