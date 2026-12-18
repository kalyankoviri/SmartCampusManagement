/**
 * @description Trigger handler for Job_Application__c enforcing active company/open job rules,
 *              duplicate application prevention, and automatic Status_Date__c stamping.
 */
public with sharing class JobApplicationTriggerHandler extends TriggerHandler {

    /**
     * @description Validates job applications before insert.
     */
    protected override void beforeInsert() {
        validateApplications((List<Job_Application__c>) Trigger.new, null);
    }

    /**
     * @description Validates job applications before update.
     */
    protected override void beforeUpdate() {
        validateApplications(
            (List<Job_Application__c>) Trigger.new,
            (Map<Id, Job_Application__c>) Trigger.oldMap
        );
    }

    /**
     * @description Sends application status notifications after insert.
     */
    protected override void afterInsert() {
        PlacementService.notifyApplicationStatusChanges(
            (List<Job_Application__c>) Trigger.new,
            null
        );
    }

    /**
     * @description Sends application status notifications after update.
     */
    protected override void afterUpdate() {
        PlacementService.notifyApplicationStatusChanges(
            (List<Job_Application__c>) Trigger.new,
            (Map<Id, Job_Application__c>) Trigger.oldMap
        );
    }

    /**
     * @description Validates job applications for open job postings, active company partners,
     *              duplicate student-job pairs, and status date updates.
     * @param records Incoming Job_Application__c records.
     * @param oldMap Previous Job_Application__c records keyed by Id (null on insert).
     */
    public static void validateApplications(
        List<Job_Application__c> records,
        Map<Id, Job_Application__c> oldMap
    ) {
        if (records == null || records.isEmpty()) {
            return;
        }

        Set<Id> jobIds = new Set<Id>();
        Set<Id> studentIds = new Set<Id>();

        for (Job_Application__c app : records) {
            if (app.Job_Posting__c != null) {
                jobIds.add(app.Job_Posting__c);
            }

            if (app.Student__c != null) {
                studentIds.add(app.Student__c);
            }

            if (oldMap != null && oldMap.containsKey(app.Id)) {
                Job_Application__c oldApp = oldMap.get(app.Id);

                if (app.Application_Status__c != oldApp.Application_Status__c) {
                    app.Status_Date__c = Date.today();
                }
            } else if (app.Status_Date__c == null) {
                app.Status_Date__c = Date.today();
            }
        }

        Map<Id, Job_Posting__c> jobs = new Map<Id, Job_Posting__c>();

        if (!jobIds.isEmpty()) {
            jobs = new Map<Id, Job_Posting__c>([
                SELECT Id, Job_Status__c, Company__r.Partnership_Status__c
                FROM Job_Posting__c
                WHERE Id IN :jobIds
                WITH USER_MODE
            ]);
        }

        for (Job_Application__c app : records) {
            if (app.Job_Posting__c == null) {
                continue;
            }

            Job_Posting__c job = jobs.get(app.Job_Posting__c);

            if (
                job == null ||
                job.Job_Status__c != 'Open' ||
                job.Company__r?.Partnership_Status__c != 'Active'
            ) {
                app.Job_Posting__c.addError(
                    'Applications are allowed only for open jobs from active company partners.'
                );
            }
        }

        if (studentIds.isEmpty() || jobIds.isEmpty()) {
            return;
        }

        Set<Id> currentIds = new Set<Id>();

        if (oldMap != null) {
            currentIds.addAll(oldMap.keySet());
        }

        Set<String> existingPairs = new Set<String>();

        for (Job_Application__c existing : [
            SELECT Id, Student__c, Job_Posting__c
            FROM Job_Application__c
            WHERE Student__c IN :studentIds
            AND Job_Posting__c IN :jobIds
            WITH USER_MODE
        ]) {
            if (!currentIds.contains(existing.Id)) {
                existingPairs.add(
                    String.valueOf(existing.Student__c) + ':' + String.valueOf(existing.Job_Posting__c)
                );
            }
        }

        Set<String> currentPairs = new Set<String>();

        for (Job_Application__c app : records) {
            if (app.Student__c == null || app.Job_Posting__c == null) {
                continue;
            }

            String pair = String.valueOf(app.Student__c) + ':' + String.valueOf(app.Job_Posting__c);

            if (currentPairs.contains(pair)) {
                app.addError('A student cannot apply twice for the same job.');
            } else {
                currentPairs.add(pair);
            }

            Boolean isInsert = (oldMap == null || !oldMap.containsKey(app.Id));
            Boolean keyChanged = false;

            if (!isInsert) {
                Job_Application__c oldApp = oldMap.get(app.Id);
                keyChanged = (
                    app.Student__c != oldApp.Student__c ||
                    app.Job_Posting__c != oldApp.Job_Posting__c
                );
            }

            if (existingPairs.contains(pair) && (isInsert || keyChanged)) {
                app.addError('A student cannot apply twice for the same job.');
            }
        }
    }
}
