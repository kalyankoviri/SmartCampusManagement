/**
 * @description Trigger handler for Student_Fee__c preventing fee structure/term edits after payment
 *              and preventing duplicate fee assignments.
 */
public with sharing class StudentFeeTriggerHandler extends TriggerHandler {

    /**
     * @description Initializes StudentFeeTriggerHandler with an increased loop limit
     *              to support multi-step fee and payment transactions.
     */
    public StudentFeeTriggerHandler() {
        this.setMaxLoopCount(25);
    }

    /**
     * @description Validates student fees before insert.
     */
    protected override void beforeInsert() {
        validateStudentFees((List<Student_Fee__c>) Trigger.new, null);
    }

    /**
     * @description Validates student fees before update.
     */
    protected override void beforeUpdate() {
        validateStudentFees(
            (List<Student_Fee__c>) Trigger.new,
            (Map<Id, Student_Fee__c>) Trigger.oldMap
        );
    }

    private static void validateStudentFees(
        List<Student_Fee__c> records,
        Map<Id, Student_Fee__c> oldMap
    ) {
        if (records == null || records.isEmpty()) {
            return;
        }

        Set<Id> recordIds = new Set<Id>();

        if (oldMap != null) {
            for (Student_Fee__c fee : records) {
                if (fee.Id != null) {
                    recordIds.add(fee.Id);
                }
            }
        }

        Set<Id> paidFeeIds = new Set<Id>();

        if (!recordIds.isEmpty()) {
            for (Payment__c payment : [
                SELECT Student_Fee__c
                FROM Payment__c
                WHERE Student_Fee__c IN :recordIds
                AND Payment_Status__c = 'Successful'
                WITH USER_MODE
            ]) {
                paidFeeIds.add(payment.Student_Fee__c);
            }
        }

        Set<Id> studentIds = new Set<Id>();
        Set<Id> feeStructureIds = new Set<Id>();
        Set<Id> termIds = new Set<Id>();

        for (Student_Fee__c fee : records) {
            if (oldMap != null && oldMap.containsKey(fee.Id)) {
                Student_Fee__c oldFee = oldMap.get(fee.Id);

                Boolean paymentExists =
                    (oldFee.Amount_Paid__c != null && oldFee.Amount_Paid__c > 0) ||
                    paidFeeIds.contains(fee.Id);

                if (
                    paymentExists &&
                    (
                        fee.Fee_Structure__c != oldFee.Fee_Structure__c ||
                        fee.Academic_Term__c != oldFee.Academic_Term__c
                    )
                ) {
                    fee.addError(
                        'Fee Structure and Academic Term cannot be changed after payment is recorded.'
                    );
                }
            }

            if (
                fee.Student__c != null &&
                fee.Fee_Structure__c != null &&
                fee.Academic_Term__c != null
            ) {
                studentIds.add(fee.Student__c);
                feeStructureIds.add(fee.Fee_Structure__c);
                termIds.add(fee.Academic_Term__c);
            }
        }

        if (studentIds.isEmpty() || feeStructureIds.isEmpty() || termIds.isEmpty()) {
            return;
        }

        Map<String, Id> existingFees = new Map<String, Id>();

        for (Student_Fee__c fee : [
            SELECT Id, Student__c, Fee_Structure__c, Academic_Term__c
            FROM Student_Fee__c
            WHERE Student__c IN :studentIds
            AND Fee_Structure__c IN :feeStructureIds
            AND Academic_Term__c IN :termIds
            WITH USER_MODE
        ]) {
            existingFees.put(
                buildKey(fee.Student__c, fee.Fee_Structure__c, fee.Academic_Term__c),
                fee.Id
            );
        }

        Set<String> incomingKeys = new Set<String>();

        for (Student_Fee__c fee : records) {
            if (
                fee.Student__c == null ||
                fee.Fee_Structure__c == null ||
                fee.Academic_Term__c == null
            ) {
                continue;
            }

            String key = buildKey(fee.Student__c, fee.Fee_Structure__c, fee.Academic_Term__c);

            if (
                incomingKeys.contains(key) ||
                (existingFees.containsKey(key) && existingFees.get(key) != fee.Id)
            ) {
                fee.addError(
                    'A fee assignment already exists for this student, fee structure and academic term.'
                );
            } else {
                incomingKeys.add(key);
            }
        }
    }

    private static String buildKey(Id studentId, Id feeStructureId, Id termId) {
        return String.valueOf(studentId) + '-' +
            String.valueOf(feeStructureId) + '-' +
            String.valueOf(termId);
    }
}
