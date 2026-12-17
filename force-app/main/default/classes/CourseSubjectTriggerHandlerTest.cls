
@isTest
private class CourseSubjectTriggerHandlerTest {

    @testSetup
    static void setupData() {

        Department__c dept = new Department__c(
            Name = 'Subject Test Department'
        );
        insert dept;

        Faculty__c faculty = new Faculty__c(
            Name = 'Subject Test Faculty',
            Department__c = dept.Id,
            Email__c = 'subjecttestfaculty@gmail.com',
            Joining_Date__c = Date.today(),
            Experience_Years__c = 5
        );
        insert faculty;

        Course__c course = new Course__c(
            Name = 'Subject Test Course',
            Course_Code__c = 'SUB101',
            Department__c = dept.Id,
            Course_Coordinator__c = faculty.Id,
            Description__c = 'Test course description.',
            Eligibility_Criteria__c = 'Completed qualifying education.',
            Course_Duration__c = 3,
            Course_Fee__c = 10000,
            Total_Seats__c = 30,
            Course_Type__c = 'Undergraduate',
            Course_Level__c = '- Undergraduate',
            Status__c = 'Active'
        );
        insert course;
    }

    private static Course_Subject__c createSubject() {

        Course__c course = [
            SELECT Id FROM Course__c LIMIT 1
        ];

        Faculty__c faculty = [
            SELECT Id FROM Faculty__c LIMIT 1
        ];

        return new Course_Subject__c(
            Name = 'Test Subject',
            Subject_Code__c = 'SUB001',
            Subject_Name__c = 'Programming',
            Course__c = course.Id,
            Faculty__c = faculty.Id,
            Subject_Type__c = '- Core',
            Credits__c = 4,
            Maximum_Marks__c = 100,
            Passing_Marks__c = 40,
            Semester_Number__c = 1,
            Description__c = 'Test subject description.',
            Status__c = '- Active'
        );
    }

    @isTest
    static void testValidSubjectInsert() {

        Course_Subject__c s = createSubject();

        Database.SaveResult result = Database.insert(s, false);

        System.assertEquals(
            true,
            result.isSuccess(),
            'Subject creation failed: ' +
            (result.getErrors().size() > 0
                ? result.getErrors()[0].getMessage()
                : 'Unknown error')
        );
    }

    @isTest
    static void testSubjectWithoutCode() {

        Course_Subject__c s = createSubject();
        s.Subject_Code__c = null;

        Database.SaveResult result = Database.insert(s, false);

        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testSubjectWithoutName() {

        Course_Subject__c s = createSubject();
        s.Subject_Name__c = null;

        Database.SaveResult result = Database.insert(s, false);

        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testInvalidCredits() {

        Course_Subject__c s = createSubject();
        s.Credits__c = 0;

        Database.SaveResult result = Database.insert(s, false);

        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testInvalidMaximumMarks() {

        Course_Subject__c s = createSubject();
        s.Maximum_Marks__c = 0;

        Database.SaveResult result = Database.insert(s, false);

        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testInvalidPassingMarks() {

        Course_Subject__c s = createSubject();
        s.Passing_Marks__c = 0;

        Database.SaveResult result = Database.insert(s, false);

        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testPassingMarksGreaterThanMaximum() {

        Course_Subject__c s = createSubject();
        s.Passing_Marks__c = 110;

        Database.SaveResult result = Database.insert(s, false);

        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testInvalidSemester() {

        Course_Subject__c s = createSubject();
        s.Semester_Number__c = 9;

        Database.SaveResult result = Database.insert(s, false);

        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testActiveSubjectWithoutFaculty() {

        Course_Subject__c s = createSubject();
        s.Faculty__c = null;

        Database.SaveResult result = Database.insert(s, false);

        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testUpdateWithoutSubjectCode() {

        Course_Subject__c s = createSubject();
        insert s;

        s.Subject_Code__c = null;

        Database.SaveResult result = Database.update(s, false);

        System.assertEquals(false, result.isSuccess());
    }
}
