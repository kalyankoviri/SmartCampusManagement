/**
 * @description Trigger handler for Course_Subject__c validating subject codes, credits,
 *              marks, semester bounds, and active faculty assignment.
 */
public with sharing class CourseSubjectTriggerHandler extends TriggerHandler {

    /**
     * @description Initializes handler with a loop limit suitable for bulk and multi-step operations.
     */
    public CourseSubjectTriggerHandler() {
        this.setMaxLoopCount(25);
    }

    /**
     * @description Validates course subjects before insert.
     */
    protected override void beforeInsert() {
        validateSubjects((List<Course_Subject__c>) Trigger.new);
    }

    /**
     * @description Validates course subjects before update.
     */
    protected override void beforeUpdate() {
        validateSubjects((List<Course_Subject__c>) Trigger.new);
    }

    private static void validateSubjects(List<Course_Subject__c> subjects) {
        if (subjects == null || subjects.isEmpty()) {
            return;
        }

        for (Course_Subject__c s : subjects) {
            if (String.isBlank(s.Subject_Code__c)) {
                s.addError('Subject Code is required.');
            }

            if (String.isBlank(s.Subject_Name__c)) {
                s.addError('Subject Name is required.');
            }

            if (s.Credits__c == null || s.Credits__c <= 0) {
                s.addError('Credits must be greater than zero.');
            }

            if (s.Maximum_Marks__c == null || s.Maximum_Marks__c <= 0) {
                s.addError('Maximum Marks must be greater than zero.');
            }

            if (s.Passing_Marks__c == null || s.Passing_Marks__c <= 0) {
                s.addError('Passing Marks must be greater than zero.');
            }

            if (
                s.Maximum_Marks__c != null &&
                s.Passing_Marks__c != null &&
                s.Passing_Marks__c > s.Maximum_Marks__c
            ) {
                s.addError('Passing Marks cannot exceed Maximum Marks.');
            }

            if (
                s.Semester_Number__c == null ||
                s.Semester_Number__c < 1 ||
                s.Semester_Number__c > 8
            ) {
                s.addError('Semester Number must be between 1 and 8.');
            }

            if (s.Status__c == 'Active' && s.Faculty__c == null) {
                s.addError('Faculty is required for active subjects.');
            }
        }
    }
}
