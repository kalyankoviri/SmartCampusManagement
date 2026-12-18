/**
 * @description Trigger handler for Payment__c enforcing payment status transition locks
 *              and post-commit Student_Fee__c balance recalculations.
 */
public with sharing class PaymentTriggerHandler extends TriggerHandler {

    /**
     * @description Initializes PaymentTriggerHandler with an increased loop limit
     *              to support multi-step payment and fee recalculation transactions.
     */
    public PaymentTriggerHandler() {
        this.setMaxLoopCount(25);
    }

    /**
     * @description Validates payment status transitions before update.
     */
    protected override void beforeUpdate() {
        validatePayments(
            (List<Payment__c>) Trigger.new,
            (Map<Id, Payment__c>) Trigger.oldMap
        );
    }

    /**
     * @description Recalculates Student_Fee__c balances after payment insert.
     */
    protected override void afterInsert() {
        recalculateImpactedFees((List<Payment__c>) Trigger.new, null);
    }

    /**
     * @description Recalculates Student_Fee__c balances after payment update.
     */
    protected override void afterUpdate() {
        recalculateImpactedFees(
            (List<Payment__c>) Trigger.new,
            (Map<Id, Payment__c>) Trigger.oldMap
        );
    }

    /**
     * @description Recalculates Student_Fee__c balances after payment delete.
     */
    protected override void afterDelete() {
        recalculateImpactedFees((List<Payment__c>) Trigger.old, null);
    }

    /**
     * @description Recalculates Student_Fee__c balances after payment undelete.
     */
    protected override void afterUndelete() {
        recalculateImpactedFees((List<Payment__c>) Trigger.new, null);
    }

    private static void recalculateImpactedFees(
        List<Payment__c> records,
        Map<Id, Payment__c> oldMap
    ) {
        if (records == null || records.isEmpty()) {
            return;
        }

        Set<Id> studentFeeIds = new Set<Id>();
        for (Payment__c payment : records) {
            if (oldMap != null && oldMap.containsKey(payment.Id)) {
                Payment__c oldPayment = oldMap.get(payment.Id);
                if (
                    payment.Student_Fee__c == oldPayment.Student_Fee__c &&
                    payment.Payment_Status__c == oldPayment.Payment_Status__c &&
                    payment.Payment_Amount__c == oldPayment.Payment_Amount__c
                ) {
                    continue;
                }
                if (oldPayment.Student_Fee__c != null) {
                    studentFeeIds.add(oldPayment.Student_Fee__c);
                }
            }
            if (payment.Student_Fee__c != null) {
                studentFeeIds.add(payment.Student_Fee__c);
            }
        }

        if (!studentFeeIds.isEmpty()) {
            FeePaymentService.recalculateStudentFees(studentFeeIds);
        }
    }

    private static void validatePayments(
        List<Payment__c> records,
        Map<Id, Payment__c> oldMap
    ) {
        if (records == null || records.isEmpty() || oldMap == null) {
            return;
        }

        for (Payment__c payment : records) {
            if (!oldMap.containsKey(payment.Id)) {
                continue;
            }

            Payment__c oldPayment = oldMap.get(payment.Id);

            if (oldPayment.Payment_Status__c == 'Successful') {
                Boolean validRefund =
                    payment.Payment_Status__c == 'Refunded' &&
                    oldPayment.Payment_Amount__c == payment.Payment_Amount__c &&
                    oldPayment.Transaction_ID__c == payment.Transaction_ID__c &&
                    oldPayment.Student_Fee__c == payment.Student_Fee__c &&
                    oldPayment.Student__c == payment.Student__c &&
                    oldPayment.Payment_Date__c == payment.Payment_Date__c &&
                    oldPayment.Payment_Method__c == payment.Payment_Method__c &&
                    oldPayment.Payment_Reference__c == payment.Payment_Reference__c;

                if (!validRefund) {
                    payment.addError(
                        'Successful payment details are locked. Only a refund status change is allowed.'
                    );
                }

                continue;
            }

            if (
                oldPayment.Payment_Status__c == 'Failed' ||
                oldPayment.Payment_Status__c == 'Refunded'
            ) {
                payment.addError('Failed or refunded payments cannot be modified.');
                continue;
            }

            if (oldPayment.Payment_Status__c == 'Initiated') {
                if (
                    payment.Payment_Status__c != 'Pending' &&
                    payment.Payment_Status__c != 'Successful' &&
                    payment.Payment_Status__c != 'Failed' &&
                    payment.Payment_Status__c != oldPayment.Payment_Status__c
                ) {
                    payment.addError('Invalid payment status transition.');
                }
            } else if (oldPayment.Payment_Status__c == 'Pending') {
                if (
                    payment.Payment_Status__c != 'Successful' &&
                    payment.Payment_Status__c != 'Failed' &&
                    payment.Payment_Status__c != oldPayment.Payment_Status__c
                ) {
                    payment.addError('Invalid payment status transition.');
                }
            }
        }
    }
}
