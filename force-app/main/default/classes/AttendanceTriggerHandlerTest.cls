@isTest
private class AttendanceTriggerHandlerTest {

    @testSetup
    static void setupData() {
        Department__c dept = new Department__c(
            Name = 'Attendance Test Department'
        );
        insert dept;

        Faculty__c faculty = new Faculty__c(
            Name = 'Attendance Test Faculty',
            Department__c = dept.Id,
            Email__c = 'attendancetest@gmail.com',
            Joining_Date__c = Date.today(),
            Experience_Years__c = 5
        );
        insert faculty;

        Student__c student = new Student__c(
            Name = 'Attendance Test Student',
            Department__c = dept.Id,
            Email__c = 'attendance.student@gmail.com'
        );
        insert student;

        Course__c course = new Course__c(
            Name = 'Attendance Test Course',
            Course_Code__c = 'ATT101',
            Department__c = dept.Id,
            Course_Coordinator__c = faculty.Id,
            Description__c = 'Attendance test course.',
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
            Name = 'Attendance Subject',
            Subject_Code__c = 'ATT101',
            Subject_Name__c = 'Programming',
            Course__c = course.Id,
            Faculty__c = faculty.Id,
            Subject_Type__c = 'Core',
            Credits__c = 4,
            Maximum_Marks__c = 100,
            Passing_Marks__c = 40,
            Semester_Number__c = 1,
            Description__c = 'Attendance test subject.',
            Status__c = 'Active'
        );
        insert subject;

        Academic_Term__c term = new Academic_Term__c(
            Name = 'Attendance Test Term',
            Academic_Year__c = '2026-2027',
            Semester__c = 'Semester 1',
            Status__c = 'Upcoming',
            Start_Date__c = Date.today().addDays(10),
            End_Date__c = Date.today().addDays(180),
            Registration_Start_Date__c = Date.today().addDays(1),
            Registration_End_Date__c = Date.today().addDays(5),
            Description__c = 'Attendance test term.'
        );
        insert term;

        Class_Schedule__c schedule = new Class_Schedule__c(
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
            Remarks__c = 'Attendance test schedule.'
        );
        insert schedule;
    }

    private static Attendance__c createAttendance() {
        Student__c student = [
            SELECT Id FROM Student__c LIMIT 1
        ];

        Class_Schedule__c schedule = [
            SELECT Id FROM Class_Schedule__c LIMIT 1
        ];

        Faculty__c faculty = [
            SELECT Id FROM Faculty__c LIMIT 1
        ];

        return new Attendance__c(
            Student__c = student.Id,
            Class_Schedule__c = schedule.Id,
            Faculty__c = faculty.Id,
            Attendance_Date__c = Date.today(),
            Attendance_Status__c = 'Present',
            Attendance_Method__c = 'Manual',
            Check_In_Time__c = DateTime.now().addHours(-1)
        );
    }

    @isTest
    static void testValidAttendanceInsert() {
        Attendance__c a = createAttendance();

        Database.SaveResult result = Database.insert(a, false);

        System.assertEquals(
            true,
            result.isSuccess(),
            result.isSuccess()
                ? 'Attendance inserted.'
                : result.getErrors()[0].getMessage()
        );
    }

    @isTest
    static void testDuplicateAttendanceRejected() {
        Attendance__c first = createAttendance();
        insert first;

        Attendance__c second = createAttendance();

        Database.SaveResult result = Database.insert(second, false);

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains('Duplicate attendance')
        );
    }

    @isTest
    static void testDifferentDateAllowed() {
        Attendance__c first = createAttendance();
        insert first;

        Attendance__c second = createAttendance();
        second.Attendance_Date__c = Date.today().addDays(-1);

        Database.SaveResult result = Database.insert(second, false);

        System.assertEquals(
            true,
            result.isSuccess(),
            result.isSuccess()
                ? 'Different date is allowed.'
                : result.getErrors()[0].getMessage()
        );
    }

    @isTest
    static void testUpdateSameAttendanceAllowed() {
        Attendance__c a = createAttendance();
        insert a;

        Attendance__c updateRecord = new Attendance__c(
            Id = a.Id,
            Remarks__c = 'Updated attendance remarks'
        );

        Database.SaveResult result = Database.update(updateRecord, false);

        System.assertEquals(
            true,
            result.isSuccess(),
            result.isSuccess()
                ? 'Existing attendance update is allowed.'
                : result.getErrors()[0].getMessage()
        );
    }

    @isTest
    static void testBulkDuplicateAttendanceRejected() {
        Attendance__c first = createAttendance();
        Attendance__c second = createAttendance();

        List<Attendance__c> records = new List<Attendance__c>{
            first,
            second
        };

        Database.SaveResult[] results = Database.insert(records, false);

        System.assertEquals(true, results[0].isSuccess());
        System.assertEquals(false, results[1].isSuccess());
    }
}
