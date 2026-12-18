/**
 * @description Business logic service for fee calculation, scholarship/waiver discount
 *              application, payment recording, and bulkified Student_Fee__c rollup
 *              recalculation.
 * @author Smart Campus Engineering
 * @group Services
 */
public with sharing class FeePaymentService {

    /**
     * @description Retrieves Student_Fee__c records for students wrapped as DTOs.
     * @param studentIds Set of Student__c Ids.
     * @param statuses Optional set of Payment_Status__c values to filter by.
     * @return List of CampusWrappers.StudentFeeWrapper DTOs.
     */
    public static List<CampusWrappers.StudentFeeWrapper> getStudentFees(
        Set<Id> studentIds,
        Set<String> statuses
    ) {
        List<Student_Fee__c> fees = CampusSelector.getStudentFeesByStudentIds(studentIds, statuses);
        List<CampusWrappers.StudentFeeWrapper> wrappers = new List<CampusWrappers.StudentFeeWrapper>();
        for (Student_Fee__c fee : fees) {
            wrappers.add(new CampusWrappers.StudentFeeWrapper(fee));
        }
        return wrappers;
    }

    /**
     * @description Calculates net payable fee after applying late fee and discount.
     * @param totalFee Base fee amount.
     * @param lateFee Applicable late fee.
     * @param discount Scholarship or waiver discount amount.
     * @return Non-negative net payable amount.
     */
    public static Decimal calculateNetFee(Decimal totalFee, Decimal lateFee, Decimal discount) {
        Decimal base = totalFee != null ? totalFee : 0;
        Decimal late = lateFee != null ? lateFee : 0;
        Decimal disc = discount != null ? discount : 0;
        return Math.max(0, base + late - disc);
    }

    /**
     * @description Applies scholarship or waiver discounts to Student_Fee__c records in bulk
     *              and recalculates paid/balance/status fields.
     * @param discountByStudentFeeId Map of Student_Fee__c Id to discount amount.
     * @return List of updated Student_Fee__c records.
     */
    public static List<Student_Fee__c> applyDiscount(Map<Id, Decimal> discountByStudentFeeId) {
        if (discountByStudentFeeId == null || discountByStudentFeeId.isEmpty()) {
            return new List<Student_Fee__c>();
        }

        List<Student_Fee__c> fees = [
            SELECT Id, Total_Fee__c, Late_Fee__c, Discount__c, Amount_Paid__c
            FROM Student_Fee__c
            WHERE Id IN :discountByStudentFeeId.keySet()
            WITH USER_MODE
        ];
        if (fees.isEmpty()) {
            return new List<Student_Fee__c>();
        }

        List<Student_Fee__c> toUpdate = new List<Student_Fee__c>();
        for (Student_Fee__c fee : fees) {
            Decimal discount = discountByStudentFeeId.get(fee.Id);
            if (discount == null || discount < 0) {
                throw new CampusException.ValidationException('Discount cannot be negative.');
            }
            Decimal gross = (fee.Total_Fee__c != null ? fee.Total_Fee__c : 0)
                + (fee.Late_Fee__c != null ? fee.Late_Fee__c : 0);
            if (discount > gross) {
                throw new CampusException.ValidationException(
                    'Discount cannot exceed total fee plus late fee.'
                );
            }
            toUpdate.add(new Student_Fee__c(
                Id = fee.Id,
                Discount__c = discount
            ));
        }

        List<SObject> sanitized = CampusSecurityUtil.enforceUpdatable(toUpdate);
        update sanitized;
        recalculateStudentFees(discountByStudentFeeId.keySet());
        return [
            SELECT Id, Total_Fee__c, Late_Fee__c, Discount__c, Amount_Paid__c,
                   Balance_Amount__c, Payment_Status__c
            FROM Student_Fee__c
            WHERE Id IN :discountByStudentFeeId.keySet()
            WITH USER_MODE
        ];
    }

    /**
     * @description Validates and inserts Payment__c records in bulk, then recalculates
     *              parent Student_Fee__c totals and statuses.
     * @param payments List of Payment__c records to record.
     * @return List of inserted Payment__c records.
     */
    public static List<Payment__c> recordPayments(List<Payment__c> payments) {
        if (payments == null || payments.isEmpty()) {
            return new List<Payment__c>();
        }

        Set<Id> studentFeeIds = new Set<Id>();
        Integer counter = 1;
        for (Payment__c pay : payments) {
            if (pay.Student_Fee__c == null || pay.Student__c == null) {
                throw new CampusException.ValidationException(
                    'Student Fee and Student are required for payment recording.'
                );
            }
            if (pay.Payment_Amount__c == null || pay.Payment_Amount__c <= 0) {
                throw new CampusException.ValidationException(
                    'Payment amount must be greater than zero.'
                );
            }
            if (pay.Payment_Date__c == null) {
                pay.Payment_Date__c = Date.today();
            }
            if (String.isBlank(pay.Payment_Status__c)) {
                pay.Payment_Status__c = CampusConstants.PAYMENT_STATUS_SUCCESSFUL;
            }
            if (pay.Payment_Status__c == CampusConstants.PAYMENT_STATUS_SUCCESSFUL) {
                pay.Receipt_Generated__c = true;
                if (String.isBlank(pay.Transaction_ID__c)) {
                    pay.Transaction_ID__c = 'TXN-' + String.valueOf(Datetime.now().getTime()) + '-' + counter++;
                }
            }
            studentFeeIds.add(pay.Student_Fee__c);
        }

        List<SObject> sanitized = CampusSecurityUtil.enforceCreatable(payments);
        insert sanitized;
        recalculateStudentFees(studentFeeIds);
        CampusLogger.info(
            'FeePaymentService.recordPayments',
            'Recorded ' + sanitized.size() + ' payment(s).'
        );
        return (List<Payment__c>) sanitized;
    }

    /**
     * @description Bulkified rollup recalculation for Student_Fee__c Amount_Paid__c and
     *              Payment_Status__c based on Successful Payment__c records.
     *              Intended for direct service calls and PaymentTriggerHandler after-triggers.
     * @param studentFeeIds Set of Student_Fee__c record Ids to recalculate.
     * @return List of updated Student_Fee__c records.
     */
    public static List<Student_Fee__c> recalculateStudentFees(Set<Id> studentFeeIds) {
        if (studentFeeIds == null || studentFeeIds.isEmpty()) {
            return new List<Student_Fee__c>();
        }

        Map<Id, Decimal> paidByFeeId = new Map<Id, Decimal>();
        for (AggregateResult ar : [
            SELECT Student_Fee__c feeId, SUM(Payment_Amount__c) totalPaid
            FROM Payment__c
            WHERE Student_Fee__c IN :studentFeeIds
              AND Payment_Status__c = :CampusConstants.PAYMENT_STATUS_SUCCESSFUL
            WITH USER_MODE
            GROUP BY Student_Fee__c
        ]) {
            Decimal sumVal = (Decimal) ar.get('totalPaid');
            paidByFeeId.put((Id) ar.get('feeId'), sumVal != null ? sumVal : 0);
        }

        List<Student_Fee__c> fees = [
            SELECT Id, Total_Fee__c, Late_Fee__c, Discount__c, Amount_Paid__c,
                   Due_Date__c, Payment_Status__c
            FROM Student_Fee__c
            WHERE Id IN :studentFeeIds
            WITH USER_MODE
        ];

        List<Student_Fee__c> toUpdate = new List<Student_Fee__c>();
        Date todayDate = Date.today();

        for (Student_Fee__c fee : fees) {
            Decimal paidAmount = paidByFeeId.containsKey(fee.Id) ? paidByFeeId.get(fee.Id) : 0;
            Decimal netDue = calculateNetFee(fee.Total_Fee__c, fee.Late_Fee__c, fee.Discount__c);
            Decimal balance = netDue - paidAmount;

            String targetStatus;
            if (netDue == 0 && fee.Discount__c != null && fee.Discount__c > 0 && paidAmount == 0) {
                targetStatus = CampusConstants.FEE_STATUS_WAIVED;
            } else if (balance <= 0) {
                targetStatus = CampusConstants.FEE_STATUS_PAID;
            } else if (paidAmount > 0) {
                targetStatus = CampusConstants.FEE_STATUS_PARTIALLY_PAID;
            } else if (fee.Due_Date__c != null && fee.Due_Date__c < todayDate) {
                targetStatus = CampusConstants.FEE_STATUS_OVERDUE;
            } else {
                targetStatus = CampusConstants.FEE_STATUS_PENDING;
            }

            if (fee.Amount_Paid__c != paidAmount || fee.Payment_Status__c != targetStatus) {
                toUpdate.add(new Student_Fee__c(
                    Id = fee.Id,
                    Amount_Paid__c = paidAmount,
                    Payment_Status__c = targetStatus
                ));
            }
        }

        if (toUpdate.isEmpty()) {
            return new List<Student_Fee__c>();
        }

        List<SObject> sanitized = CampusSecurityUtil.enforceUpdatable(toUpdate);
        update sanitized;
        CampusLogger.info(
            'FeePaymentService.recalculateStudentFees',
            'Recalculated ' + sanitized.size() + ' student fee record(s).'
        );
        return (List<Student_Fee__c>) sanitized;
    }
}
