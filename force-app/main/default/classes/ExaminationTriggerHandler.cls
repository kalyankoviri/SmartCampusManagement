/**
 * @description Trigger handler for Examination__c preventing overlapping exam schedules
 *              for the same subject and date.
 */
public with sharing class ExaminationTriggerHandler extends TriggerHandler {

    /**
     * @description Validates examinations before insert.
     */
    protected override void beforeInsert() {
        preventOverlappingExams((List<Examination__c>) Trigger.new);
    }

    /**
     * @description Validates examinations before update.
     */
    protected override void beforeUpdate() {
        preventOverlappingExams((List<Examination__c>) Trigger.new);
    }

    private static void preventOverlappingExams(List<Examination__c> records) {
        if (records == null || records.isEmpty()) {
            return;
        }

        Set<Id> subjectIds = new Set<Id>();
        Set<Date> examDates = new Set<Date>();

        for (Examination__c e : records) {
            if (isValid(e)) {
                subjectIds.add(e.Course_Subject__c);
                examDates.add(e.Exam_Date__c);
            }
        }

        if (subjectIds.isEmpty()) {
            return;
        }

        List<Examination__c> existing = [
            SELECT Id, Course_Subject__c, Exam_Date__c, Start_Time__c, End_Time__c
            FROM Examination__c
            WHERE Course_Subject__c IN :subjectIds
            AND Exam_Date__c IN :examDates
            AND Exam_Status__c NOT IN ('Cancelled', 'Postponed')
            WITH USER_MODE
        ];

        Set<Integer> conflicts = new Set<Integer>();

        for (Integer i = 0; i < records.size(); i++) {
            Examination__c current = records[i];

            if (!isValid(current)) {
                continue;
            }

            for (Examination__c other : existing) {
                if (
                    other.Id != current.Id &&
                    other.Course_Subject__c == current.Course_Subject__c &&
                    other.Exam_Date__c == current.Exam_Date__c &&
                    other.Start_Time__c != null &&
                    other.End_Time__c != null &&
                    overlaps(current, other)
                ) {
                    conflicts.add(i);
                    break;
                }
            }
        }

        for (Integer i = 0; i < records.size(); i++) {
            Examination__c a = records[i];

            if (!isValid(a)) {
                continue;
            }

            for (Integer j = i + 1; j < records.size(); j++) {
                Examination__c b = records[j];

                if (
                    isValid(b) &&
                    a.Course_Subject__c == b.Course_Subject__c &&
                    a.Exam_Date__c == b.Exam_Date__c &&
                    overlaps(a, b)
                ) {
                    conflicts.add(i);
                    conflicts.add(j);
                }
            }
        }

        for (Integer i : conflicts) {
            records[i].addError(
                'Another examination for this subject is already scheduled during this time.'
            );
        }
    }

    private static Boolean isValid(Examination__c e) {
        return e.Course_Subject__c != null &&
            e.Exam_Date__c != null &&
            e.Start_Time__c != null &&
            e.End_Time__c != null &&
            e.Exam_Status__c != 'Cancelled' &&
            e.Exam_Status__c != 'Postponed';
    }

    private static Boolean overlaps(Examination__c a, Examination__c b) {
        return a.Start_Time__c < b.End_Time__c &&
            a.End_Time__c > b.Start_Time__c;
    }
}
