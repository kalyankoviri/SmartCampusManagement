@isTest
private class ClassScheduleTriggerHandlerTest {

    @testSetup
    static void setupData() {

        Department__c dept = new Department__c(
            Name = 'Schedule Test Department'
        );
        insert dept;

        Faculty__c faculty = new Faculty__c(
            Name = 'Schedule Test Faculty',
            Department__c = dept.Id,
            Email__c = 'scheduletest@gmail.com',
            Joining_Date__c = Date.today(),
            Experience_Years__c = 5
        );
        insert faculty;

        Course__c course = new Course__c(
            Name = 'Schedule Test Course',
            Course_Code__c = 'SCH101',
            Department__c = dept.Id,
            Course_Coordinator__c = faculty.Id,
            Description__c = 'Test course description.',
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
            Name = 'Schedule Test Subject',
            Subject_Code__c = 'SCH101',
            Subject_Name__c = 'Programming',
            Course__c = course.Id,
            Faculty__c = faculty.Id,
            Subject_Type__c = 'Core',
            Credits__c = 4,
            Maximum_Marks__c = 100,
            Passing_Marks__c = 40,
            Semester_Number__c = 1,
            Description__c = 'Test subject.',
            Status__c = 'Active'
        );
        insert subject;

        Academic_Term__c term = new Academic_Term__c(
            Name = 'Schedule Test Term',
            Academic_Year__c = '2026-2027',
            Semester__c = 'Semester 1',
            Status__c = 'Upcoming',
            Start_Date__c = Date.today().addDays(10),
            End_Date__c = Date.today().addDays(180),
            Registration_Start_Date__c = Date.today().addDays(1),
            Registration_End_Date__c = Date.today().addDays(5),
            Description__c = 'Schedule test academic term.'
        );
        insert term;
    }

    private static Class_Schedule__c createSchedule() {

        Course_Subject__c subject = [
            SELECT Id FROM Course_Subject__c LIMIT 1
        ];

        Faculty__c faculty = [
            SELECT Id FROM Faculty__c LIMIT 1
        ];

        Academic_Term__c term = [
            SELECT Id FROM Academic_Term__c LIMIT 1
        ];

        return new Class_Schedule__c(
            Course_Subject__c = subject.Id,
            Faculty__c = faculty.Id,
            Academic_Term__c = term.Id,
            Class_Date__c = Date.today().addDays(1),
            Day_of_Week__c = 'Monday',
            Start_Time__c = Time.newInstance(9, 0, 0, 0),
            End_Time__c = Time.newInstance(10, 0, 0, 0),
            Classroom__c = 'Room 101',
            Building__c = 'Main Block',
            Schedule_Status__c = 'Scheduled',
            Remarks__c = 'Test schedule'
        );
    }

    @isTest
    static void testValidScheduleInsert() {

        Class_Schedule__c s = createSchedule();
        Database.SaveResult result = Database.insert(s, false);

        System.assertEquals(
            true,
            result.isSuccess(),
            'Schedule insert failed: ' +
            (result.getErrors().size() > 0
                ? result.getErrors()[0].getMessage()
                : 'Unknown error')
        );
    }

    @isTest
    static void testMissingClassDate() {
        Class_Schedule__c s = createSchedule();
        s.Class_Date__c = null;
        Database.SaveResult result = Database.insert(s, false);
        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testMissingDayOfWeek() {
        Class_Schedule__c s = createSchedule();
        s.Day_of_Week__c = null;
        Database.SaveResult result = Database.insert(s, false);
        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testMissingStartTime() {
        Class_Schedule__c s = createSchedule();
        s.Start_Time__c = null;
        Database.SaveResult result = Database.insert(s, false);
        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testMissingEndTime() {
        Class_Schedule__c s = createSchedule();
        s.End_Time__c = null;
        Database.SaveResult result = Database.insert(s, false);
        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testEndTimeBeforeStartTime() {
        Class_Schedule__c s = createSchedule();
        s.End_Time__c = Time.newInstance(8, 0, 0, 0);
        Database.SaveResult result = Database.insert(s, false);
        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testScheduledWithoutFaculty() {
        Class_Schedule__c s = createSchedule();
        s.Faculty__c = null;
        Database.SaveResult result = Database.insert(s, false);
        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testScheduledWithoutClassroom() {
        Class_Schedule__c s = createSchedule();
        s.Classroom__c = null;
        Database.SaveResult result = Database.insert(s, false);
        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testCancelledScheduleWithoutFacultyAndClassroom() {
        Class_Schedule__c s = createSchedule();
        s.Schedule_Status__c = 'Cancelled';
        s.Academic_Term__c = null;
        s.Faculty__c = null;
        s.Classroom__c = null;
        s.Building__c = null;

        Database.SaveResult result = Database.insert(s, false);

        System.assert(
            result.isSuccess(),
            result.isSuccess()
                ? 'Cancelled schedule inserted successfully.'
                : 'Cancelled schedule failed: ' +
                  result.getErrors()[0].getMessage()
        );
    }

    @isTest
    static void testUpdateWithInvalidTime() {
        Class_Schedule__c s = createSchedule();
        insert s;

        s.End_Time__c = Time.newInstance(8, 0, 0, 0);
        Database.SaveResult result = Database.update(s, false);

        System.assertEquals(false, result.isSuccess());
    }

    @isTest
    static void testValidScheduleUpdateAndBulk200() {
        Class_Schedule__c s = createSchedule();
        insert s;

        Database.SaveResult updRes = Database.update(
            new Class_Schedule__c(Id = s.Id, Name = 'Updated Schedule'),
            false
        );
        System.assertEquals(
            true,
            updRes.isSuccess(),
            'Valid schedule update should succeed: ' + (updRes.isSuccess() ? '' : updRes.getErrors()[0].getMessage())
        );

        Course_Subject__c subject = [SELECT Id FROM Course_Subject__c LIMIT 1];
        Faculty__c faculty = [SELECT Id FROM Faculty__c LIMIT 1];
        Academic_Term__c term = [SELECT Id FROM Academic_Term__c LIMIT 1];

        List<Class_Schedule__c> bulkList = new List<Class_Schedule__c>();
        for (Integer i = 0; i < 200; i++) {
            bulkList.add(new Class_Schedule__c(
                Name = 'Bulk Schedule ' + i,
                Course_Subject__c = subject.Id,
                Faculty__c = faculty.Id,
                Academic_Term__c = term.Id,
                Class_Date__c = Date.today().addDays(5 + i),
                Day_of_Week__c = 'Monday',
                Start_Time__c = Time.newInstance(9, 0, 0, 0),
                End_Time__c = Time.newInstance(10, 0, 0, 0),
                Classroom__c = 'Room ' + (100 + i),
                Building__c = 'Academic Block A',
                Schedule_Status__c = 'Scheduled'
            ));
        }

        Test.startTest();
        Database.SaveResult[] results = Database.insert(bulkList, false);
        Integer soqlUsed = Limits.getQueries();
        Test.stopTest();

        Integer successCount = 0;
        for (Database.SaveResult sr : results) {
            if (sr.isSuccess()) {
                successCount++;
            }
        }
        System.assertEquals(200, successCount, 'All 200 bulk schedules should insert cleanly.');
        System.assert(soqlUsed < Limits.getLimitQueries(), 'SOQL usage should remain well below governor limit.');
    }
}