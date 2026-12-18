@isTest
private class FeeStructureTriggerHandlerTest {

    @testSetup
    static void setupData() {
        Department__c dept = new Department__c(
            Name = 'Fee Test Department'
        );
        insert dept;

        Faculty__c faculty = new Faculty__c(
            Name = 'Fee Test Faculty',
            Department__c = dept.Id,
            Email__c = 'feetfaculty@gmail.com',
            Joining_Date__c = Date.today(),
            Experience_Years__c = 5
        );
        insert faculty;

        Course__c course = new Course__c(
            Name = 'Fee Test Course',
            Course_Code__c = 'FEE101',
            Department__c = dept.Id,
            Course_Coordinator__c = faculty.Id,
            Description__c = 'Fee test course description.',
            Eligibility_Criteria__c = 'Completed qualifying education.',
            Course_Duration__c = 3,
            Course_Fee__c = 10000,
            Total_Seats__c = 30,
            Course_Type__c = 'Undergraduate',
            Course_Level__c = 'Undergraduate',
            Status__c = 'Active'
        );
        insert course;

        Academic_Term__c term = new Academic_Term__c(
            Name = 'Fee Test Term',
            Academic_Year__c = '2026-2027',
            Semester__c = 'Semester 1',
            Status__c = 'Upcoming',
            Start_Date__c = Date.today().addDays(10),
            End_Date__c = Date.today().addDays(180),
            Registration_Start_Date__c = Date.today().addDays(1),
            Registration_End_Date__c = Date.today().addDays(5),
            Description__c = 'Fee test academic term.'
        );
        insert term;
    }

    private static Fee_Structure__c makeFee(String status) {
        return new Fee_Structure__c(
            Course__c = [
                SELECT Id FROM Course__c LIMIT 1
            ].Id,
            Academic_Term__c = [
                SELECT Id FROM Academic_Term__c LIMIT 1
            ].Id,
            Fee_Category__c = 'Tuition Fee',
            Fee_Amount__c = 1000,
            Late_Fee__c = 100,
            Due_Date__c = Date.today().addDays(30),
            Mandatory__c = false,
            Status__c = status
        );
    }

    @isTest
    static void testValidActiveFee() {
        Test.startTest();
        insert makeFee('Active');
        Test.stopTest();

        System.assertEquals(
            1,
            [SELECT COUNT() FROM Fee_Structure__c]
        );
    }

    @isTest
    static void testDuplicateActiveFeeRejected() {
        insert makeFee('Active');

        Fee_Structure__c duplicateFee = makeFee('Active');

        Test.startTest();
        Database.SaveResult result =
            Database.insert(duplicateFee, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'An active fee structure already exists'
            )
        );
    }

    @isTest
    static void testInactiveFeeDoesNotBlockActiveFee() {
        insert makeFee('Inactive');

        Test.startTest();
        insert makeFee('Active');
        Test.stopTest();

        System.assertEquals(
            2,
            [SELECT COUNT() FROM Fee_Structure__c]
        );
    }

    @isTest
    static void testCancelledFeeDoesNotBlockActiveFee() {
        insert makeFee('Cancelled');

        Test.startTest();
        insert makeFee('Active');
        Test.stopTest();

        System.assertEquals(
            2,
            [SELECT COUNT() FROM Fee_Structure__c]
        );
    }

    @isTest
    static void testBulkDuplicateFees() {
        List<Fee_Structure__c> fees =
            new List<Fee_Structure__c>{
                makeFee('Active'),
                makeFee('Active')
            };

        Test.startTest();
        Database.SaveResult[] results =
            Database.insert(fees, false);
        Test.stopTest();

        System.assertEquals(true, results[0].isSuccess());
        System.assertEquals(false, results[1].isSuccess());

        System.assertEquals(
            1,
            [SELECT COUNT() FROM Fee_Structure__c]
        );
    }

    @isTest
    static void testUpdateActiveFeeAndMixedBatch() {
        Fee_Structure__c activeFee = makeFee('Active');
        insert activeFee;

        // Valid update exercises beforeUpdate()
        update new Fee_Structure__c(Id = activeFee.Id, Fee_Amount__c = 42000);

        // Mixed batch with one Active (different Fee_Category__c) and one Inactive exercises line 73 continue
        Fee_Structure__c activeLabFee = makeFee('Active');
        activeLabFee.Fee_Category__c = 'Laboratory Fee';
        Fee_Structure__c inactiveFee = makeFee('Inactive');

        Test.startTest();
        Database.SaveResult[] results = Database.insert(
            new List<Fee_Structure__c>{ activeLabFee, inactiveFee },
            false
        );
        Test.stopTest();

        System.assertEquals(
            true,
            results[0].isSuccess(),
            'Active lab fee failed: ' + (results[0].isSuccess() ? '' : results[0].getErrors()[0].getMessage())
        );
        System.assertEquals(
            true,
            results[1].isSuccess(),
            'Inactive fee failed: ' + (results[1].isSuccess() ? '' : results[1].getErrors()[0].getMessage())
        );
    }
}
