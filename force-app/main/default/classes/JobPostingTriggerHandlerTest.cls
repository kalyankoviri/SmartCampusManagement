@isTest
private class JobPostingTriggerHandlerTest {

    @testSetup
    static void setupData() {
        insert new List<Company__c>{
            new Company__c(
                Name = 'Active Test Company',
                Company_Code__c = 'JOB101',
                Email__c = 'active@jobtest.com',
                Industry__c = 'Information Technology',
                Company_Size__c = 'Medium',
                Phone_Number__c = '9876543210',
                HR_Contact_Email__c = 'activehr@jobtest.com',
                HR_Contact_Name__c = 'Active HR',
                HR_Contact_Phone__c = '9876543211',
                Website__c = 'https://active.jobtest.com',
                Partnership_Status__c = 'Active'
            ),
            new Company__c(
                Name = 'Inactive Test Company',
                Company_Code__c = 'JOB102',
                Email__c = 'inactive@jobtest.com',
                Industry__c = 'Information Technology',
                Company_Size__c = 'Medium',
                Phone_Number__c = '9876543212',
                HR_Contact_Email__c = 'inactivehr@jobtest.com',
                HR_Contact_Name__c = 'Inactive HR',
                HR_Contact_Phone__c = '9876543213',
                Partnership_Status__c = 'Inactive'
            )
        };
    }

    private static Id getCompany(String code) {
        return [
            SELECT Id
            FROM Company__c
            WHERE Company_Code__c = :code
            LIMIT 1
        ].Id;
    }

    private static Job_Posting__c makeJob(Id companyId) {
        return new Job_Posting__c(
            Name = 'Test Job Posting',
            Company__c = companyId,
            Application_Deadline__c = Date.today().addDays(30),
            Employment_Type__c = 'On-Campus',
            Job_Description__c = 'Software developer job opportunity.',
            Job_Status__c = 'Draft',
            Job_Type__c = 'Full-Time',
            Location__c = 'Hyderabad',
            Vacancies__c = 2
        );
    }

    @isTest
    static void testActiveCompanyAccepted() {
        Job_Posting__c job = makeJob(getCompany('JOB101'));

        Test.startTest();
        insert job;
        Test.stopTest();

        System.assertNotEquals(null, job.Id);
    }

    @isTest
    static void testInactiveCompanyRejected() {
        Job_Posting__c job = makeJob(getCompany('JOB102'));

        Test.startTest();
        Database.SaveResult result = Database.insert(job, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'Job postings are allowed only for active company partners'
            )
        );
    }

    @isTest
    static void testUpdateWithInactiveCompanyRejected() {
        Job_Posting__c job = makeJob(getCompany('JOB101'));
        insert job;

        Job_Posting__c updateJob = new Job_Posting__c(
            Id = job.Id,
            Company__c = getCompany('JOB102')
        );

        Test.startTest();
        Database.SaveResult result = Database.update(updateJob, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'Job postings are allowed only for active company partners'
            )
        );
    }

    @isTest
    static void testBulkJobPostings() {
        List<Job_Posting__c> jobs = new List<Job_Posting__c>{
            makeJob(getCompany('JOB101')),
            makeJob(getCompany('JOB102'))
        };

        Test.startTest();
        Database.SaveResult[] results = Database.insert(jobs, false);
        Test.stopTest();

        System.assertEquals(true, results[0].isSuccess());
        System.assertEquals(false, results[1].isSuccess());
    }
}
