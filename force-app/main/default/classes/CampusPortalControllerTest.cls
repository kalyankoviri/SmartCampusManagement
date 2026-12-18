/**
 * @description Comprehensive unit tests for CampusPortalController covering dashboard KPIs,
 *              SOSL global search, student/faculty portals, bulk attendance, fee payments,
 *              placement eligibility/applications, and negative validation paths.
 * @author Smart Campus Engineering
 * @group ControllerTests
 */
@IsTest
private class CampusPortalControllerTest {

    @TestSetup
    static void setupTestData() {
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
            Name = 'Dr. Grace Hopper',
            Department__c = dept.Id,
            Designation__c = CampusConstants.DESIGNATION_PROFESSOR,
            Email__c = 'grace.hopper@smartcampus.edu',
            Experience_Years__c = 12,
            Faculty_ID__c = 'FAC9001',
            Date_of_Birth__c = Date.today().addYears(-38),
            Joining_Date__c = Date.today().addYears(-4),
            Phone_Number__c = '9876543211',
            Qualification__c = 'PhD Computer Science',
            Specialization__c = 'Compilers',
            Status__c = CampusConstants.FACULTY_STATUS_ACTIVE
        );
        insert fac;

        Course__c course = new Course__c(
            Name = 'B.Tech Computer Science',
            Course_Code__c = 'CSE101',
            Course_Coordinator__c = fac.Id,
            Department__c = dept.Id,
            Description__c = 'Undergraduate computer science degree program.',
            Course_Duration__c = 4,
            Course_Fee__c = 50000,
            Total_Seats__c = 250,
            Course_Level__c = CampusConstants.COURSE_LEVEL_UG,
            Course_Type__c = CampusConstants.COURSE_LEVEL_UG,
            Eligibility_Criteria__c = '10+2 with Mathematics and Physics',
            Status__c = CampusConstants.STATUS_ACTIVE
        );
        insert course;

        Academic_Term__c term = new Academic_Term__c(
            Name = 'Fall 2026',
            Academic_Year__c = '2026-2027',
            Semester__c = 'Semester 1',
            Status__c = CampusConstants.TERM_STATUS_UPCOMING,
            Start_Date__c = Date.today().addDays(10),
            End_Date__c = Date.today().addDays(180),
            Registration_Start_Date__c = Date.today(),
            Registration_End_Date__c = Date.today().addDays(5),
            Description__c = 'Fall 2026 academic term.'
        );
        insert term;

        Course_Subject__c subject = new Course_Subject__c(
            Name = 'Data Structures',
            Course__c = course.Id,
            Faculty__c = fac.Id,
            Subject_Name__c = 'Data Structures',
            Subject_Code__c = 'CS201',
            Subject_Type__c = 'Core',
            Credits__c = 4,
            Semester_Number__c = 1,
            Maximum_Marks__c = 100,
            Passing_Marks__c = 40,
            Description__c = 'Core data structures and algorithms course.',
            Status__c = CampusConstants.STATUS_ACTIVE
        );
        insert subject;

        Student__c student = new Student__c(
            Name = 'Ada Lovelace',
            Student_Id__c = 'STU9001',
            Email__c = 'ada.lovelace@smartcampus.edu',
            Phone_Number__c = '9876543222',
            Department__c = dept.Id,
            Status__c = CampusConstants.STUDENT_STATUS_ACTIVE,
            Student_Status__c = CampusConstants.STUDENT_STATUS_ACTIVE,
            Gender__c = CampusConstants.GENDER_FEMALE,
            Blood_Group__c = 'O+',
            Guardian_Name__c = 'Byron Lovelace',
            Guardian_Email__c = 'byron.lovelace@smartcampus.edu',
            Guardian_Phone__c = '9876543223',
            Admission_Date__c = Date.today().addMonths(-6),
            DOB__c = Date.today().addYears(-20)
        );
        insert student;

        Student_Enrollment__c enrollment = new Student_Enrollment__c(
            Student__c = student.Id,
            Course__c = course.Id,
            Academic_Term__c = term.Id,
            Enrollment_Date__c = Date.today().addDays(10),
            Registration_Number__c = 'REG20269001',
            Enrollment_Status__c = CampusConstants.ENROLLMENT_STATUS_CONFIRMED,
            Enrollment_Type__c = CampusConstants.ENROLLMENT_TYPE_REGULAR,
            Total_Fee__c = 50000
        );
        insert enrollment;

        Class_Schedule__c schedule = new Class_Schedule__c(
            Name = 'CS201-MON',
            Course_Subject__c = subject.Id,
            Academic_Term__c = term.Id,
            Faculty__c = fac.Id,
            Day_of_Week__c = 'Monday',
            Class_Date__c = Date.today(),
            Start_Time__c = Time.newInstance(9, 0, 0, 0),
            End_Time__c = Time.newInstance(10, 0, 0, 0),
            Classroom__c = 'Room 101',
            Building__c = 'Engineering Block',
            Schedule_Status__c = CampusConstants.SCHEDULE_STATUS_SCHEDULED
        );
        insert schedule;

        Fee_Structure__c feeStruct = new Fee_Structure__c(
            Name = 'Tuition Fee',
            Course__c = course.Id,
            Academic_Term__c = term.Id,
            Fee_Category__c = 'Tuition Fee',
            Fee_Amount__c = 50000,
            Late_Fee__c = 0,
            Due_Date__c = Date.today().addDays(30),
            Mandatory__c = true,
            Status__c = CampusConstants.STATUS_ACTIVE
        );
        insert feeStruct;

        Student_Fee__c stuFee = new Student_Fee__c(
            Name = 'Fall 2026 Tuition',
            Student__c = student.Id,
            Academic_Term__c = term.Id,
            Fee_Structure__c = feeStruct.Id,
            Total_Fee__c = 50000,
            Amount_Paid__c = 0,
            Discount__c = 0,
            Late_Fee__c = 0,
            Due_Date__c = Date.today().addDays(-5),
            Payment_Status__c = CampusConstants.FEE_STATUS_OVERDUE
        );
        insert stuFee;

        Notification__c notif = new Notification__c(
            Name = 'Welcome Notice',
            Student__c = student.Id,
            Notification_Title__c = 'Welcome to Smart Campus',
            Message__c = 'Semester registration is open.',
            Channel__c = CampusConstants.NOTIFICATION_CHANNEL_IN_APP,
            Notification_Type__c = CampusConstants.NOTIFICATION_TYPE_GENERAL,
            Priority__c = CampusConstants.NOTIFICATION_PRIORITY_NORMAL,
            Status__c = CampusConstants.NOTIFICATION_STATUS_SENT,
            Sent_Date__c = Datetime.now().addMinutes(-5)
        );
        insert notif;

        Campus_Announcement__c ann = new Campus_Announcement__c(
            Name = 'Orientation Week',
            Announcement_Type__c = 'Academic',
            Priority__c = 'High',
            Status__c = 'Published',
            Target_Audience__c = 'All',
            Publish_Date__c = Date.today(),
            Expiry_Date__c = Date.today().addDays(30),
            Featured_Announcement__c = true,
            Description__c = 'Welcome to the new semester.'
        );
        insert ann;

        Company__c comp = new Company__c(
            Name = 'TechNova Corp',
            Company_Code__c = 'TN01',
            Email__c = 'hr@technova.example.com',
            Phone_Number__c = '9876543210',
            Website__c = 'https://technova.example.com',
            Industry__c = 'Information Technology',
            Company_Size__c = 'Medium',
            Partnership_Status__c = CampusConstants.PARTNERSHIP_ACTIVE,
            HR_Contact_Name__c = 'HR Lead',
            HR_Contact_Email__c = 'lead@technova.example.com',
            HR_Contact_Phone__c = '9876543211'
        );
        insert comp;

        Job_Posting__c job = new Job_Posting__c(
            Name = 'Software Engineer',
            Company__c = comp.Id,
            Job_Status__c = CampusConstants.JOB_STATUS_OPEN,
            Job_Type__c = 'Full-Time',
            Employment_Type__c = 'On-Campus',
            Job_Description__c = 'Software engineer campus placement role.',
            Location__c = 'Bengaluru',
            Minimum_Salary__c = 800000,
            Maximum_Salary__c = 1200000,
            Minimum_CGPA__c = 7.5,
            Passing_Year__c = 2026,
            Vacancies__c = 5,
            Application_Deadline__c = Date.today().addDays(20)
        );
        insert job;
    }

    @IsTest
    static void testDashboardAndSearch() {
        Student__c stu = [SELECT Id FROM Student__c LIMIT 1];
        Test.setFixedSearchResults(new List<Id>{ stu.Id });

        Test.startTest();
        CampusWrappers.DashboardKPIs kpis = CampusPortalController.getDashboardKPIs();
        List<CampusPortalController.DepartmentStatWrapper> stats = CampusPortalController.getDepartmentStats();
        List<Campus_Announcement__c> announcements = CampusPortalController.getPublishedAnnouncements(10);
        List<CampusPortalController.SearchResultWrapper> searchHits = CampusPortalController.globalSearch('Ada');
        List<CampusPortalController.SearchResultWrapper> emptyHits = CampusPortalController.globalSearch('A');
        Test.stopTest();

        System.assertEquals(1, kpis.totalStudents, 'Expected 1 student in KPIs');
        System.assertEquals(1, kpis.activeStudents, 'Expected 1 active student');
        System.assertEquals(1, kpis.openJobPostings, 'Expected 1 open job posting');
        System.assertEquals(1, kpis.overdueFeeCount, 'Expected 1 overdue fee');
        System.assertEquals(1, stats.size(), 'Expected 1 active department stat');
        System.assertEquals(1, announcements.size(), 'Expected 1 published announcement');
        System.assertEquals(1, searchHits.size(), 'Expected 1 SOSL hit');
        System.assertEquals('Student__c', searchHits[0].objectApiName, 'Expected Student__c result');
        System.assertEquals(0, emptyHits.size(), 'Short search term should return empty');
    }

    @IsTest
    static void testStudentPortalAndNotifications() {
        Department__c dept = [SELECT Id FROM Department__c LIMIT 1];
        Student__c stu = [SELECT Id FROM Student__c LIMIT 1];
        Notification__c notif = [SELECT Id FROM Notification__c LIMIT 1];

        Test.startTest();
        List<CampusWrappers.StudentWrapper> deptStudents = CampusPortalController.getStudents(dept.Id, 50);
        List<CampusWrappers.StudentWrapper> allStudents = CampusPortalController.getStudents(null, 50);
        CampusPortalController.StudentPortalData portalData = CampusPortalController.getStudentPortalData(stu.Id);
        CampusPortalController.markNotificationRead(notif.Id);
        Test.stopTest();

        System.assertEquals(1, deptStudents.size(), 'Expected 1 student in department');
        System.assertEquals(1, allStudents.size(), 'Expected 1 student overall');
        System.assertEquals(stu.Id, portalData.student.id, 'Expected matching student wrapper');
        System.assertEquals(1, portalData.enrollments.size(), 'Expected 1 enrollment');
        System.assertEquals(1, portalData.fees.size(), 'Expected 1 fee record');
        System.assert(portalData.notifications.size() >= 1, 'Expected at least 1 notification');

        Notification__c updatedNotif = [SELECT Status__c, Read_Date__c FROM Notification__c WHERE Id = :notif.Id];
        System.assertEquals(CampusConstants.NOTIFICATION_STATUS_READ, updatedNotif.Status__c, 'Notification should be Read');
        System.assertNotEquals(null, updatedNotif.Read_Date__c, 'Read date should be populated');
    }

    @IsTest
    static void testFacultyPortalAndAttendance() {
        Faculty__c fac = [SELECT Id FROM Faculty__c LIMIT 1];
        Class_Schedule__c sched = [SELECT Id FROM Class_Schedule__c LIMIT 1];
        Student__c stu = [SELECT Id FROM Student__c LIMIT 1];

        CampusPortalController.AttendanceInput entry = new CampusPortalController.AttendanceInput();
        entry.studentId = stu.Id;
        entry.status = CampusConstants.ATTENDANCE_PRESENT;
        entry.remarks = 'On time';

        Test.startTest();
        List<CampusWrappers.FacultyWrapper> facultyList = CampusPortalController.getFacultyList();
        CampusPortalController.FacultyPortalData facData = CampusPortalController.getFacultyPortalData(fac.Id);
        List<CampusPortalController.ScheduleWrapper> schedules = CampusPortalController.getClassSchedules();
        List<CampusWrappers.StudentWrapper> schedStudents = CampusPortalController.getStudentsForSchedule(sched.Id);
        Integer created = CampusPortalController.recordBulkAttendance(
            new List<CampusPortalController.AttendanceInput>{ entry },
            sched.Id,
            Date.today(),
            CampusConstants.ATTENDANCE_METHOD_MANUAL
        );
        CampusWrappers.DashboardKPIs kpisAfter = CampusPortalController.getDashboardKPIs();
        Test.stopTest();

        System.assertEquals(1, facultyList.size(), 'Expected 1 faculty');
        System.assertEquals(1, facData.subjects.size(), 'Expected 1 subject for faculty');
        System.assertEquals(1, facData.schedules.size(), 'Expected 1 schedule for faculty');
        System.assertEquals(1, schedules.size(), 'Expected 1 active class schedule');
        System.assertEquals(1, schedStudents.size(), 'Expected 1 enrolled student for schedule');
        System.assertEquals(1, created, 'Expected 1 attendance record created');
        System.assertEquals(100.0, kpisAfter.averageAttendanceRate, 'Expected 100% attendance rate');
    }

    @IsTest
    static void testFinancePortalAndPayments() {
        Student__c stu = [SELECT Id FROM Student__c LIMIT 1];
        Student_Fee__c fee = [SELECT Id FROM Student_Fee__c LIMIT 1];

        Test.startTest();
        List<CampusWrappers.StudentFeeWrapper> overdueFees = CampusPortalController.getAllStudentFees(
            CampusConstants.FEE_STATUS_OVERDUE
        );
        List<CampusWrappers.StudentFeeWrapper> allFees = CampusPortalController.getAllStudentFees('All');
        CampusWrappers.StudentFeeWrapper updatedFee = CampusPortalController.recordFeePayment(
            fee.Id,
            stu.Id,
            25000,
            CampusConstants.PAYMENT_METHOD_UPI,
            'UPI-REF-123'
        );
        Test.stopTest();

        System.assertEquals(1, overdueFees.size(), 'Expected 1 overdue fee');
        System.assertEquals(1, allFees.size(), 'Expected 1 fee overall');
        System.assertEquals(25000, updatedFee.amountPaid, 'Expected amountPaid updated to 25000');
        System.assertEquals(CampusConstants.FEE_STATUS_PARTIALLY_PAID, updatedFee.paymentStatus, 'Status should be Partially Paid');
    }

    @IsTest
    static void testPlacementPortalEligibilityAndApply() {
        Student__c stu = [SELECT Id FROM Student__c LIMIT 1];
        Job_Posting__c job = [SELECT Id FROM Job_Posting__c LIMIT 1];

        Test.startTest();
        Boolean eligible = CampusPortalController.checkJobEligibility(job.Id, 8.5, 2026);
        Boolean notEligible = CampusPortalController.checkJobEligibility(job.Id, 6.0, 2026);
        Id appId = CampusPortalController.submitJobApplication(
            stu.Id,
            job.Id,
            8.5,
            2026,
            'https://example.com/ada-resume.pdf'
        );
        CampusPortalController.PlacementPortalData allData = CampusPortalController.getPlacementPortalData(null);
        CampusPortalController.PlacementPortalData stuData = CampusPortalController.getPlacementPortalData(stu.Id);
        Test.stopTest();

        System.assertEquals(true, eligible, 'Student with 8.5 CGPA and 2026 grad year should be eligible');
        System.assertEquals(false, notEligible, 'Student with 6.0 CGPA should not be eligible');
        System.assertNotEquals(null, appId, 'Application Id should be returned');
        System.assertEquals(1, allData.openJobs.size(), 'Expected 1 open job');
        System.assertEquals(1, allData.applications.size(), 'Expected 1 application');
        System.assertEquals(1, stuData.applications.size(), 'Expected 1 student application');
    }

    @IsTest
    static void testNegativeValidationPaths() {
        Test.startTest();
        Boolean threwStudentErr = false;
        try {
            CampusPortalController.getStudentPortalData(null);
        } catch (AuraHandledException e) {
            threwStudentErr = true;
        }
        System.assertEquals(true, threwStudentErr, 'Expected AuraHandledException for null studentId');

        Boolean threwNotifErr = false;
        try {
            CampusPortalController.markNotificationRead(null);
        } catch (AuraHandledException e) {
            threwNotifErr = true;
        }
        System.assertEquals(true, threwNotifErr, 'Expected AuraHandledException for null notificationId');

        Boolean threwFacultyErr = false;
        try {
            CampusPortalController.getFacultyPortalData(null);
        } catch (AuraHandledException e) {
            threwFacultyErr = true;
        }
        System.assertEquals(true, threwFacultyErr, 'Expected AuraHandledException for null facultyId');

        Boolean threwAttendanceErr = false;
        try {
            CampusPortalController.recordBulkAttendance(null, null, Date.today(), 'Manual');
        } catch (AuraHandledException e) {
            threwAttendanceErr = true;
        }
        System.assertEquals(true, threwAttendanceErr, 'Expected AuraHandledException for empty attendance');

        Boolean threwPaymentErr = false;
        try {
            CampusPortalController.recordFeePayment(null, null, 100, 'UPI', null);
        } catch (AuraHandledException e) {
            threwPaymentErr = true;
        }
        System.assertEquals(true, threwPaymentErr, 'Expected AuraHandledException for null fee/student');

        Boolean threwEligibilityErr = false;
        try {
            CampusPortalController.checkJobEligibility(null, 8.0, 2026);
        } catch (AuraHandledException e) {
            threwEligibilityErr = true;
        }
        System.assertEquals(true, threwEligibilityErr, 'Expected AuraHandledException for null jobPostingId');

        Boolean threwApplyErr = false;
        try {
            CampusPortalController.submitJobApplication(null, null, 8.0, 2026, null);
        } catch (AuraHandledException e) {
            threwApplyErr = true;
        }
        System.assertEquals(true, threwApplyErr, 'Expected AuraHandledException for null student/job');
        Test.stopTest();
    }

    @IsTest
    static void testGlobalSearchAllObjectTypesAndInterviews() {
        Student__c stu = [SELECT Id FROM Student__c LIMIT 1];
        Faculty__c fac = [SELECT Id FROM Faculty__c LIMIT 1];
        Course__c crs = [SELECT Id FROM Course__c LIMIT 1];
        Company__c comp = [SELECT Id FROM Company__c LIMIT 1];
        Job_Posting__c job = [SELECT Id FROM Job_Posting__c LIMIT 1];
        Department__c dept = [SELECT Id FROM Department__c LIMIT 1];
        Academic_Term__c term = [SELECT Id FROM Academic_Term__c LIMIT 1];

        Job_Application__c app = CampusTestDataFactory.createJobApplication(stu.Id, job.Id, 8.5, true);
        CampusTestDataFactory.createInterview(app.Id, true);

        Course_Subject__c extraSubj = CampusTestDataFactory.createCourseSubject(crs.Id, fac.Id, true);
        Class_Schedule__c unEnrolledSched = CampusTestDataFactory.createClassSchedule(
            extraSubj.Id,
            fac.Id,
            term.Id,
            true
        );

        Test.setFixedSearchResults(new List<Id>{ stu.Id, fac.Id, crs.Id, comp.Id, job.Id });

        Test.startTest();
        List<CampusPortalController.SearchResultWrapper> searchHits = CampusPortalController.globalSearch('Tech');
        CampusPortalController.PlacementPortalData allPlacement = CampusPortalController.getPlacementPortalData(null);
        CampusPortalController.PlacementPortalData stuPlacement = CampusPortalController.getPlacementPortalData(stu.Id);
        List<CampusWrappers.StudentWrapper> nullSchedStudents = CampusPortalController.getStudentsForSchedule(null);
        List<CampusWrappers.StudentWrapper> fallbackStudents = CampusPortalController.getStudentsForSchedule(
            unEnrolledSched.Id
        );
        List<CampusWrappers.StudentWrapper> defaultLimitStudents = CampusPortalController.getStudents(null, null);
        Test.stopTest();

        System.assertEquals(5, searchHits.size(), 'Expected SOSL hits across all 5 object types');
        System.assertEquals(1, allPlacement.interviews.size(), 'Expected 1 interview in all placement data');
        System.assertEquals(1, stuPlacement.interviews.size(), 'Expected 1 interview in student placement data');
        System.assert(!nullSchedStudents.isEmpty(), 'Null schedule should fall back to all students');
        System.assert(!fallbackStudents.isEmpty(), 'Schedule with no enrollments should fall back to active students');
        System.assert(!defaultLimitStudents.isEmpty(), 'Null limit should use default query limit');
        System.assertEquals(1, [SELECT COUNT() FROM Department__c WHERE Id = :dept.Id]);
    }

    @IsTest
    static void testAdditionalNegativeAndEdgeCases() {
        Student__c stu = [SELECT Id FROM Student__c LIMIT 1];
        Job_Posting__c job = [SELECT Id FROM Job_Posting__c LIMIT 1];
        Class_Schedule__c sched = [SELECT Id FROM Class_Schedule__c LIMIT 1];

        CampusPortalController.AttendanceInput invalidEntry = new CampusPortalController.AttendanceInput();
        invalidEntry.studentId = null;
        invalidEntry.status = null;

        Test.startTest();
        Boolean threwMissingStudent = false;
        try {
            CampusPortalController.getStudentPortalData(job.Id);
        } catch (AuraHandledException e) {
            threwMissingStudent = true;
        }
        System.assertEquals(true, threwMissingStudent, 'Expected error for non-existent student Id');

        Boolean threwNullSched = false;
        try {
            CampusPortalController.recordBulkAttendance(
                new List<CampusPortalController.AttendanceInput>{ invalidEntry },
                null,
                Date.today(),
                null
            );
        } catch (AuraHandledException e) {
            threwNullSched = true;
        }
        System.assertEquals(true, threwNullSched, 'Expected error for null schedule');

        Boolean threwNoValidEntries = false;
        try {
            CampusPortalController.recordBulkAttendance(
                new List<CampusPortalController.AttendanceInput>{ invalidEntry },
                sched.Id,
                Date.today(),
                null
            );
        } catch (AuraHandledException e) {
            threwNoValidEntries = true;
        }
        System.assertEquals(true, threwNoValidEntries, 'Expected error when all attendance entries are invalid');

        Boolean threwMissingJob = false;
        try {
            CampusPortalController.checkJobEligibility(stu.Id, 8.0, 2026);
        } catch (AuraHandledException e) {
            threwMissingJob = true;
        }
        System.assertEquals(true, threwMissingJob, 'Expected error for non-existent job posting Id');

        Boolean threwBadCgpa = false;
        try {
            CampusPortalController.submitJobApplication(stu.Id, job.Id, 11.5, 2026, null);
        } catch (AuraHandledException e) {
            threwBadCgpa = true;
        }
        System.assertEquals(true, threwBadCgpa, 'Expected error for CGPA > 10');

        Boolean threwBadGradYear = false;
        try {
            CampusPortalController.submitJobApplication(stu.Id, job.Id, 8.5, 1900, null);
        } catch (AuraHandledException e) {
            threwBadGradYear = true;
        }
        System.assertEquals(true, threwBadGradYear, 'Expected error for invalid graduation year');

        Boolean threwBadUrl = false;
        try {
            CampusPortalController.submitJobApplication(stu.Id, job.Id, 8.5, 2026, 'javascript:alert(1)');
        } catch (AuraHandledException e) {
            threwBadUrl = true;
        }
        System.assertEquals(true, threwBadUrl, 'Expected error for invalid resume URL');
        Test.stopTest();
    }

    @IsTest
    static void testRemainingBranchCoverage() {
        Student__c stu = [SELECT Id FROM Student__c LIMIT 1];
        Class_Schedule__c sched = [SELECT Id FROM Class_Schedule__c LIMIT 1];
        Student_Fee__c fee = [SELECT Id, Balance_Amount__c FROM Student_Fee__c LIMIT 1];
        Department__c emptyDept = CampusTestDataFactory.createDepartment(false);
        emptyDept.Department_Code__c = 'EMPTYDEPT';
        insert emptyDept;

        CampusPortalController.AttendanceInput lateEntry = new CampusPortalController.AttendanceInput();
        lateEntry.studentId = stu.Id;
        lateEntry.status = CampusConstants.ATTENDANCE_LATE;
        lateEntry.remarks = 'Arrived late';

        Test.startTest();
        Boolean threwMissingFaculty = false;
        try {
            CampusPortalController.getFacultyPortalData(stu.Id);
        } catch (AuraHandledException e) {
            threwMissingFaculty = true;
        }
        System.assertEquals(true, threwMissingFaculty, 'Expected error for non-existent faculty Id');

        Integer attCount = CampusPortalController.recordBulkAttendance(
            new List<CampusPortalController.AttendanceInput>{ lateEntry },
            sched.Id,
            Date.today().addDays(-2),
            null
        );
        System.assertEquals(1, attCount, 'Expected 1 attendance record with default method');

        Boolean threwBadAmount = false;
        try {
            CampusPortalController.recordFeePayment(fee.Id, stu.Id, 0, null, null);
        } catch (AuraHandledException e) {
            threwBadAmount = true;
        }
        System.assertEquals(true, threwBadAmount, 'Expected error for zero payment amount');

        CampusWrappers.StudentFeeWrapper updatedFee = CampusPortalController.recordFeePayment(
            fee.Id,
            stu.Id,
            10,
            null,
            'REF-UPI-1'
        );
        System.assertNotEquals(null, updatedFee, 'Expected updated fee wrapper with default UPI method');

        List<CampusPortalController.DepartmentStatWrapper> stats = CampusPortalController.getDepartmentStats();
        Boolean foundEmptyDept = false;
        for (CampusPortalController.DepartmentStatWrapper d : stats) {
            if (d.departmentId == emptyDept.Id) {
                foundEmptyDept = true;
                System.assertEquals(0, d.studentCount, 'Empty department should have 0 students');
            }
        }
        System.assertEquals(true, foundEmptyDept, 'Expected newly created empty department in stats');
        Test.stopTest();
    }
}
