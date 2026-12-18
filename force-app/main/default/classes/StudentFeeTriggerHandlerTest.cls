@isTest
private class StudentFeeTriggerHandlerTest {

    @testSetup
    static void setupData() {

        Department__c dept = new Department__c(
            Name = 'Student Fee Test Department'
        );
        insert dept;

        Student__c student = new Student__c(
            Name = 'Student Fee Test Student',
            Department__c = dept.Id,
            Email__c = 'studentfee@gmail.com'
        );
        insert student;

        Faculty__c faculty = new Faculty__c(
            Name = 'Student Fee Test Faculty',
            Department__c = dept.Id,
            Email__c = 'studentfeefaculty@gmail.com',
            Joining_Date__c = Date.today(),
            Experience_Years__c = 5
        );
        insert faculty;

        Course__c course = new Course__c(
            Name = 'Student Fee Test Course',
            Course_Code__c = 'SFT101',
            Department__c = dept.Id,
            Course_Coordinator__c = faculty.Id,
            Description__c = 'Student fee test course.',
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
            Name = 'Student Fee Test Term',
            Academic_Year__c = '2026-2027',
            Semester__c = 'Semester 1',
            Status__c = 'Upcoming',
            Start_Date__c = Date.today().addDays(10),
            End_Date__c = Date.today().addDays(180),
            Registration_Start_Date__c = Date.today().addDays(1),
            Registration_End_Date__c = Date.today().addDays(5),
            Description__c = 'Student fee test term.'
        );
        insert term;

        Fee_Structure__c fee1 = makeStructure(
            course.Id,
            term.Id,
            'Tuition Fee'
        );

        Fee_Structure__c fee2 = makeStructure(
            course.Id,
            term.Id,
            'Laboratory Fee'
        );

        insert new List<Fee_Structure__c>{fee1, fee2};
    }

    private static Fee_Structure__c makeStructure(
        Id courseId,
        Id termId,
        String category
    ) {
        return new Fee_Structure__c(
            Course__c = courseId,
            Academic_Term__c = termId,
            Fee_Category__c = category,
            Fee_Amount__c = 1000,
            Late_Fee__c = 0,
            Due_Date__c = Date.today().addDays(30),
            Mandatory__c = false,
            Status__c = 'Active'
        );
    }

    private static Student_Fee__c makeStudentFee() {
        return new Student_Fee__c(
            Student__c = [
                SELECT Id FROM Student__c LIMIT 1
            ].Id,
            Fee_Structure__c = [
                SELECT Id FROM Fee_Structure__c
                WHERE Fee_Category__c = 'Tuition Fee'
                LIMIT 1
            ].Id,
            Academic_Term__c = [
                SELECT Id FROM Academic_Term__c LIMIT 1
            ].Id,
            Total_Fee__c = 1000,
            Amount_Paid__c = 0,
            Discount__c = 0,
            Late_Fee__c = 0,
            Due_Date__c = Date.today().addDays(30),
            Payment_Status__c = 'Pending'
        );
    }

    @isTest
    static void testValidStudentFee() {
        Test.startTest();
        insert makeStudentFee();
        Test.stopTest();

        System.assertEquals(
            1,
            [SELECT COUNT() FROM Student_Fee__c]
        );
    }

    @isTest
    static void testDuplicateStudentFeeRejected() {
        insert makeStudentFee();

        Student_Fee__c duplicateFee = makeStudentFee();

        Test.startTest();
        Database.SaveResult result =
            Database.insert(duplicateFee, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'A fee assignment already exists'
            )
        );
    }

    @isTest
    static void testFeeStructureChangeAfterAmountPaidRejected() {
        Student_Fee__c fee = makeStudentFee();
        insert fee;

        Student_Fee__c paymentUpdate = new Student_Fee__c(
            Id = fee.Id,
            Amount_Paid__c = 100
        );
        update paymentUpdate;

        Id anotherStructure = [
            SELECT Id FROM Fee_Structure__c
            WHERE Fee_Category__c = 'Laboratory Fee'
            LIMIT 1
        ].Id;

        Student_Fee__c updateRecord = new Student_Fee__c(
            Id = fee.Id,
            Fee_Structure__c = anotherStructure
        );

        Test.startTest();
        Database.SaveResult result =
            Database.update(updateRecord, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'cannot be changed after payment'
            )
        );
    }

    @isTest
    static void testFeeStructureChangeAfterSuccessfulPaymentRejected() {
        Student_Fee__c fee = makeStudentFee();
        insert fee;

        Payment__c payment = new Payment__c(
            Student_Fee__c = fee.Id,
            Student__c = fee.Student__c,
            Payment_Amount__c = 100,
            Payment_Date__c = Date.today(),
            Payment_Method__c = 'UPI',
            Payment_Status__c = 'Successful',
            Receipt_Generated__c = true,
            Transaction_ID__c = 'TXN12345'
        );
        insert payment;

        Id anotherStructure = [
            SELECT Id FROM Fee_Structure__c
            WHERE Fee_Category__c = 'Laboratory Fee'
            LIMIT 1
        ].Id;

        Student_Fee__c updateRecord = new Student_Fee__c(
            Id = fee.Id,
            Fee_Structure__c = anotherStructure
        );

        Test.startTest();
        Database.SaveResult result =
            Database.update(updateRecord, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'cannot be changed after payment'
            )
        );
    }

    @isTest
    static void testBulkDuplicateStudentFees() {
        List<Student_Fee__c> fees =
            new List<Student_Fee__c>{
                makeStudentFee(),
                makeStudentFee()
            };

        Test.startTest();
        Database.SaveResult[] results =
            Database.insert(fees, false);
        Test.stopTest();

        System.assertEquals(true, results[0].isSuccess());
        System.assertEquals(false, results[1].isSuccess());

        System.assertEquals(
            1,
            [SELECT COUNT() FROM Student_Fee__c]
        );
    }
}
