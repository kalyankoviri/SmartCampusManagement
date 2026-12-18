/**
 * @description Trigger handler for Fee_Structure__c preventing duplicate active fee structures
 *              for the same course, academic term, and fee category.
 */
public with sharing class FeeStructureTriggerHandler extends TriggerHandler {

    /**
     * @description Initializes handler with a loop limit suitable for bulk and multi-step operations.
     */
    public FeeStructureTriggerHandler() {
        this.setMaxLoopCount(25);
    }

    /**
     * @description Validates fee structures before insert.
     */
    protected override void beforeInsert() {
        preventDuplicateActiveFees((List<Fee_Structure__c>) Trigger.new);
    }

    /**
     * @description Validates fee structures before update.
     */
    protected override void beforeUpdate() {
        preventDuplicateActiveFees((List<Fee_Structure__c>) Trigger.new);
    }

    private static void preventDuplicateActiveFees(List<Fee_Structure__c> records) {
        if (records == null || records.isEmpty()) {
            return;
        }

        Set<Id> courseIds = new Set<Id>();
        Set<Id> termIds = new Set<Id>();
        Set<String> categories = new Set<String>();

        for (Fee_Structure__c fee : records) {
            if (
                fee.Status__c == 'Active' &&
                fee.Course__c != null &&
                fee.Academic_Term__c != null &&
                fee.Fee_Category__c != null
            ) {
                courseIds.add(fee.Course__c);
                termIds.add(fee.Academic_Term__c);
                categories.add(fee.Fee_Category__c);
            }
        }

        if (courseIds.isEmpty()) {
            return;
        }

        Map<String, Id> existingFees = new Map<String, Id>();

        for (Fee_Structure__c fee : [
            SELECT Id, Course__c, Academic_Term__c, Fee_Category__c
            FROM Fee_Structure__c
            WHERE Course__c IN :courseIds
            AND Academic_Term__c IN :termIds
            AND Fee_Category__c IN :categories
            AND Status__c = 'Active'
            WITH USER_MODE
        ]) {
            existingFees.put(
                buildKey(fee.Course__c, fee.Academic_Term__c, fee.Fee_Category__c),
                fee.Id
            );
        }

        Set<String> incomingKeys = new Set<String>();

        for (Fee_Structure__c fee : records) {
            if (
                fee.Status__c != 'Active' ||
                fee.Course__c == null ||
                fee.Academic_Term__c == null ||
                fee.Fee_Category__c == null
            ) {
                continue;
            }

            String key = buildKey(fee.Course__c, fee.Academic_Term__c, fee.Fee_Category__c);

            if (
                incomingKeys.contains(key) ||
                (existingFees.containsKey(key) && existingFees.get(key) != fee.Id)
            ) {
                fee.addError(
                    'An active fee structure already exists for this course, academic term and fee category.'
                );
            } else {
                incomingKeys.add(key);
            }
        }
    }

    private static String buildKey(Id courseId, Id termId, String category) {
        return String.valueOf(courseId) + '-' + String.valueOf(termId) + '-' + category;
    }
}
