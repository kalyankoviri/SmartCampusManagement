@isTest
private class JobApplicationTriggerHandlerTest {

    @testSetup
    static void setupData() {
        Department__c dept = new Department__c(
            Name = 'Computer Science'
        );
        insert dept;

        insert new List<Student__c>{
            new Student__c(
                Name = 'Applicant One',
                Department__c = dept.Id,
                Email__c = 'applicant1@smartcampus.edu'
            ),
            new Student__c(
                Name = 'Applicant Two',
                Department__c = dept.Id,
                Email__c = 'applicant2@smartcampus.edu'
            )
        };

        Company__c activeCompany = new Company__c(
            Name = 'Active Partner Corp',
            Company_Code__c = 'APP101',
            Email__c = 'active@apppartner.com',
            Industry__c = 'Information Technology',
            Company_Size__c = 'Medium',
            Phone_Number__c = '9876543210',
            HR_Contact_Email__c = 'hr@apppartner.com',
            HR_Contact_Name__c = 'HR Lead',
            HR_Contact_Phone__c = '9876543211',
            Website__c = 'https://apppartner.com',
            Partnership_Status__c = 'Active'
        );
        Company__c inactiveCompany = new Company__c(
            Name = 'Inactive Partner Corp',
            Company_Code__c = 'APP102',
            Email__c = 'inactive@apppartner.com',
            Industry__c = 'Information Technology',
            Company_Size__c = 'Medium',
            Phone_Number__c = '9876543212',
            HR_Contact_Email__c = 'hr2@apppartner.com',
            HR_Contact_Name__c = 'HR Two',
            HR_Contact_Phone__c = '9876543213',
            Website__c = 'https://inactivepartner.com',
            Partnership_Status__c = 'Active'
        );
        insert new List<Company__c>{ activeCompany, inactiveCompany };

        List<Job_Posting__c> jobs = new List<Job_Posting__c>{
            new Job_Posting__c(
                Name = 'Open Software Engineer',
                Company__c = activeCompany.Id,
                Application_Deadline__c = Date.today().addDays(30),
                Employment_Type__c = 'On-Campus',
                Job_Description__c = 'Build enterprise applications.',
                Job_Status__c = 'Open',
                Job_Type__c = 'Full-Time',
                Location__c = 'Hyderabad',
                Vacancies__c = 5
            ),
            new Job_Posting__c(
                Name = 'Open Data Analyst',
                Company__c = activeCompany.Id,
                Application_Deadline__c = Date.today().addDays(30),
                Employment_Type__c = 'On-Campus',
                Job_Description__c = 'Analyze campus placement metrics.',
                Job_Status__c = 'Open',
                Job_Type__c = 'Full-Time',
                Location__c = 'Bengaluru',
                Vacancies__c = 3
            ),
            new Job_Posting__c(
                Name = 'Draft QA Engineer',
                Company__c = activeCompany.Id,
                Application_Deadline__c = Date.today().addDays(30),
                Employment_Type__c = 'On-Campus',
                Job_Description__c = 'Draft job posting.',
                Job_Status__c = 'Draft',
                Job_Type__c = 'Full-Time',
                Location__c = 'Pune',
                Vacancies__c = 2
            ),
            new Job_Posting__c(
                Name = 'Inactive Company Open Role',
                Company__c = inactiveCompany.Id,
                Application_Deadline__c = Date.today().addDays(30),
                Employment_Type__c = 'On-Campus',
                Job_Description__c = 'Role for company that becomes inactive.',
                Job_Status__c = 'Open',
                Job_Type__c = 'Full-Time',
                Location__c = 'Chennai',
                Vacancies__c = 1
            )
        };
        insert jobs;

        inactiveCompany.Partnership_Status__c = 'Inactive';
        update inactiveCompany;
    }

    private static Job_Application__c makeApplication(Id studentId, Id jobId) {
        return new Job_Application__c(
            Student__c = studentId,
            Job_Posting__c = jobId,
            Application_Date__c = Date.today(),
            Application_Status__c = 'Applied',
            Applied_Through__c = 'Campus Placement',
            Resume_URL__c = 'https://smartcampus.edu/resumes/sample.pdf'
        );
    }

    @isTest
    static void testValidApplicationInsertAndStatusUpdate() {
        Student__c student = [
            SELECT Id FROM Student__c WHERE Email__c = 'applicant1@smartcampus.edu' LIMIT 1
        ];
        Job_Posting__c openJob = [
            SELECT Id FROM Job_Posting__c WHERE Name = 'Open Software Engineer' LIMIT 1
        ];

        Job_Application__c app = makeApplication(student.Id, openJob.Id);

        Test.startTest();
        insert app;
        update new Job_Application__c(
            Id = app.Id,
            Application_Status__c = 'Shortlisted'
        );
        Test.stopTest();

        Job_Application__c saved = [
            SELECT Application_Status__c, Status_Date__c
            FROM Job_Application__c
            WHERE Id = :app.Id
        ];
        System.assertEquals('Shortlisted', saved.Application_Status__c);
        System.assertEquals(Date.today(), saved.Status_Date__c);
    }

    @isTest
    static void testDraftJobRejected() {
        Student__c student = [
            SELECT Id FROM Student__c WHERE Email__c = 'applicant1@smartcampus.edu' LIMIT 1
        ];
        Job_Posting__c draftJob = [
            SELECT Id FROM Job_Posting__c WHERE Name = 'Draft QA Engineer' LIMIT 1
        ];

        Job_Application__c app = makeApplication(student.Id, draftJob.Id);

        Test.startTest();
        Database.SaveResult result = Database.insert(app, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'Applications are allowed only for open jobs from active company partners'
            )
        );
    }

    @isTest
    static void testInactiveCompanyJobRejected() {
        Student__c student = [
            SELECT Id FROM Student__c WHERE Email__c = 'applicant1@smartcampus.edu' LIMIT 1
        ];
        Job_Posting__c inactiveJob = [
            SELECT Id FROM Job_Posting__c WHERE Name = 'Inactive Company Open Role' LIMIT 1
        ];

        Job_Application__c app = makeApplication(student.Id, inactiveJob.Id);

        Test.startTest();
        Database.SaveResult result = Database.insert(app, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'Applications are allowed only for open jobs from active company partners'
            )
        );
    }

    @isTest
    static void testDuplicateApplicationOnInsertRejected() {
        Student__c student = [
            SELECT Id FROM Student__c WHERE Email__c = 'applicant1@smartcampus.edu' LIMIT 1
        ];
        Job_Posting__c openJob = [
            SELECT Id FROM Job_Posting__c WHERE Name = 'Open Software Engineer' LIMIT 1
        ];

        insert makeApplication(student.Id, openJob.Id);
        Job_Application__c duplicate = makeApplication(student.Id, openJob.Id);

        Test.startTest();
        Database.SaveResult result = Database.insert(duplicate, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'A student cannot apply twice for the same job'
            )
        );
    }

    @isTest
    static void testDuplicateApplicationOnUpdateRejected() {
        Student__c student = [
            SELECT Id FROM Student__c WHERE Email__c = 'applicant1@smartcampus.edu' LIMIT 1
        ];
        Job_Posting__c job1 = [
            SELECT Id FROM Job_Posting__c WHERE Name = 'Open Software Engineer' LIMIT 1
        ];
        Job_Posting__c job2 = [
            SELECT Id FROM Job_Posting__c WHERE Name = 'Open Data Analyst' LIMIT 1
        ];

        Job_Application__c app1 = makeApplication(student.Id, job1.Id);
        Job_Application__c app2 = makeApplication(student.Id, job2.Id);
        insert new List<Job_Application__c>{ app1, app2 };

        Job_Application__c updateApp = new Job_Application__c(
            Id = app2.Id,
            Job_Posting__c = job1.Id
        );

        Test.startTest();
        Database.SaveResult result = Database.update(updateApp, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'A student cannot apply twice for the same job'
            )
        );
    }

    @isTest
    static void testNullAndEmptyGuard() {
        Test.startTest();
        JobApplicationTriggerHandler.validateApplications(null, null);
        JobApplicationTriggerHandler.validateApplications(
            new List<Job_Application__c>(),
            null
        );
        Test.stopTest();

        System.assert(true, 'Null and empty inputs should return safely.');
    }

    @isTest
    static void testBulk200Applications() {
        Department__c dept = [SELECT Id FROM Department__c LIMIT 1];
        Job_Posting__c openJob = [
            SELECT Id FROM Job_Posting__c WHERE Name = 'Open Software Engineer' LIMIT 1
        ];

        List<Student__c> bulkStudents = new List<Student__c>();
        for (Integer i = 0; i < 200; i++) {
            bulkStudents.add(
                new Student__c(
                    Name = 'Bulk Student ' + i,
                    Department__c = dept.Id,
                    Email__c = 'bulkstudent' + i + '@smartcampus.edu'
                )
            );
        }
        insert bulkStudents;

        List<Job_Application__c> bulkApps = new List<Job_Application__c>();
        for (Student__c s : bulkStudents) {
            bulkApps.add(makeApplication(s.Id, openJob.Id));
        }

        Test.startTest();
        Database.SaveResult[] results = Database.insert(bulkApps, false);
        Test.stopTest();

        Integer successCount = 0;
        for (Database.SaveResult sr : results) {
            if (sr.isSuccess()) {
                successCount++;
            }
        }
        System.assertEquals(200, successCount, 'All 200 valid applications should succeed.');
    }
}
