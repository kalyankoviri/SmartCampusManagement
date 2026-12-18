@isTest
private class ExaminationTriggerHandlerTest {

    @testSetup
    static void setupData() {
        Department__c dept = new Department__c(
            Name = 'Exam Test Department'
        );
        insert dept;

        Faculty__c faculty = new Faculty__c(
            Name = 'Exam Test Faculty',
            Department__c = dept.Id,
            Email__c = 'examtest@gmail.com',
            Joining_Date__c = Date.today(),
            Experience_Years__c = 5
        );
        insert faculty;

        Course__c course = new Course__c(
            Name = 'Exam Test Course',
            Course_Code__c = 'EXM101',
            Department__c = dept.Id,
            Course_Coordinator__c = faculty.Id,
            Description__c = 'Examination test course.',
            Eligibility_Criteria__c = 'Completed qualifying education.',
            Course_Duration__c = 3,
            Course_Fee__c = 10000,
            Total_Seats__c = 30,
            Course_Type__c = 'Undergraduate',
            Course_Level__c = 'Undergraduate',
            Status__c = 'Active'
        );
        insert course;

        Course_Subject__c subject = new Course_Subject__c(
            Name = 'Exam Test Subject',
            Subject_Code__c = 'EXM101',
            Subject_Name__c = 'Programming',
            Course__c = course.Id,
            Faculty__c = faculty.Id,
            Subject_Type__c = 'Core',
            Credits__c = 4,
            Maximum_Marks__c = 100,
            Passing_Marks__c = 40,
            Semester_Number__c = 1,
            Description__c = 'Examination test subject.',
            Status__c = 'Active'
        );
        insert subject;

        Academic_Term__c term = new Academic_Term__c(
            Name = 'Exam Test Term',
            Academic_Year__c = '2026-2027',
            Semester__c = 'Semester 1',
            Status__c = 'Upcoming',
            Start_Date__c = Date.today().addDays(10),
            End_Date__c = Date.today().addDays(180),
            Registration_Start_Date__c = Date.today().addDays(1),
            Registration_End_Date__c = Date.today().addDays(5),
            Description__c = 'Examination test academic term.'
        );
        insert term;
    }

    private static Examination__c createExam(
        Time startTime,
        Time endTime,
        String status
    ) {
        Course_Subject__c subject = [
            SELECT Id, Course__c
            FROM Course_Subject__c
            LIMIT 1
        ];

        Academic_Term__c term = [
            SELECT Id, Start_Date__c
            FROM Academic_Term__c
            LIMIT 1
        ];

        return new Examination__c(
            Course__c = subject.Course__c,
            Course_Subject__c = subject.Id,
            Academic_Term__c = term.Id,
            Exam_Date__c = term.Start_Date__c.addDays(2),
            Start_Time__c = startTime,
            End_Time__c = endTime,
            Exam_Status__c = status,
            Exam_Type__c = 'Mid Examination',
            Examination_Venue__c = 'Exam Hall 1',
            Maximum_Marks__c = 100,
            Passing_Marks__c = 40
        );
    }

    @isTest
    static void testValidExam() {
        Examination__c exam = createExam(
            Time.newInstance(9, 0, 0, 0),
            Time.newInstance(11, 0, 0, 0),
            'Scheduled'
        );

        Test.startTest();
        insert exam;
        Test.stopTest();

        System.assertNotEquals(null, exam.Id);
    }

    @isTest
    static void testExistingExamOverlap() {
        insert createExam(
            Time.newInstance(9, 0, 0, 0),
            Time.newInstance(11, 0, 0, 0),
            'Scheduled'
        );

        Examination__c secondExam = createExam(
            Time.newInstance(10, 0, 0, 0),
            Time.newInstance(12, 0, 0, 0),
            'Scheduled'
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(secondExam, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testBackToBackExamsAllowed() {
        insert createExam(
            Time.newInstance(9, 0, 0, 0),
            Time.newInstance(11, 0, 0, 0),
            'Scheduled'
        );

        Examination__c secondExam = createExam(
            Time.newInstance(11, 0, 0, 0),
            Time.newInstance(12, 0, 0, 0),
            'Scheduled'
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(secondExam, false);
        Test.stopTest();

        System.assertEquals(true, result.isSuccess());
    }

    @isTest
    static void testCancelledExamDoesNotBlock() {
        insert createExam(
            Time.newInstance(9, 0, 0, 0),
            Time.newInstance(11, 0, 0, 0),
            'Cancelled'
        );

        Examination__c secondExam = createExam(
            Time.newInstance(9, 30, 0, 0),
            Time.newInstance(10, 30, 0, 0),
            'Scheduled'
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(secondExam, false);
        Test.stopTest();

        System.assertEquals(true, result.isSuccess());
    }

    @isTest
    static void testBulkOverlappingExams() {
        List<Examination__c> exams = new List<Examination__c>{
            createExam(
                Time.newInstance(9, 0, 0, 0),
                Time.newInstance(11, 0, 0, 0),
                'Scheduled'
            ),
            createExam(
                Time.newInstance(10, 0, 0, 0),
                Time.newInstance(12, 0, 0, 0),
                'Scheduled'
            )
        };

        Test.startTest();
        Database.SaveResult[] results = Database.insert(exams, false);
        Test.stopTest();

        System.assertEquals(false, results[0].isSuccess());
        System.assertEquals(false, results[1].isSuccess());
    }
}
