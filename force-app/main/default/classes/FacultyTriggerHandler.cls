/**
 * @description Trigger handler for Faculty__c validating email, joining date, and experience.
 */
public with sharing class FacultyTriggerHandler extends TriggerHandler {

    /**
     * @description Validates faculty records before insert.
     */
    protected override void beforeInsert() {
        validateFaculty((List<Faculty__c>) Trigger.new);
    }

    /**
     * @description Validates faculty records before update.
     */
    protected override void beforeUpdate() {
        validateFaculty((List<Faculty__c>) Trigger.new);
    }

    private static void validateFaculty(List<Faculty__c> facultyList) {
        if (facultyList == null || facultyList.isEmpty()) {
            return;
        }

        for (Faculty__c f : facultyList) {
            if (String.isBlank(f.Email__c)) {
                f.addError('Faculty Email is required.');
            }

            if (f.Joining_Date__c != null && f.Joining_Date__c > Date.today()) {
                f.addError('Joining Date cannot be in the future.');
            }

            if (f.Experience_Years__c != null && f.Experience_Years__c < 0) {
                f.addError('Experience cannot be negative.');
            }
        }
    }
}
