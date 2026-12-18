/**
 * @description Trigger handler for Company__c validating salary ranges, CGPA bounds,
 *              passing year, vacancies, and open job deadlines.
 */
public with sharing class CompanyTriggerHandler extends TriggerHandler {

    /**
     * @description Validates company records before insert.
     */
    protected override void beforeInsert() {
        validateCompanies((List<Company__c>) Trigger.new);
    }

    /**
     * @description Validates company records before update.
     */
    protected override void beforeUpdate() {
        validateCompanies((List<Company__c>) Trigger.new);
    }

    private static void validateCompanies(List<Company__c> records) {
        if (records == null || records.isEmpty()) {
            return;
        }

        for (Company__c company : records) {
            if (company.Minimum_Salary__c != null && company.Minimum_Salary__c < 0) {
                company.Minimum_Salary__c.addError('Minimum salary cannot be negative.');
            }

            if (company.Maximum_Salary__c != null && company.Maximum_Salary__c < 0) {
                company.Maximum_Salary__c.addError('Maximum salary cannot be negative.');
            }

            if (
                company.Minimum_Salary__c != null &&
                company.Maximum_Salary__c != null &&
                company.Minimum_Salary__c > company.Maximum_Salary__c
            ) {
                company.Minimum_Salary__c.addError('Minimum salary cannot exceed maximum salary.');
            }

            if (
                company.Minimum_CGPA__c != null &&
                (company.Minimum_CGPA__c < 0 || company.Minimum_CGPA__c > 10)
            ) {
                company.Minimum_CGPA__c.addError('Minimum CGPA must be between 0 and 10.');
            }

            if (company.Passing_Year__c != null && company.Passing_Year__c <= 0) {
                company.Passing_Year__c.addError('Passing year must be greater than zero.');
            }

            if (company.Vacancies__c != null && company.Vacancies__c <= 0) {
                company.Vacancies__c.addError('Vacancies must be greater than zero.');
            }

            if (
                company.Job_Status__c == 'Open' &&
                company.Application_Deadline__c != null &&
                company.Application_Deadline__c < Date.today()
            ) {
                company.Application_Deadline__c.addError(
                    'Application deadline cannot be in the past for an open job.'
                );
            }
        }
    }
}
