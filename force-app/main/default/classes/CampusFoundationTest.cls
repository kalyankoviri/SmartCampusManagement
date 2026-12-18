/**
 * @description Comprehensive unit, bulk, and negative tests for Phase 4 Enterprise Apex
 *              Foundation classes: CampusConstants, CampusException, CampusLogger,
 *              CampusSecurityUtil, CampusWrappers, and CampusSelector.
 * @author Smart Campus Engineering
 * @group FoundationTests
 */
@IsTest
private class CampusFoundationTest {

    @TestSetup
    static void setupFoundationData() {
        Department__c dept = new Department__c(
            Name = 'Computer Science',
            Department_Code__c = 'CSE',
            Department_Email__c = 'cse@smartcampus.edu',
            Department_Phone__c = '9876543210',
            Established_Date__c = Date.today().addYears(-10),
            Status__c = CampusConstants.STATUS_ACTIVE
        );
        insert dept;

        Faculty__c fac = new Faculty__c(
            Name = 'Dr. Alan Turing',
            Department__c = dept.Id,
            Designation__c = CampusConstants.DESIGNATION_PROFESSOR,
            Email__c = 'alan.turing@smartcampus.edu',
            Experience_Years__c = 10,
            Faculty_ID__c = 'FAC1001',
            Date_of_Birth__c = Date.today().addYears(-35),
            Joining_Date__c = Date.today().addYears(-3),
            Phone_Number__c = '9876543211',
            Qualification__c = 'PhD Computer Science',
            Specialization__c = 'Algorithms and AI',
            Status__c = CampusConstants.FACULTY_STATUS_ACTIVE
        );
        insert fac;

        Course__c course = new Course__c(
            Name = 'B.Tech Computer Science',
            Course_Code__c = 'CSE101',
            Course_Coordinator__c = fac.Id,
            Department__c = dept.Id,
            Description__c = 'Comprehensive undergraduate computer science program.',
            Course_Duration__c = 4,
            Course_Fee__c = 100000,
            Total_Seats__c = 60,
            Course_Level__c = CampusConstants.COURSE_LEVEL_UG,
            Course_Type__c = CampusConstants.COURSE_LEVEL_UG,
            Eligibility_Criteria__c = '10+2 with Mathematics and Physics',
            Status__c = CampusConstants.STATUS_ACTIVE
        );
        insert course;

        List<Student__c> students = new List<Student__c>();
        for (Integer i = 0; i < 5; i++) {
            students.add(new Student__c(
                Name = 'Test Student ' + i,
                Department__c = dept.Id,
                Student_Id__c = 'STU100' + i,
                Email__c = 'student' + i + '@smartcampus.edu',
                Phone_Number__c = '987654321' + i,
                DOB__c = Date.today().addYears(-20),
                Admission_Date__c = Date.today().addDays(-30),
                Blood_Group__c = 'O+',
                Gender__c = CampusConstants.GENDER_MALE,
                Guardian_Name__c = 'Guardian ' + i,
                Guardian_Email__c = 'guardian' + i + '@smartcampus.edu',
                Guardian_Phone__c = '987654322' + i,
                Status__c = CampusConstants.STUDENT_STATUS_ACTIVE,
                Student_Status__c = CampusConstants.STUDENT_STATUS_ACTIVE
            ));
        }
        insert students;
    }

    @IsTest
    static void testConstantsAndExceptions() {
        System.assertEquals('Active', CampusConstants.STUDENT_STATUS_ACTIVE);
        System.assertEquals(200, CampusConstants.DEFAULT_QUERY_LIMIT);
        System.assertEquals(5, CampusConstants.DEFAULT_TRIGGER_LOOP_LIMIT);

        CampusException baseEx = new CampusException('Base error');
        CampusException.SecurityException secEx = new CampusException.SecurityException('Sec error');
        CampusException.ValidationException valEx = new CampusException.ValidationException('Val error');
        CampusException.IntegrationException intEx = new CampusException.IntegrationException('Int error');

        System.assertEquals('Base error', baseEx.getMessage());
        System.assertEquals('Sec error', secEx.getMessage());
        System.assertEquals('Val error', valEx.getMessage());
        System.assertEquals('Int error', intEx.getMessage());
    }

    @IsTest
    static void testLoggerTelemetryAndNotifications() {
        Student__c stu = [SELECT Id FROM Student__c LIMIT 1];

        Test.startTest();
        CampusLogger.debug('TestClass', 'Debug message');
        CampusLogger.info('TestClass', 'Info message');
        CampusLogger.warn('TestClass', 'Warn message');
        CampusLogger.error('TestClass', 'Error message');
        CampusLogger.log(null, null, null);
        CampusLogger.logException('TestClass', null);
        CampusLogger.logException('TestClass', new CampusException.ValidationException('Sample failure'));

        String telemetry = CampusLogger.getGovernorLimitSummary();
        System.assert(telemetry.contains('SOQL='), 'Telemetry should include SOQL count.');

        // Skip gracefully when no recipient
        CampusLogger.logToNotification(null, null, 'Short', 'Msg', null);

        // Single notification insert
        CampusLogger.logToNotification(
            stu.Id,
            null,
            'System Health Check',
            'Foundation logger verification completed successfully.',
            CampusConstants.NOTIFICATION_PRIORITY_NORMAL
        );

        // Bulk buffered notifications
        CampusLogger.addPendingNotification(
            stu.Id,
            null,
            'Hi',
            'Short',
            null
        );
        CampusLogger.flushNotifications();
        CampusLogger.flushNotifications(); // empty buffer no-op
        CampusLogger.logToNotifications(null);
        // Trigger safe partial-DML error handling path without throwing
        CampusLogger.logToNotifications(new List<Notification__c>{
            new Notification__c(Name = 'Invalid Notification')
        });
        Test.stopTest();

        List<Notification__c> logs = [
            SELECT Id, Notification_Title__c, Status__c
            FROM Notification__c
            WHERE Student__c = :stu.Id
              AND Notification_Type__c = :CampusConstants.NOTIFICATION_TYPE_SYSTEM
        ];
        System.assertEquals(2, logs.size(), 'Both valid Notification__c log records should be inserted.');
    }

    @IsTest
    static void testSecurityUtilPositiveAndNegative() {
        List<Student__c> students = [SELECT Id, Name, Email__c FROM Student__c];

        Test.startTest();
        CampusSecurityUtil.enforceReadable(Student__c.SObjectType);
        CampusSecurityUtil.enforceCreatable(Student__c.SObjectType);
        CampusSecurityUtil.enforceUpdatable(Student__c.SObjectType);
        CampusSecurityUtil.enforceDeletable(Student__c.SObjectType);

        List<SObject> readable = CampusSecurityUtil.enforceReadable(students);
        List<SObject> creatable = CampusSecurityUtil.enforceCreatable(students);
        List<SObject> updatable = CampusSecurityUtil.enforceUpdatable(students);
        System.assertEquals(students.size(), readable.size());
        System.assertEquals(students.size(), creatable.size());
        System.assertEquals(students.size(), updatable.size());

        System.assertEquals(0, CampusSecurityUtil.stripInaccessibleRecords(System.AccessType.READABLE, null).size());
        System.assertEquals(0, CampusSecurityUtil.enforceReadable((List<SObject>) null).size());
        System.assertEquals(0, CampusSecurityUtil.enforceCreatable(new List<SObject>()).size());
        System.assertEquals(0, CampusSecurityUtil.enforceUpdatable(new List<SObject>()).size());

        Boolean threwNullCheck = false;
        try {
            CampusSecurityUtil.checkObjectAccess(null, CampusSecurityUtil.AccessType.READABLE);
        } catch (CampusException.SecurityException ex) {
            threwNullCheck = true;
        }
        System.assertEquals(true, threwNullCheck, 'Null SObjectType should throw SecurityException.');

        Boolean threwNullStrip = false;
        try {
            CampusSecurityUtil.stripInaccessibleRecords(null, students);
        } catch (CampusException.SecurityException ex) {
            threwNullStrip = true;
        }
        System.assertEquals(true, threwNullStrip, 'Null System.AccessType should throw SecurityException.');
        Test.stopTest();
    }

    @IsTest
    static void testWrappersConstruction() {
        Student__c stu = [
            SELECT Id, Name, Student_Id__c, Email__c, Phone_Number__c,
                   Department__c, Department__r.Name, Status__c, Student_Status__c,
                   Gender__c, Admission_Date__c, Age__c
            FROM Student__c
            LIMIT 1
        ];
        Faculty__c fac = [
            SELECT Id, Name, Faculty_ID__c, Email__c, Phone_Number__c,
                   Department__c, Department__r.Name, Designation__c,
                   Qualification__c, Specialization__c, Experience_Years__c,
                   Status__c, Joining_Date__c
            FROM Faculty__c
            LIMIT 1
        ];

        Test.startTest();
        CampusWrappers.StudentWrapper sw = new CampusWrappers.StudentWrapper(stu);
        CampusWrappers.StudentWrapper swEmpty = new CampusWrappers.StudentWrapper();
        CampusWrappers.StudentWrapper swNull = new CampusWrappers.StudentWrapper(null);

        CampusWrappers.FacultyWrapper fw = new CampusWrappers.FacultyWrapper(fac);
        CampusWrappers.FacultyWrapper fwEmpty = new CampusWrappers.FacultyWrapper();
        CampusWrappers.FacultyWrapper fwNull = new CampusWrappers.FacultyWrapper(null);

        CampusWrappers.AttendanceWrapper aw = new CampusWrappers.AttendanceWrapper(
            new Attendance__c(Attendance_Status__c = CampusConstants.ATTENDANCE_PRESENT)
        );
        CampusWrappers.AttendanceWrapper awNull = new CampusWrappers.AttendanceWrapper(null);

        CampusWrappers.ExamResultWrapper erw = new CampusWrappers.ExamResultWrapper(
            new Exam_Result__c(Marks_Obtained__c = 88, Maximum_Marks__c = 100, Published__c = true)
        );
        CampusWrappers.ExamResultWrapper erwNull = new CampusWrappers.ExamResultWrapper(null);

        CampusWrappers.StudentFeeWrapper sfw = new CampusWrappers.StudentFeeWrapper(
            new Student_Fee__c(Total_Fee__c = 5000, Amount_Paid__c = 2500, Payment_Status__c = CampusConstants.FEE_STATUS_PARTIALLY_PAID)
        );
        CampusWrappers.StudentFeeWrapper sfwNull = new CampusWrappers.StudentFeeWrapper(null);

        CampusWrappers.PlacementWrapper pwApp = new CampusWrappers.PlacementWrapper(
            new Job_Application__c(Application_Status__c = CampusConstants.APP_STATUS_APPLIED)
        );
        CampusWrappers.PlacementWrapper pwJob = new CampusWrappers.PlacementWrapper(
            new Job_Posting__c(Job_Status__c = CampusConstants.JOB_STATUS_OPEN, Vacancies__c = 5)
        );
        CampusWrappers.PlacementWrapper pwNullApp = new CampusWrappers.PlacementWrapper((Job_Application__c) null);
        CampusWrappers.PlacementWrapper pwNullJob = new CampusWrappers.PlacementWrapper((Job_Posting__c) null);

        CampusWrappers.DashboardKPIs kpis = new CampusWrappers.DashboardKPIs();
        Test.stopTest();

        System.assertEquals(stu.Id, sw.id);
        System.assertEquals('Computer Science', sw.departmentName);
        System.assertEquals(null, swEmpty.id);
        System.assertEquals(null, swNull.id);
        System.assertEquals(fac.Id, fw.id);
        System.assertEquals(null, fwEmpty.id);
        System.assertEquals(null, fwNull.id);
        System.assertEquals(CampusConstants.ATTENDANCE_PRESENT, aw.attendanceStatus);
        System.assertEquals(null, awNull.id);
        System.assertEquals(88, erw.marksObtained);
        System.assertEquals(null, erwNull.id);
        System.assertEquals(5000, sfw.totalFee);
        System.assertEquals(null, sfwNull.id);
        System.assertEquals(CampusConstants.APP_STATUS_APPLIED, pwApp.applicationStatus);
        System.assertEquals(CampusConstants.JOB_STATUS_OPEN, pwJob.jobStatus);
        System.assertEquals(null, pwNullApp.id);
        System.assertEquals(null, pwNullJob.id);
        System.assertEquals(0, kpis.totalStudents);
    }

    @IsTest
    static void testSelectorBulkAndEdgeCases() {
        Department__c dept = [SELECT Id FROM Department__c LIMIT 1];
        List<Student__c> students = [SELECT Id FROM Student__c];
        Set<Id> studentIds = new Map<Id, Student__c>(students).keySet();
        Faculty__c fac = [SELECT Id FROM Faculty__c LIMIT 1];

        Test.setFixedSearchResults(new List<Id>{ students[0].Id, fac.Id });

        Test.startTest();
        System.assertEquals(5, CampusSelector.getStudentsByIds(studentIds).size());
        System.assertEquals(0, CampusSelector.getStudentsByIds(null).size());
        System.assertEquals(5, CampusSelector.getStudentsByDepartment(dept.Id, 10).size());
        System.assertEquals(0, CampusSelector.getStudentsByDepartment(null, 10).size());

        System.assertEquals(1, CampusSelector.getFacultyByIds(new Set<Id>{ fac.Id }).size());
        System.assertEquals(0, CampusSelector.getFacultyByIds(new Set<Id>()).size());
        System.assertEquals(1, CampusSelector.getFacultyByDepartment(dept.Id, null).size());
        System.assertEquals(0, CampusSelector.getFacultyByDepartment(null, 10).size());

        System.assertEquals(0, CampusSelector.getAttendanceByStudentIds(studentIds, null, null).size());
        System.assertEquals(0, CampusSelector.getAttendanceByStudentIds(studentIds, Date.today().addDays(-7), Date.today()).size());
        System.assertEquals(0, CampusSelector.getAttendanceByStudentIds(null, null, null).size());

        System.assertEquals(0, CampusSelector.getExamResultsByStudentIds(studentIds, false).size());
        System.assertEquals(0, CampusSelector.getExamResultsByStudentIds(studentIds, true).size());
        System.assertEquals(0, CampusSelector.getExamResultsByStudentIds(null, true).size());

        System.assertEquals(0, CampusSelector.getStudentFeesByStudentIds(studentIds, null).size());
        System.assertEquals(0, CampusSelector.getStudentFeesByStudentIds(studentIds, new Set<String>{ CampusConstants.FEE_STATUS_PENDING }).size());
        System.assertEquals(0, CampusSelector.getStudentFeesByStudentIds(null, null).size());

        System.assertEquals(0, CampusSelector.getJobApplicationsByStudentIds(studentIds).size());
        System.assertEquals(0, CampusSelector.getJobApplicationsByStudentIds(null).size());

        System.assertEquals(0, CampusSelector.getOpenJobPostings(10).size());
        System.assertEquals(1, CampusSelector.getActiveDepartments().size());
        System.assertEquals(1, CampusSelector.getCoursesByDepartment(dept.Id).size());
        System.assertEquals(0, CampusSelector.getCoursesByDepartment(null).size());
        System.assertEquals(0, CampusSelector.getPublishedAnnouncements(5).size());

        List<List<SObject>> searchResults = CampusSelector.globalSearch('Test', 50);
        System.assertEquals(5, searchResults.size(), 'SOSL should return 5 SObject result lists.');
        System.assertEquals(0, CampusSelector.globalSearch('a', 10).size(), 'Short search term should return empty list.');
        System.assertEquals(0, CampusSelector.globalSearch(null, 10).size(), 'Null search term should return empty list.');
        Test.stopTest();
    }
}
