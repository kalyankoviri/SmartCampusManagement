@isTest
private class PaymentTriggerHandlerTest {

    @testSetup
    static void setupData() {

        Department__c dept = new Department__c(
            Name = 'Payment Test Department'
        );
        insert dept;

        Student__c student = new Student__c(
            Name = 'Payment Test Student',
            Department__c = dept.Id,
            Email__c = 'paymentstudent@gmail.com'
        );
        insert student;

        Faculty__c faculty = new Faculty__c(
            Name = 'Payment Test Faculty',
            Department__c = dept.Id,
            Email__c = 'paymentfaculty@gmail.com',
            Joining_Date__c = Date.today(),
            Experience_Years__c = 5
        );
        insert faculty;

        Course__c course = new Course__c(
            Name = 'Payment Test Course',
            Course_Code__c = 'PAY101',
            Department__c = dept.Id,
            Course_Coordinator__c = faculty.Id,
            Description__c = 'Payment test course description.',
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
            Name = 'Payment Test Term',
            Academic_Year__c = '2026-2027',
            Semester__c = 'Semester 1',
            Status__c = 'Upcoming',
            Start_Date__c = Date.today().addDays(10),
            End_Date__c = Date.today().addDays(180),
            Registration_Start_Date__c = Date.today().addDays(1),
            Registration_End_Date__c = Date.today().addDays(5),
            Description__c = 'Payment test academic term.'
        );
        insert term;

        Fee_Structure__c structure = new Fee_Structure__c(
            Course__c = course.Id,
            Academic_Term__c = term.Id,
            Fee_Category__c = 'Tuition Fee',
            Fee_Amount__c = 1000,
            Late_Fee__c = 0,
            Due_Date__c = Date.today().addDays(30),
            Mandatory__c = false,
            Status__c = 'Active'
        );
        insert structure;

        Student_Fee__c fee = new Student_Fee__c(
            Student__c = student.Id,
            Fee_Structure__c = structure.Id,
            Academic_Term__c = term.Id,
            Total_Fee__c = 1000,
            Amount_Paid__c = 0,
            Discount__c = 0,
            Late_Fee__c = 0,
            Due_Date__c = Date.today().addDays(30),
            Payment_Status__c = 'Pending'
        );
        insert fee;
    }

    private static Payment__c makePayment(String status) {
        Student_Fee__c fee = [
            SELECT Id, Student__c
            FROM Student_Fee__c
            LIMIT 1
        ];

        Payment__c payment = new Payment__c(
            Student_Fee__c = fee.Id,
            Student__c = fee.Student__c,
            Payment_Amount__c = 100,
            Payment_Date__c = Date.today(),
            Payment_Method__c = 'UPI',
            Payment_Status__c = status
        );

        if (status == 'Successful' || status == 'Refunded') {
            payment.Receipt_Generated__c = true;
            payment.Transaction_ID__c = 'TXN12345';
        }

        return payment;
    }

    @isTest
    static void testInitiatedToPending() {
        Payment__c payment = makePayment('Initiated');
        insert payment;

        Payment__c updateRecord = new Payment__c(
            Id = payment.Id,
            Payment_Status__c = 'Pending'
        );

        Test.startTest();
        update updateRecord;
        Test.stopTest();

        System.assertEquals(
            'Pending',
            [SELECT Payment_Status__c FROM Payment__c
             WHERE Id = :payment.Id].Payment_Status__c
        );
    }

    @isTest
    static void testPendingToSuccessful() {
        Payment__c payment = makePayment('Pending');
        insert payment;

        Payment__c updateRecord = new Payment__c(
            Id = payment.Id,
            Payment_Status__c = 'Successful',
            Receipt_Generated__c = true,
            Transaction_ID__c = 'TXN22345'
        );

        Test.startTest();
        update updateRecord;
        Test.stopTest();

        System.assertEquals(
            'Successful',
            [SELECT Payment_Status__c FROM Payment__c
             WHERE Id = :payment.Id].Payment_Status__c
        );
    }

    @isTest
    static void testInvalidInitiatedToRefunded() {
        Payment__c payment = makePayment('Initiated');
        insert payment;

        Payment__c updateRecord = new Payment__c(
            Id = payment.Id,
            Payment_Status__c = 'Refunded',
            Transaction_ID__c = 'TXN32345'
        );

        Test.startTest();
        Database.SaveResult result =
            Database.update(updateRecord, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'Invalid payment status transition'
            ),
            'Actual DML error: ' + result.getErrors()[0].getMessage()
        );
    }

    @isTest
    static void testSuccessfulPaymentDetailsLocked() {
        Payment__c payment = makePayment('Successful');
        insert payment;

        Payment__c updateRecord = new Payment__c(
            Id = payment.Id,
            Payment_Amount__c = 200
        );

        Test.startTest();
        Database.SaveResult result =
            Database.update(updateRecord, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'Successful payment details are locked'
            )
        );
    }

    @isTest
    static void testSuccessfulPaymentCanBeRefunded() {
        Payment__c payment = makePayment('Successful');
        insert payment;

        Payment__c updateRecord = new Payment__c(
            Id = payment.Id,
            Payment_Status__c = 'Refunded'
        );

        Test.startTest();
        Database.SaveResult result =
            Database.update(updateRecord, false);
        Test.stopTest();

        System.assertEquals(true, result.isSuccess());

        System.assertEquals(
            'Refunded',
            [SELECT Payment_Status__c FROM Payment__c
             WHERE Id = :payment.Id].Payment_Status__c
        );
    }

    @isTest
    static void testFailedPaymentCannotBeModified() {
        Payment__c payment = makePayment('Failed');
        insert payment;

        Payment__c updateRecord = new Payment__c(
            Id = payment.Id,
            Payment_Reference__c = 'Updated Reference'
        );

        Test.startTest();
        Database.SaveResult result =
            Database.update(updateRecord, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains(
                'Failed or refunded payments cannot be modified'
            )
        );
    }

    @isTest
    static void testDeleteUndeleteAndPendingInvalidTransition() {
        Payment__c pending = makePayment('Pending');
        insert pending;

        Payment__c badTransition = new Payment__c(
            Id = pending.Id,
            Payment_Status__c = 'Refunded'
        );

        Payment__c successPay = makePayment('Successful');
        insert successPay;

        Test.startTest();
        Database.SaveResult badRes = Database.update(badTransition, false);
        System.assertEquals(false, badRes.isSuccess(), 'Pending -> Refunded should fail');

        delete successPay;
        undelete successPay;
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM Payment__c WHERE Id = :successPay.Id]);
    }
}
