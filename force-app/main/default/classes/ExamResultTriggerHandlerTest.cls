@isTest
private class ExamResultTriggerHandlerTest {

    @testSetup
    static void setupData() {
        Department__c dept = new Department__c(
            Name = 'Result Test Department'
        );
        insert dept;

        Student__c student = new Student__c(
            Name = 'Result Test Student',
            Department__c = dept.Id,
            Email__c = 'resulttest@gmail.com'
        );
        insert student;

        Faculty__c faculty = new Faculty__c(
            Name = 'Result Test Faculty',
            Department__c = dept.Id,
            Email__c = 'resultfaculty@gmail.com',
            Joining_Date__c = Date.today(),
            Experience_Years__c = 5
        );
        insert faculty;

        Course__c course = new Course__c(
            Name = 'Result Test Course',
            Course_Code__c = 'RES101',
            Department__c = dept.Id,
            Course_Coordinator__c = faculty.Id,
            Description__c = 'Result test course.',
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
            Name = 'Result Test Subject',
            Subject_Code__c = 'RES101',
            Subject_Name__c = 'Programming',
            Course__c = course.Id,
            Faculty__c = faculty.Id,
            Subject_Type__c = 'Core',
            Credits__c = 4,
            Maximum_Marks__c = 100,
            Passing_Marks__c = 40,
            Semester_Number__c = 1,
            Description__c = 'Result test subject.',
            Status__c = 'Active'
        );
        insert subject;

        Academic_Term__c term = new Academic_Term__c(
            Name = 'Result Test Term',
            Academic_Year__c = '2026-2027',
            Semester__c = 'Semester 1',
            Status__c = 'Upcoming',
            Start_Date__c = Date.today().addDays(10),
            End_Date__c = Date.today().addDays(180),
            Registration_Start_Date__c = Date.today().addDays(1),
            Registration_End_Date__c = Date.today().addDays(5),
            Description__c = 'Result test academic term.'
        );
        insert term;
    }

    private static Examination__c createExam(String status) {
        Course_Subject__c subject = [
            SELECT Id, Course__c
            FROM Course_Subject__c
            LIMIT 1
        ];

        Academic_Term__c term = [
            SELECT Id
            FROM Academic_Term__c
            LIMIT 1
        ];

        Examination__c exam = new Examination__c(
            Course__c = subject.Course__c,
            Course_Subject__c = subject.Id,
            Academic_Term__c = term.Id,
            Exam_Date__c = Date.today(),
            Start_Time__c = Time.newInstance(9, 0, 0, 0),
            End_Time__c = Time.newInstance(11, 0, 0, 0),
            Exam_Status__c = status,
            Exam_Type__c = 'Mid Examination',
            Examination_Venue__c = 'Result Test Hall',
            Maximum_Marks__c = 100,
            Passing_Marks__c = 40
        );

        insert exam;
        return exam;
    }

    private static Exam_Result__c createResult(
        Id studentId,
        Id examId,
        Boolean published
    ) {
        return new Exam_Result__c(
            Student__c = studentId,
            Examination__c = examId,
            Marks_Obtained__c = 80,
            Maximum_Marks__c = 100,
            Result_Date__c = Date.today(),
            Published__c = published
        );
    }

    @isTest
    static void testValidResultInsert() {
        Student__c student = [
            SELECT Id FROM Student__c LIMIT 1
        ];

        Examination__c exam = createExam('Scheduled');

        Exam_Result__c result = createResult(
            student.Id,
            exam.Id,
            false
        );

        Test.startTest();
        insert result;
        Test.stopTest();

        System.assertNotEquals(null, result.Id);
    }

    @isTest
    static void testDuplicateResultRejected() {
        Student__c student = [
            SELECT Id FROM Student__c LIMIT 1
        ];

        Examination__c exam = createExam('Scheduled');

        insert createResult(student.Id, exam.Id, false);

        Exam_Result__c duplicateResult = createResult(
            student.Id,
            exam.Id,
            false
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(
            duplicateResult,
            false
        );
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testPublishedMarksCannotChange() {
        Student__c student = [
            SELECT Id FROM Student__c LIMIT 1
        ];

        Examination__c exam = createExam('Completed');

        Exam_Result__c result = createResult(
            student.Id,
            exam.Id,
            true
        );
        insert result;

        Exam_Result__c updateRecord = new Exam_Result__c(
            Id = result.Id,
            Marks_Obtained__c = 95
        );

        Test.startTest();
        Database.SaveResult saveResult = Database.update(
            updateRecord,
            false
        );
        Test.stopTest();

        System.assertEquals(false, saveResult.isSuccess());
        System.assert(
            saveResult.getErrors()[0].getMessage().contains(
                'Marks cannot be changed'
            )
        );
    }

    @isTest
    static void testBulkDuplicateResults() {
        Student__c student = [
            SELECT Id FROM Student__c LIMIT 1
        ];

        Examination__c exam = createExam('Scheduled');

        List<Exam_Result__c> results = new List<Exam_Result__c>{
            createResult(student.Id, exam.Id, false),
            createResult(student.Id, exam.Id, false)
        };

        Test.startTest();
        Database.SaveResult[] saveResults = Database.insert(
            results,
            false
        );
        Test.stopTest();

        System.assertEquals(true, saveResults[0].isSuccess());
        System.assertEquals(false, saveResults[1].isSuccess());
    }

    @isTest
    static void testPublishedRemarksCanChange() {
        Student__c student = [
            SELECT Id FROM Student__c LIMIT 1
        ];

        Examination__c exam = createExam('Completed');

        Exam_Result__c result = createResult(
            student.Id,
            exam.Id,
            true
        );
        insert result;

        Exam_Result__c updateRecord = new Exam_Result__c(
            Id = result.Id,
            Remarks__c = 'Reviewed successfully'
        );

        Test.startTest();
        Database.SaveResult saveResult = Database.update(
            updateRecord,
            false
        );
        Test.stopTest();

        System.assertEquals(
            true,
            saveResult.isSuccess(),
            'Remarks should be editable after publication.'
        );
    }
}
