/**
 * @description Trigger handler for Exam_Result__c enforcing published-result immutability,
 *              duplicate result prevention, and post-commit result processing.
 */
public with sharing class ExamResultTriggerHandler extends TriggerHandler {

    /**
     * @description Validates exam results before insert.
     */
    protected override void beforeInsert() {
        validateResults((List<Exam_Result__c>) Trigger.new, null);
    }

    /**
     * @description Validates exam results before update.
     */
    protected override void beforeUpdate() {
        validateResults(
            (List<Exam_Result__c>) Trigger.new,
            (Map<Id, Exam_Result__c>) Trigger.oldMap
        );
    }

    /**
     * @description Sends published result notifications after insert.
     */
    protected override void afterInsert() {
        ExaminationResultService.notifyPublishedResults(
            (List<Exam_Result__c>) Trigger.new,
            null
        );
    }

    /**
     * @description Sends published result notifications after update.
     */
    protected override void afterUpdate() {
        ExaminationResultService.notifyPublishedResults(
            (List<Exam_Result__c>) Trigger.new,
            (Map<Id, Exam_Result__c>) Trigger.oldMap
        );
    }

    @TestVisible
    private static void validateResults(
        List<Exam_Result__c> records,
        Map<Id, Exam_Result__c> oldMap
    ) {
        if (records == null || records.isEmpty()) {
            return;
        }

        Set<Id> studentIds = new Set<Id>();
        Set<Id> examIds = new Set<Id>();

        for (Exam_Result__c r : records) {
            if (oldMap != null && r.Id != null) {
                Exam_Result__c oldRecord = oldMap.get(r.Id);

                if (
                    oldRecord != null &&
                    oldRecord.Published__c &&
                    (
                        r.Marks_Obtained__c != oldRecord.Marks_Obtained__c ||
                        r.Maximum_Marks__c != oldRecord.Maximum_Marks__c
                    )
                ) {
                    r.addError(
                        'Marks cannot be changed after the result is published.'
                    );
                }
            }

            if (r.Student__c != null && r.Examination__c != null) {
                studentIds.add(r.Student__c);
                examIds.add(r.Examination__c);
            }
        }

        if (studentIds.isEmpty() || examIds.isEmpty()) {
            return;
        }

        Map<String, Id> existingResults = new Map<String, Id>();

        for (Exam_Result__c r : [
            SELECT Id, Student__c, Examination__c
            FROM Exam_Result__c
            WHERE Student__c IN :studentIds
            AND Examination__c IN :examIds
            WITH USER_MODE
        ]) {
            String key = String.valueOf(r.Student__c) + '-' + String.valueOf(r.Examination__c);
            existingResults.put(key, r.Id);
        }

        Set<String> incomingKeys = new Set<String>();

        for (Exam_Result__c r : records) {
            if (r.Student__c == null || r.Examination__c == null) {
                continue;
            }

            String key = String.valueOf(r.Student__c) + '-' + String.valueOf(r.Examination__c);

            if (
                incomingKeys.contains(key) ||
                (existingResults.containsKey(key) && existingResults.get(key) != r.Id)
            ) {
                r.addError(
                    'A result already exists for this student and examination.'
                );
            } else {
                incomingKeys.add(key);
            }
        }
    }
}
