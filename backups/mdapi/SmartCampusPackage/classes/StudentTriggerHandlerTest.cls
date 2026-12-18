@isTest
private class StudentTriggerHandlerTest {

    @testSetup
    static void setupData() {
        Department__c dept = new Department__c(
            Name = 'Test Department'
        );
        insert dept;
    }

    @isTest
    static void testStudentInsertWithoutEmail() {

        Department__c dept = [
            SELECT Id FROM Department__c LIMIT 1
        ];

        Student__c s = new Student__c(
            Name = 'Test Student',
            Department__c = dept.Id
        );

        Test.startTest();

        Database.SaveResult result = Database.insert(s, false);

        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(result.getErrors().size() > 0);
    }

    @isTest
    static void testStudentInsertWithEmail() {

        Department__c dept = [
            SELECT Id FROM Department__c LIMIT 1
        ];

        Student__c s = new Student__c(
            Name = 'Valid Test Student',
            Department__c = dept.Id,
            Email__c = 'validtest@gmail.com'
        );

        Test.startTest();

        Database.SaveResult result = Database.insert(s, false);

        Test.stopTest();

        System.assertEquals(
            true,
            result.isSuccess(),
            'Student with valid Email should be created.'
        );
    }

    @isTest
    static void testStudentUpdateWithoutEmail() {

        Department__c dept = [
            SELECT Id FROM Department__c LIMIT 1
        ];

        Student__c s = new Student__c(
            Name = 'Update Test Student',
            Department__c = dept.Id,
            Email__c = 'update@gmail.com'
        );

        insert s;

        s.Email__c = null;

        Test.startTest();

        Database.SaveResult result = Database.update(s, false);

        Test.stopTest();

        System.assertEquals(
            false,
            result.isSuccess(),
            'Student update should fail when Email is empty.'
        );

        System.assert(
            result.getErrors().size() > 0,
            'An error should be returned.'
        );

        System.debug(
            'Update Error: ' + result.getErrors()[0].getMessage()
        );
    }
}