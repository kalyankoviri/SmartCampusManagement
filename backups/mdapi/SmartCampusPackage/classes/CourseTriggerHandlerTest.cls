@isTest
private class CourseTriggerHandlerTest {

    @testSetup
    static void setupData() {

        Department__c dept = new Department__c(
            Name = 'Course Test Department'
        );
        insert dept;

        Faculty__c faculty = new Faculty__c(
            Name = 'Test Faculty',
            Department__c = dept.Id,
            Email__c = 'coursetestfaculty@gmail.com',
            Joining_Date__c = Date.today(),
            Experience_Years__c = 5
        );
        insert faculty;
    }

    private static Course__c createCourse() {

        Department__c dept = [
            SELECT Id FROM Department__c LIMIT 1
        ];

        Faculty__c faculty = [
            SELECT Id FROM Faculty__c LIMIT 1
        ];

        return new Course__c(
            Name = 'Test Course',
            Course_Code__c = 'TST101',
            Department__c = dept.Id,
            Course_Coordinator__c = faculty.Id,
            Description__c = 'This is a test course description.',
            Eligibility_Criteria__c = 'Students must have completed the required qualifying education.',
            Course_Duration__c = 3,
            Course_Fee__c = 10000,
            Total_Seats__c = 30,
            Course_Type__c = 'Undergraduate',
            Course_Level__c = '- Undergraduate',
            Status__c = 'Active'
        );
    }

    @isTest
    static void testCourseInsertWithoutCode() {

        Course__c c = createCourse();
        c.Course_Code__c = null;

        Database.SaveResult result = Database.insert(c, false);

        System.assertEquals(false, result.isSuccess());
        System.assert(result.getErrors().size() > 0);
    }

    @isTest
    static void testCourseInsertWithValidData() {

        Course__c c = createCourse();

        Database.SaveResult result = Database.insert(c, false);

        System.assertEquals(
            true,
            result.isSuccess(),
            'Course creation failed: ' +
            (result.getErrors().size() > 0
                ? result.getErrors()[0].getMessage()
                : 'Unknown error')
        );
    }

    @isTest
    static void testNegativeCourseFee() {

        Course__c c = createCourse();
        c.Course_Fee__c = -100;

        Database.SaveResult result = Database.insert(c, false);

        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testInvalidCourseDuration() {

        Course__c c = createCourse();
        c.Course_Duration__c = 0;

        Database.SaveResult result = Database.insert(c, false);

        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testInvalidTotalSeats() {

        Course__c c = createCourse();
        c.Total_Seats__c = -1;

        Database.SaveResult result = Database.insert(c, false);

        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testCourseUpdateWithoutCode() {

        Course__c c = createCourse();
        insert c;

        c.Course_Code__c = null;

        Database.SaveResult result = Database.update(c, false);

        System.assertEquals(false, result.isSuccess());
    }
}