/**
 * @description Nightly scheduled batch job that marks past-due Student_Fee__c records as Overdue,
 *              generates student reminder Notification__c records, publishes Campus_Event__e events,
 *              and dispatches an outbound sync via CampusIntegrationQueueable.
 * @author Smart Campus Engineering
 * @group Integration
 */
public with sharing class CampusNightlyBatch implements Database.Batchable<SObject>, Database.Stateful, Schedulable {

    public static final String DEFAULT_CRON = '0 0 2 * * ?';
    public static final Integer DEFAULT_BATCH_SIZE = 200;

    @TestVisible
    private static Boolean enqueueInTest = false;

    @TestVisible
    private Integer recordsProcessed = 0;
    @TestVisible
    private Integer overdueUpdated = 0;
    @TestVisible
    private Integer errorCount = 0;
    @TestVisible
    private List<Id> overdueFeeIds = new List<Id>();

    /**
     * @description Schedules the nightly batch job using the provided cron expression or DEFAULT_CRON.
     * @param cronExpression Optional 6/7-part Salesforce cron expression.
     * @return Scheduled CronTrigger Id.
     */
    public static Id scheduleNightly(String cronExpression) {
        String effectiveCron = String.isNotBlank(cronExpression) ? cronExpression : DEFAULT_CRON;
        String jobName = 'CampusNightlyBatch_' + Datetime.now().getTime();
        return System.schedule(jobName, effectiveCron, new CampusNightlyBatch());
    }

    /**
     * @description Schedulable entry point launching the batch with DEFAULT_BATCH_SIZE.
     * @param sc SchedulableContext provided by the platform.
     */
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new CampusNightlyBatch(), DEFAULT_BATCH_SIZE);
    }

    /**
     * @description Queries Student_Fee__c records whose due date has passed and are still Pending
     *              or Partially Paid with a positive balance.
     * @param bc BatchableContext provided by the platform.
     * @return QueryLocator for eligible Student_Fee__c records.
     */
    public Database.QueryLocator start(Database.BatchableContext bc) {
        Date today = Date.today();
        String pendingStatus = CampusConstants.FEE_STATUS_PENDING;
        String partialStatus = CampusConstants.FEE_STATUS_PARTIALLY_PAID;

        return Database.getQueryLocator([
            SELECT Id, Name, Student__c, Student__r.Name, Balance_Amount__c, Due_Date__c, Payment_Status__c
            FROM Student_Fee__c
            WHERE Due_Date__c < :today
              AND Payment_Status__c IN (:pendingStatus, :partialStatus)
              AND Balance_Amount__c > 0
            WITH USER_MODE
        ]);
    }

    /**
     * @description Processes each batch scope of past-due Student_Fee__c records, updating status
     *              to Overdue, queuing reminder notifications, and publishing Campus_Event__e.
     * @param bc BatchableContext provided by the platform.
     * @param scope List of Student_Fee__c records in the current chunk.
     */
    public void execute(Database.BatchableContext bc, List<Student_Fee__c> scope) {
        if (scope == null || scope.isEmpty()) {
            return;
        }

        List<Student_Fee__c> toUpdate = new List<Student_Fee__c>();
        for (Student_Fee__c fee : scope) {
            recordsProcessed++;
            toUpdate.add(new Student_Fee__c(
                Id = fee.Id,
                Payment_Status__c = CampusConstants.FEE_STATUS_OVERDUE
            ));
            if (fee.Student__c != null) {
                CampusLogger.addPendingNotification(
                    fee.Student__c,
                    null,
                    'Fee Payment Overdue',
                    'Your fee record ' + fee.Name + ' with balance ' + fee.Balance_Amount__c
                        + ' is past due as of ' + String.valueOf(fee.Due_Date__c) + '.',
                    'High'
                );
            }
        }

        try {
            List<SObject> sanitized = CampusSecurityUtil.enforceUpdatable(toUpdate);
            Database.SaveResult[] results = Database.update(sanitized, false);
            for (Integer i = 0; i < results.size(); i++) {
                if (results[i].isSuccess()) {
                    overdueUpdated++;
                    overdueFeeIds.add(results[i].getId());
                } else {
                    errorCount++;
                    CampusLogger.error(
                        'CampusNightlyBatch.execute',
                        'Failed to update Student_Fee__c ' + toUpdate[i].Id + ': '
                            + results[i].getErrors()[0].getMessage()
                    );
                }
            }
            CampusLogger.flushNotifications();

            if (!overdueFeeIds.isEmpty()) {
                Campus_Event__e evt = new Campus_Event__e(
                    Event_Type__c = 'FEE_OVERDUE_DETECTED',
                    Record_Id__c = String.valueOf(overdueFeeIds[0]),
                    Payload__c = JSON.serialize(new Map<String, Object>{
                        'batchChunkUpdated' => overdueUpdated,
                        'totalProcessed' => recordsProcessed
                    })
                );
                EventBus.publish(evt);
            }
        } catch (Exception ex) {
            errorCount++;
            CampusLogger.logException('CampusNightlyBatch.execute', ex);
        }
    }

    /**
     * @description Logs nightly batch completion telemetry and enqueues CampusIntegrationQueueable
     *              when overdue fees were updated.
     * @param bc BatchableContext provided by the platform.
     */
    public void finish(Database.BatchableContext bc) {
        CampusLogger.info(
            'CampusNightlyBatch.finish',
            'Nightly batch complete. Processed=' + recordsProcessed
                + ', OverdueUpdated=' + overdueUpdated
                + ', Errors=' + errorCount
                + ' | ' + CampusLogger.getGovernorLimitSummary()
        );

        if (!overdueFeeIds.isEmpty() && (!Test.isRunningTest() || enqueueInTest)) {
            if (Limits.getQueueableJobs() < Limits.getLimitQueueableJobs()) {
                System.enqueueJob(new CampusIntegrationQueueable(
                    'FEE_OVERDUE_SYNC',
                    overdueFeeIds,
                    new Map<String, Object>{
                        'recordsProcessed' => recordsProcessed,
                        'overdueUpdated' => overdueUpdated
                    }
                ));
            }
        }
    }
}
