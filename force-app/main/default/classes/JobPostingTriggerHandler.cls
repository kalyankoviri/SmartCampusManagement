/**
 * @description Trigger handler for Job_Posting__c ensuring postings are linked only to
 *              active company partners.
 */
public with sharing class JobPostingTriggerHandler extends TriggerHandler {

    /**
     * @description Validates job postings before insert.
     */
    protected override void beforeInsert() {
        validateJobPostings((List<Job_Posting__c>) Trigger.new);
    }

    /**
     * @description Validates job postings before update.
     */
    protected override void beforeUpdate() {
        validateJobPostings((List<Job_Posting__c>) Trigger.new);
    }

    private static void validateJobPostings(List<Job_Posting__c> records) {
        if (records == null || records.isEmpty()) {
            return;
        }

        Set<Id> companyIds = new Set<Id>();

        for (Job_Posting__c job : records) {
            if (job.Company__c != null) {
                companyIds.add(job.Company__c);
            }
        }

        if (companyIds.isEmpty()) {
            return;
        }

        Map<Id, Company__c> companies = new Map<Id, Company__c>([
            SELECT Id, Partnership_Status__c
            FROM Company__c
            WHERE Id IN :companyIds
            WITH USER_MODE
        ]);

        for (Job_Posting__c job : records) {
            if (job.Company__c == null) {
                continue;
            }

            Company__c company = companies.get(job.Company__c);

            if (company == null || company.Partnership_Status__c != 'Active') {
                job.Company__c.addError(
                    'Job postings are allowed only for active company partners.'
                );
            }
        }
    }
}
