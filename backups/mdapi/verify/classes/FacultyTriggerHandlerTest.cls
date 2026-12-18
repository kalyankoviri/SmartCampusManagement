@isTest
private class FacultyTriggerHandlerTest {

    @testSetup
    static void setupData() {

        Department__c dept = new Department__c(
            Name = 'Faculty Test Department'
        );

        insert dept;
    }

    @isTest
    static void testFacultyInsertWithoutEmail() {

        Department__c dept = [
            SELECT Id FROM Department__c LIMIT 1
        ];

        Faculty__c f = new Faculty__c(
            Name = 'Test Faculty',
            Department__c = dept.Id
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(f, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(result.getErrors().size() > 0);
    }

    @isTest
    static void testFacultyInsertWithEmail() {

        Department__c dept = [
            SELECT Id FROM Department__c LIMIT 1
        ];

        Faculty__c f = new Faculty__c(
            Name = 'Valid Test Faculty',
            Department__c = dept.Id,
            Email__c = 'facultytest@gmail.com',
            Joining_Date__c = Date.today(),
            Experience_Years__c = 5
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(f, false);
        Test.stopTest();

        System.assertEquals(
            true,
            result.isSuccess(),
            'Faculty with valid details should be created.'
        );
    }

    @isTest
    static void testFacultyFutureJoiningDate() {

        Department__c dept = [
            SELECT Id FROM Department__c LIMIT 1
        ];

        Faculty__c f = new Faculty__c(
            Name = 'Future Faculty',
            Department__c = dept.Id,
            Email__c = 'futurefaculty@gmail.com',
            Joining_Date__c = Date.today().addDays(10),
            Experience_Years__c = 5
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(f, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(result.getErrors().size() > 0);
    }

    @isTest
    static void testFacultyNegativeExperience() {

        Department__c dept = [
            SELECT Id FROM Department__c LIMIT 1
        ];

        Faculty__c f = new Faculty__c(
            Name = 'Negative Experience Faculty',
            Department__c = dept.Id,
            Email__c = 'negativefaculty@gmail.com',
            Joining_Date__c = Date.today(),
            Experience_Years__c = -1
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(f, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(result.getErrors().size() > 0);
    }

    @isTest
    static void testFacultyUpdateWithoutEmail() {

        Department__c dept = [
            SELECT Id FROM Department__c LIMIT 1
        ];

        Faculty__c f = new Faculty__c(
            Name = 'Update Test Faculty',
            Department__c = dept.Id,
            Email__c = 'updatefaculty@gmail.com',
            Joining_Date__c = Date.today(),
            Experience_Years__c = 5
        );

        insert f;

        f.Email__c = null;

        Test.startTest();
        Database.SaveResult result = Database.update(f, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(result.getErrors().size() > 0);
    }
}