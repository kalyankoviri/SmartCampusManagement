/**
 * @description Trigger handler for Student__c validating required student email.
 */
public with sharing class StudentTriggerHandler extends TriggerHandler {

    /**
     * @description Validates student records before insert.
     */
    protected override void beforeInsert() {
        validateStudents((List<Student__c>) Trigger.new);
    }

    /**
     * @description Validates student records before update.
     */
    protected override void beforeUpdate() {
        validateStudents((List<Student__c>) Trigger.new);
    }

    private static void validateStudents(List<Student__c> students) {
        for (Student__c s : students) {
            if (String.isBlank(s.Email__c)) {
                s.addError('Student Email is required.');
            }
        }
    }
}
