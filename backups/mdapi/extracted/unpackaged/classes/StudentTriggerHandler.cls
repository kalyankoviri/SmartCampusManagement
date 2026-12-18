public with sharing class StudentTriggerHandler {

    public static void beforeInsert(List<Student__c> students) {
        for (Student__c s : students) {
            if (String.isBlank(s.Email__c)) {
                s.addError('Student Email is required.');
            }
        }
    }

    public static void beforeUpdate(List<Student__c> students, Map<Id, Student__c> oldMap) {
        for (Student__c s : students) {
            if (String.isBlank(s.Email__c)) {
                s.addError('Student Email is required.');
            }
        }
    }
}