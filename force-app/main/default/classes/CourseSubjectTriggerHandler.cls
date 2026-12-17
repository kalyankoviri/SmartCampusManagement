
public with sharing class CourseSubjectTriggerHandler {

    public static void beforeInsert(List<Course_Subject__c> subjects) {
        validateSubjects(subjects);
    }

    public static void beforeUpdate(List<Course_Subject__c> subjects) {
        validateSubjects(subjects);
    }

    private static void validateSubjects(List<Course_Subject__c> subjects) {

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

            if (s.Maximum_Marks__c != null &&
                s.Passing_Marks__c != null &&
                s.Passing_Marks__c > s.Maximum_Marks__c) {
                s.addError('Passing Marks cannot exceed Maximum Marks.');
            }

            if (s.Semester_Number__c == null ||
                s.Semester_Number__c < 1 ||
                s.Semester_Number__c > 8) {
                s.addError('Semester Number must be between 1 and 8.');
            }

            if (s.Status__c == '- Active' && s.Faculty__c == null) {
                s.addError('Faculty is required for active subjects.');
            }
        }
    }
}
