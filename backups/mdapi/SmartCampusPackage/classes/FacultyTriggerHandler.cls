public with sharing class FacultyTriggerHandler {

    public static void beforeInsert(List<Faculty__c> facultyList) {

        for (Faculty__c f : facultyList) {

            if (String.isBlank(f.Email__c)) {
                f.addError('Faculty Email is required.');
            }

            if (f.Joining_Date__c != null &&
                f.Joining_Date__c > Date.today()) {
                f.addError('Joining Date cannot be in the future.');
            }

            if (f.Experience_Years__c != null &&
                f.Experience_Years__c < 0) {
                f.addError('Experience cannot be negative.');
            }
        }
    }

    public static void beforeUpdate(List<Faculty__c> facultyList) {

        for (Faculty__c f : facultyList) {

            if (String.isBlank(f.Email__c)) {
                f.addError('Faculty Email is required.');
            }

            if (f.Joining_Date__c != null &&
                f.Joining_Date__c > Date.today()) {
                f.addError('Joining Date cannot be in the future.');
            }

            if (f.Experience_Years__c != null &&
                f.Experience_Years__c < 0) {
                f.addError('Experience cannot be negative.');
            }
        }
    }
}