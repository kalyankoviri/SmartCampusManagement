@isTest
private class CompanyTriggerHandlerTest {

    private static Company__c makeCompany() {
        return new Company__c(
            Name = 'Test Technologies',
            Company_Code__c = 'TEST101',
            Email__c = 'company@test.com',
            Industry__c = 'Information Technology',
            Company_Size__c = 'Medium',
            Phone_Number__c = '9876543210',
            HR_Contact_Email__c = 'hr@test.com',
            HR_Contact_Name__c = 'Test HR',
            HR_Contact_Phone__c = '9876543211',
            Partnership_Status__c = 'Inactive'
        );
    }

    @isTest
    static void testValidCompany() {
        Test.startTest();
        insert makeCompany();
        Test.stopTest();

        System.assertEquals(
            1,
            [SELECT COUNT() FROM Company__c]
        );
    }

    @isTest
    static void testNegativeMinimumSalaryRejected() {
        Company__c company = makeCompany();
        company.Minimum_Salary__c = -100;

        Database.SaveResult result =
            Database.insert(company, false);

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'Minimum salary cannot be negative'
            )
        );
    }

    @isTest
    static void testNegativeMaximumSalaryRejected() {
        Company__c company = makeCompany();
        company.Maximum_Salary__c = -100;

        Database.SaveResult result =
            Database.insert(company, false);

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'Maximum salary cannot be negative'
            )
        );
    }

    @isTest
    static void testInvalidSalaryRangeRejected() {
        Company__c company = makeCompany();
        company.Minimum_Salary__c = 80000;
        company.Maximum_Salary__c = 50000;

        Database.SaveResult result =
            Database.insert(company, false);

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'Minimum salary cannot exceed maximum salary'
            )
        );
    }

    @isTest
    static void testInvalidCGPARejected() {
        Company__c company = makeCompany();
        company.Minimum_CGPA__c = 10.5;

        Database.SaveResult result =
            Database.insert(company, false);

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'Minimum CGPA must be between 0 and 10'
            )
        );
    }

    @isTest
    static void testInvalidPassingYearRejected() {
        Company__c company = makeCompany();
        company.Passing_Year__c = 0;

        Database.SaveResult result =
            Database.insert(company, false);

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'Passing year must be greater than zero'
            )
        );
    }

    @isTest
    static void testInvalidVacanciesRejected() {
        Company__c company = makeCompany();
        company.Vacancies__c = 0;

        Database.SaveResult result =
            Database.insert(company, false);

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'Vacancies must be greater than zero'
            )
        );
    }

    @isTest
    static void testPastDeadlineForOpenJobRejected() {
        Company__c company = makeCompany();
        company.Job_Status__c = 'Open';
        company.Application_Deadline__c =
            Date.today().addDays(-1);

        Database.SaveResult result =
            Database.insert(company, false);

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'Application deadline cannot be in the past'
            )
        );
    }


}
