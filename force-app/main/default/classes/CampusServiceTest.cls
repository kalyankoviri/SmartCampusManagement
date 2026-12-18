/**
 * @description Comprehensive unit, negative, bulk (200-record), and governor-limit tests
 *              for Phase 5 Enterprise Business Logic Services:
 *              StudentEnrollmentService, AttendanceService, ExaminationResultService,
 *              FeePaymentService, and PlacementService.
 * @author Smart Campus Engineering
 * @group ServiceTests
 */
@IsTest
private class CampusServiceTest {

    @TestSetup
    static void setupServiceTestData() {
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
            Faculty_ID__c = 'FAC2001',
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

        Course__c smallCourse = new Course__c(
            Name = 'Honors AI Seminar',
            Course_Code__c = 'CSE499',
            Course_Coordinator__c = fac.Id,
            Department__c = dept.Id,
            Description__c = 'Small capacity honors seminar in artificial intelligence.',
            Course_Duration__c = 1,
            Course_Fee__c = 10000,
            Total_Seats__c = 1,
            Course_Level__c = CampusConstants.COURSE_LEVEL_UG,
            Course_Type__c = CampusConstants.COURSE_LEVEL_UG,
            Eligibility_Criteria__c = 'Minimum 8.0 CGPA',
            Status__c = CampusConstants.STATUS_ACTIVE
        );
        insert smallCourse;

        Academic_Term__c term = new Academic_Term__c(
            Name = 'Fall 2026',
            Academic_Year__c = '2026-2027',
            Semester__c = 'Semester 1',
            Status__c = CampusConstants.TERM_STATUS_UPCOMING,
            Start_Date__c = Date.today().addDays(10),
            End_Date__c = Date.today().addDays(180),
            Registration_Start_Date__c = Date.today().addDays(1),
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

        Class_Schedule__c schedule = new Class_Schedule__c(
            Course_Subject__c = subject.Id,
            Faculty__c = fac.Id,
            Academic_Term__c = term.Id,
            Class_Date__c = Date.today(),
            Day_of_Week__c = 'Monday',
            Start_Time__c = Time.newInstance(9, 0, 0, 0),
            End_Time__c = Time.newInstance(10, 0, 0, 0),
            Building__c = 'Main Block',
            Classroom__c = 'Room 101',
            Schedule_Status__c = CampusConstants.SCHEDULE_STATUS_SCHEDULED
        );
        insert schedule;

        List<Student__c> students = new List<Student__c>();
        for (Integer i = 0; i < 5; i++) {
            students.add(new Student__c(
                Name = 'Service Student ' + i,
                Department__c = dept.Id,
                Student_Id__c = 'SVC200' + i,
                Email__c = 'svcstudent' + i + '@smartcampus.edu',
                Phone_Number__c = '987650000' + i,
                DOB__c = Date.today().addYears(-20),
                Admission_Date__c = Date.today().addDays(-30),
                Blood_Group__c = 'O+',
                Gender__c = CampusConstants.GENDER_MALE,
                Guardian_Name__c = 'Guardian ' + i,
                Guardian_Email__c = 'svcguardian' + i + '@smartcampus.edu',
                Guardian_Phone__c = '987651000' + i,
                Status__c = CampusConstants.STUDENT_STATUS_ACTIVE,
                Student_Status__c = CampusConstants.STUDENT_STATUS_ACTIVE
            ));
        }
        insert students;

        Fee_Structure__c feeStruct = new Fee_Structure__c(
            Course__c = course.Id,
            Academic_Term__c = term.Id,
            Fee_Category__c = 'Tuition Fee',
            Fee_Amount__c = 5000,
            Late_Fee__c = 0,
            Due_Date__c = Date.today().addDays(30),
            Mandatory__c = true,
            Status__c = CampusConstants.STATUS_ACTIVE
        );
        insert feeStruct;

        Student_Fee__c stuFee = new Student_Fee__c(
            Student__c = students[0].Id,
            Fee_Structure__c = feeStruct.Id,
            Academic_Term__c = term.Id,
            Total_Fee__c = 5000,
            Amount_Paid__c = 0,
            Discount__c = 0,
            Late_Fee__c = 0,
            Due_Date__c = Date.today().addDays(30),
            Payment_Status__c = CampusConstants.FEE_STATUS_PENDING
        );
        insert stuFee;

        Company__c company = new Company__c(
            Name = 'Acme Tech',
            Company_Code__c = 'ACM01',
            Email__c = 'hr@acmetech.example.com',
            Phone_Number__c = '9876543210',
            Website__c = 'https://acmetech.example.com',
            Industry__c = 'Information Technology',
            Company_Size__c = 'Medium',
            Partnership_Status__c = CampusConstants.PARTNERSHIP_ACTIVE,
            HR_Contact_Name__c = 'HR Lead',
            HR_Contact_Email__c = 'lead@acmetech.example.com',
            HR_Contact_Phone__c = '9876543211'
        );
        insert company;

        Job_Posting__c job = new Job_Posting__c(
            Name = 'Software Engineer',
            Company__c = company.Id,
            Job_Status__c = CampusConstants.JOB_STATUS_OPEN,
            Job_Type__c = 'Full-Time',
            Employment_Type__c = 'On-Campus',
            Job_Description__c = 'Software engineer campus placement role.',
            Location__c = 'Bengaluru',
            Minimum_Salary__c = 600000,
            Maximum_Salary__c = 1000000,
            Minimum_CGPA__c = 7.5,
            Passing_Year__c = 2026,
            Vacancies__c = 5,
            Application_Deadline__c = Date.today().addDays(30)
        );
        insert job;
    }

    @IsTest
    static void testStudentEnrollmentServicePositiveAndNegative() {
        Department__c dept = [SELECT Id FROM Department__c LIMIT 1];
        Course__c mainCourse = [SELECT Id FROM Course__c WHERE Course_Code__c = 'CSE101' LIMIT 1];
        Course__c smallCourse = [SELECT Id FROM Course__c WHERE Course_Code__c = 'CSE499' LIMIT 1];
        Academic_Term__c term = [SELECT Id FROM Academic_Term__c LIMIT 1];
        List<Student__c> students = [SELECT Id FROM Student__c ORDER BY Name ASC];

        Test.startTest();
        List<CampusWrappers.StudentWrapper> deptStudents =
            StudentEnrollmentService.getStudentsByDepartment(dept.Id, 10);
        System.assertEquals(5, deptStudents.size());

        // Enroll student 0 in smallCourse (capacity 1)
        List<Student_Enrollment__c> created = StudentEnrollmentService.enrollStudents(
            new List<Student_Enrollment__c>{
                new Student_Enrollment__c(
                    Student__c = students[0].Id,
                    Course__c = smallCourse.Id,
                    Academic_Term__c = term.Id,
                    Enrollment_Date__c = Date.today().addDays(10),
                    Registration_Number__c = 'REG20260001'
                )
            }
        );
        System.assertEquals(1, created.size());

        Map<Id, Integer> remaining = StudentEnrollmentService.getRemainingCourseSeats(
            new Set<Id>{ smallCourse.Id, mainCourse.Id },
            term.Id
        );
        System.assertEquals(0, remaining.get(smallCourse.Id));
        System.assertEquals(250, remaining.get(mainCourse.Id));

        // Duplicate enrollment rejected
        Boolean dupThrown = false;
        try {
            StudentEnrollmentService.enrollStudents(
                new List<Student_Enrollment__c>{
                    new Student_Enrollment__c(
                        Student__c = students[0].Id,
                        Course__c = smallCourse.Id,
                        Academic_Term__c = term.Id,
                        Enrollment_Date__c = Date.today().addDays(10),
                        Registration_Number__c = 'REG20260002'
                    )
                }
            );
        } catch (CampusException.ValidationException ex) {
            dupThrown = true;
        }
        System.assert(dupThrown, 'Duplicate enrollment should throw ValidationException.');

        // Capacity exceeded rejected
        Boolean capThrown = false;
        try {
            StudentEnrollmentService.enrollStudents(
                new List<Student_Enrollment__c>{
                    new Student_Enrollment__c(
                        Student__c = students[1].Id,
                        Course__c = smallCourse.Id,
                        Academic_Term__c = term.Id,
                        Enrollment_Date__c = Date.today().addDays(10),
                        Registration_Number__c = 'REG20260003'
                    )
                }
            );
        } catch (CampusException.ValidationException ex) {
            capThrown = true;
        }
        System.assert(capThrown, 'Capacity exceeded should throw ValidationException.');

        // Update student status
        List<Student__c> updatedStu = StudentEnrollmentService.updateStudentStatus(
            new Set<Id>{ students[2].Id },
            CampusConstants.STUDENT_STATUS_INACTIVE
        );
        System.assertEquals(1, updatedStu.size());
        System.assertEquals(CampusConstants.STUDENT_STATUS_INACTIVE, updatedStu[0].Status__c);

        // Invalid status rejected
        Boolean statusThrown = false;
        try {
            StudentEnrollmentService.updateStudentStatus(new Set<Id>{ students[2].Id }, 'BadStatus');
        } catch (CampusException.ValidationException ex) {
            statusThrown = true;
        }
        System.assert(statusThrown, 'Invalid status should throw ValidationException.');
        Test.stopTest();
    }

    @IsTest
    static void testStudentEnrollmentBulk200Records() {
        Department__c dept = [SELECT Id FROM Department__c LIMIT 1];
        Course__c mainCourse = [SELECT Id FROM Course__c WHERE Course_Code__c = 'CSE101' LIMIT 1];
        Academic_Term__c term = [SELECT Id FROM Academic_Term__c LIMIT 1];

        List<Student__c> bulkStudents = new List<Student__c>();
        for (Integer i = 0; i < 200; i++) {
            String suffix = String.valueOf(i).leftPad(3, '0');
            bulkStudents.add(new Student__c(
                Name = 'Bulk Student ' + suffix,
                Department__c = dept.Id,
                Student_Id__c = 'BLK' + suffix,
                Email__c = 'bulk' + suffix + '@smartcampus.edu',
                Phone_Number__c = '9876540' + suffix,
                DOB__c = Date.today().addYears(-20),
                Admission_Date__c = Date.today().addDays(-10),
                Blood_Group__c = 'A+',
                Gender__c = CampusConstants.GENDER_FEMALE,
                Guardian_Name__c = 'Bulk Guardian ' + suffix,
                Guardian_Email__c = 'bguard' + suffix + '@smartcampus.edu',
                Guardian_Phone__c = '9876550' + suffix,
                Status__c = CampusConstants.STUDENT_STATUS_ACTIVE,
                Student_Status__c = CampusConstants.STUDENT_STATUS_ACTIVE
            ));
        }
        insert bulkStudents;

        List<Student_Enrollment__c> enrollments = new List<Student_Enrollment__c>();
        for (Integer i = 0; i < 200; i++) {
            String regNum = 'REG2026' + String.valueOf(1000 + i);
            enrollments.add(new Student_Enrollment__c(
                Student__c = bulkStudents[i].Id,
                Course__c = mainCourse.Id,
                Academic_Term__c = term.Id,
                Enrollment_Date__c = Date.today().addDays(10),
                Registration_Number__c = regNum
            ));
        }

        Test.startTest();
        List<Student_Enrollment__c> inserted = StudentEnrollmentService.enrollStudents(enrollments);
        Integer soqlUsed = Limits.getQueries();
        Test.stopTest();

        System.assertEquals(200, inserted.size(), 'All 200 enrollments should succeed.');
        System.assert(soqlUsed < 20, 'Bulk enrollment should stay well within SOQL limits. Used: ' + soqlUsed);
    }

    @IsTest
    static void testAttendanceServiceBulkAndAlerts() {
        Class_Schedule__c sched = [SELECT Id, Faculty__c FROM Class_Schedule__c LIMIT 1];
        List<Student__c> students = [SELECT Id FROM Student__c ORDER BY Name ASC];

        List<Attendance__c> records = new List<Attendance__c>{
            new Attendance__c(
                Student__c = students[0].Id,
                Class_Schedule__c = sched.Id,
                Faculty__c = sched.Faculty__c,
                Attendance_Date__c = Date.today(),
                Check_In_Time__c = Datetime.now(),
                Attendance_Status__c = CampusConstants.ATTENDANCE_PRESENT
            ),
            new Attendance__c(
                Student__c = students[1].Id,
                Class_Schedule__c = sched.Id,
                Faculty__c = sched.Faculty__c,
                Attendance_Date__c = Date.today(),
                Attendance_Status__c = CampusConstants.ATTENDANCE_ABSENT
            ),
            new Attendance__c(
                Student__c = students[2].Id,
                Class_Schedule__c = sched.Id,
                Faculty__c = sched.Faculty__c,
                Attendance_Date__c = Date.today(),
                Attendance_Status__c = CampusConstants.ATTENDANCE_HALF_DAY
            ),
            new Attendance__c(
                Student__c = students[3].Id,
                Class_Schedule__c = sched.Id,
                Faculty__c = sched.Faculty__c,
                Attendance_Date__c = Date.today(),
                Attendance_Status__c = CampusConstants.ATTENDANCE_EXCUSED
            )
        };

        Test.startTest();
        List<Attendance__c> inserted = AttendanceService.recordBulkAttendance(records);
        System.assertEquals(4, inserted.size());

        Map<Id, Decimal> pcts = AttendanceService.calculateAttendancePercentages(
            new Set<Id>{ students[0].Id, students[1].Id, students[2].Id, students[3].Id, students[4].Id },
            Date.today().addDays(-1),
            Date.today()
        );
        System.assertEquals(100.00, pcts.get(students[0].Id));
        System.assertEquals(0.00, pcts.get(students[1].Id));
        System.assertEquals(50.00, pcts.get(students[2].Id));
        System.assertEquals(0.00, pcts.get(students[3].Id));
        System.assertEquals(0.00, pcts.get(students[4].Id));

        AttendanceService.evaluateLowAttendanceAfterInsert(inserted);
        List<CampusWrappers.AttendanceWrapper> wrapped = AttendanceService.getStudentAttendance(
            new Set<Id>{ students[0].Id },
            null,
            null
        );
        System.assertEquals(1, wrapped.size());

        // Duplicate attendance rejected
        Boolean dupThrown = false;
        try {
            AttendanceService.recordBulkAttendance(new List<Attendance__c>{
                new Attendance__c(
                    Student__c = students[0].Id,
                    Class_Schedule__c = sched.Id,
                    Attendance_Date__c = Date.today(),
                    Attendance_Status__c = CampusConstants.ATTENDANCE_PRESENT
                )
            });
        } catch (CampusException.ValidationException ex) {
            dupThrown = true;
        }
        System.assert(dupThrown, 'Duplicate attendance should throw ValidationException.');
        Test.stopTest();

        List<Notification__c> alerts = [
            SELECT Id, Student__c, Notification_Type__c
            FROM Notification__c
            WHERE Notification_Type__c = :CampusConstants.NOTIFICATION_TYPE_ATTENDANCE
              AND Student__c IN :new Set<Id>{ students[1].Id, students[2].Id }
        ];
        System.assert(alerts.size() >= 2, 'Low attendance alerts should be created for Absent and Half Day students.');
    }

    @IsTest
    static void testExaminationResultService() {
        Course__c course = [SELECT Id FROM Course__c WHERE Course_Code__c = 'CSE101' LIMIT 1];
        Course_Subject__c subject = [SELECT Id FROM Course_Subject__c LIMIT 1];
        Academic_Term__c term = [SELECT Id FROM Academic_Term__c LIMIT 1];
        List<Student__c> students = [SELECT Id FROM Student__c ORDER BY Name ASC];

        Examination__c exam = new Examination__c(
            Name = 'Midterm Data Structures',
            Course__c = course.Id,
            Course_Subject__c = subject.Id,
            Academic_Term__c = term.Id,
            Exam_Date__c = Date.today().addDays(15),
            Start_Time__c = Time.newInstance(10, 0, 0, 0),
            End_Time__c = Time.newInstance(12, 0, 0, 0),
            Exam_Status__c = CampusConstants.EXAM_STATUS_SCHEDULED,
            Exam_Type__c = 'Mid Examination',
            Examination_Venue__c = 'Auditorium',
            Maximum_Marks__c = 100,
            Passing_Marks__c = 40
        );

        Test.startTest();
        ExaminationResultService.validateExamSchedules(new List<Examination__c>{ exam });
        insert exam;

        // Overlapping exam conflict rejected
        Examination__c conflict = new Examination__c(
            Name = 'Conflict Exam',
            Course__c = course.Id,
            Course_Subject__c = subject.Id,
            Academic_Term__c = term.Id,
            Exam_Date__c = Date.today().addDays(15),
            Start_Time__c = Time.newInstance(11, 0, 0, 0),
            End_Time__c = Time.newInstance(13, 0, 0, 0),
            Exam_Status__c = CampusConstants.EXAM_STATUS_SCHEDULED,
            Exam_Type__c = 'Mid Examination',
            Examination_Venue__c = 'Room 202',
            Maximum_Marks__c = 100,
            Passing_Marks__c = 40
        );
        Boolean conflictThrown = false;
        try {
            ExaminationResultService.validateExamSchedules(new List<Examination__c>{ conflict });
        } catch (CampusException.ValidationException ex) {
            conflictThrown = true;
        }
        System.assert(conflictThrown, 'Overlapping exam should throw ValidationException.');

        System.assertEquals('A+', ExaminationResultService.calculateGrade(95, 100));
        System.assertEquals('A', ExaminationResultService.calculateGrade(85, 100));
        System.assertEquals('B', ExaminationResultService.calculateGrade(75, 100));
        System.assertEquals('C', ExaminationResultService.calculateGrade(65, 100));
        System.assertEquals('D', ExaminationResultService.calculateGrade(45, 100));
        System.assertEquals('F', ExaminationResultService.calculateGrade(25, 100));
        System.assertEquals(10.0, ExaminationResultService.calculateGradePoints('A+'));

        Examination__c completedExam = new Examination__c(
            Name = 'Today Completed Exam',
            Course__c = course.Id,
            Course_Subject__c = subject.Id,
            Academic_Term__c = term.Id,
            Exam_Date__c = Date.today(),
            Start_Time__c = Time.newInstance(8, 0, 0, 0),
            End_Time__c = Time.newInstance(10, 0, 0, 0),
            Exam_Status__c = CampusConstants.EXAM_STATUS_COMPLETED,
            Exam_Type__c = 'Mid Examination',
            Examination_Venue__c = 'Hall B',
            Maximum_Marks__c = 100,
            Passing_Marks__c = 40
        );
        insert completedExam;

        Exam_Result__c res1 = new Exam_Result__c(
            Student__c = students[0].Id,
            Examination__c = completedExam.Id,
            Marks_Obtained__c = 92,
            Maximum_Marks__c = 100,
            Result_Date__c = Date.today(),
            Published__c = false
        );
        Exam_Result__c res2 = new Exam_Result__c(
            Student__c = students[1].Id,
            Examination__c = completedExam.Id,
            Marks_Obtained__c = 82,
            Maximum_Marks__c = 100,
            Result_Date__c = Date.today(),
            Published__c = false
        );
        insert new List<Exam_Result__c>{ res1, res2 };

        List<Exam_Result__c> published = ExaminationResultService.publishResults(
            new Set<Id>{ res1.Id, res2.Id }
        );
        System.assertEquals(2, published.size());

        ExaminationResultService.notifyPublishedResults(published, null);

        Map<Id, Decimal> gpaMap = ExaminationResultService.calculateStudentGPA(
            new Set<Id>{ students[0].Id, students[1].Id, students[2].Id }
        );
        System.assertEquals(10.00, gpaMap.get(students[0].Id));
        System.assertEquals(9.00, gpaMap.get(students[1].Id));
        System.assertEquals(0.0, gpaMap.get(students[2].Id));

        List<CampusWrappers.ExamResultWrapper> wrappers = ExaminationResultService.getStudentResults(
            new Set<Id>{ students[0].Id },
            true
        );
        System.assertEquals(1, wrappers.size());
        Test.stopTest();
    }

    @IsTest
    static void testFeePaymentService() {
        Student_Fee__c stuFee = [
            SELECT Id, Student__c, Total_Fee__c
            FROM Student_Fee__c
            LIMIT 1
        ];

        Test.startTest();
        System.assertEquals(4500, FeePaymentService.calculateNetFee(5000, 0, 500));

        List<Student_Fee__c> discounted = FeePaymentService.applyDiscount(
            new Map<Id, Decimal>{ stuFee.Id => 1000 }
        );
        System.assertEquals(1000, discounted[0].Discount__c);
        System.assertEquals(4000, discounted[0].Balance_Amount__c);

        // Partial payment
        FeePaymentService.recordPayments(new List<Payment__c>{
            new Payment__c(
                Student_Fee__c = stuFee.Id,
                Student__c = stuFee.Student__c,
                Payment_Amount__c = 1500,
                Payment_Method__c = CampusConstants.PAYMENT_METHOD_UPI
            )
        });
        Student_Fee__c afterPartial = [
            SELECT Amount_Paid__c, Balance_Amount__c, Payment_Status__c
            FROM Student_Fee__c
            WHERE Id = :stuFee.Id
        ];
        System.assertEquals(1500, afterPartial.Amount_Paid__c);
        System.assertEquals(2500, afterPartial.Balance_Amount__c);
        System.assertEquals(CampusConstants.FEE_STATUS_PARTIALLY_PAID, afterPartial.Payment_Status__c);

        // Final payment
        FeePaymentService.recordPayments(new List<Payment__c>{
            new Payment__c(
                Student_Fee__c = stuFee.Id,
                Student__c = stuFee.Student__c,
                Payment_Amount__c = 2500,
                Payment_Method__c = CampusConstants.PAYMENT_METHOD_NET_BANKING
            )
        });
        Student_Fee__c afterFull = [
            SELECT Amount_Paid__c, Balance_Amount__c, Payment_Status__c
            FROM Student_Fee__c
            WHERE Id = :stuFee.Id
        ];
        System.assertEquals(4000, afterFull.Amount_Paid__c);
        System.assertEquals(0, afterFull.Balance_Amount__c);
        System.assertEquals(CampusConstants.FEE_STATUS_PAID, afterFull.Payment_Status__c);

        List<CampusWrappers.StudentFeeWrapper> feeWrappers = FeePaymentService.getStudentFees(
            new Set<Id>{ stuFee.Student__c },
            new Set<String>{ CampusConstants.FEE_STATUS_PAID }
        );
        System.assertEquals(1, feeWrappers.size());

        // Negative discount rejected
        Boolean negDisc = false;
        try {
            FeePaymentService.applyDiscount(new Map<Id, Decimal>{ stuFee.Id => -50 });
        } catch (CampusException.ValidationException ex) {
            negDisc = true;
        }
        System.assert(negDisc, 'Negative discount should throw ValidationException.');
        Test.stopTest();
    }

    @IsTest
    static void testPlacementService() {
        List<Student__c> students = [SELECT Id FROM Student__c ORDER BY Name ASC];
        Job_Posting__c job = [SELECT Id FROM Job_Posting__c LIMIT 1];

        Job_Application__c eligibleApp = new Job_Application__c(
            Student__c = students[0].Id,
            Job_Posting__c = job.Id,
            Application_Status__c = CampusConstants.APP_STATUS_APPLIED,
            Applied_Through__c = 'Campus Placement',
            Application_Date__c = Date.today(),
            Status_Date__c = Date.today(),
            CGPA__c = 8.5,
            Graduation_Year__c = 2026,
            Resume_URL__c = 'https://example.com/resume0.pdf'
        );
        Job_Application__c ineligibleApp = new Job_Application__c(
            Student__c = students[1].Id,
            Job_Posting__c = job.Id,
            Application_Status__c = CampusConstants.APP_STATUS_APPLIED,
            Applied_Through__c = 'Campus Placement',
            Application_Date__c = Date.today(),
            Status_Date__c = Date.today(),
            CGPA__c = 8.0,
            Graduation_Year__c = 2026
        );
        insert new List<Job_Application__c>{ eligibleApp, ineligibleApp };

        Test.startTest();
        System.assertEquals(1, PlacementService.getOpenJobs(10).size());
        System.assertEquals(1, PlacementService.getStudentApplications(new Set<Id>{ students[0].Id }).size());

        Map<Id, Boolean> eligibility = PlacementService.evaluateEligibility(
            new List<Job_Application__c>{ eligibleApp, ineligibleApp }
        );
        System.assertEquals(true, eligibility.get(eligibleApp.Id));
        System.assertEquals(true, eligibility.get(ineligibleApp.Id));

        // Verify in-memory eligibility check returns false when CGPA is below Minimum_CGPA__c
        Job_Posting__c queriedJob = [
            SELECT Id, Job_Status__c, Minimum_CGPA__c, Passing_Year__c,
                   Application_Deadline__c, Company__r.Partnership_Status__c
            FROM Job_Posting__c
            WHERE Id = :job.Id
        ];
        Job_Application__c lowCgpaApp = new Job_Application__c(
            CGPA__c = 6.0,
            Graduation_Year__c = 2026
        );
        System.assertEquals(false, PlacementService.isApplicationEligible(lowCgpaApp, queriedJob));

        // Progress eligibleApp Applied -> Shortlisted -> Interview -> Selected
        PlacementService.progressApplicationStatus(
            new Map<Id, String>{ eligibleApp.Id => CampusConstants.APP_STATUS_SHORTLISTED }
        );

        Interview__c iv = new Interview__c(
            Job_Application__c = eligibleApp.Id,
            Interview_Date__c = Date.today().addDays(2),
            Start_Time__c = Time.newInstance(10, 0, 0, 0),
            End_Time__c = Time.newInstance(11, 0, 0, 0),
            Interview_Mode__c = 'Online',
            Interview_Location__c = 'https://meet.example.com/abc',
            Interview_Round__c = 'Technical',
            Interview_Status__c = CampusConstants.INTERVIEW_STATUS_SCHEDULED,
            Interviewer_Name__c = 'Jane Doe',
            Interviewer_Email__c = 'jane@acmetech.example.com'
        );
        PlacementService.validateInterviewSchedules(new List<Interview__c>{ iv });
        insert iv;

        // Overlapping interview rejected
        Interview__c overlapIv = new Interview__c(
            Job_Application__c = eligibleApp.Id,
            Interview_Date__c = Date.today().addDays(2),
            Start_Time__c = Time.newInstance(10, 30, 0, 0),
            End_Time__c = Time.newInstance(11, 30, 0, 0),
            Interview_Mode__c = 'Online',
            Interview_Location__c = 'https://meet.example.com/xyz',
            Interview_Round__c = 'HR',
            Interview_Status__c = CampusConstants.INTERVIEW_STATUS_SCHEDULED,
            Interviewer_Name__c = 'John Smith',
            Interviewer_Email__c = 'john@acmetech.example.com'
        );
        Boolean overlapThrown = false;
        try {
            PlacementService.validateInterviewSchedules(new List<Interview__c>{ overlapIv });
        } catch (CampusException.ValidationException ex) {
            overlapThrown = true;
        }
        System.assert(overlapThrown, 'Overlapping interview should throw ValidationException.');

        // Invalid transition rejected (Applied -> Selected directly)
        Boolean invalidTransition = false;
        try {
            PlacementService.progressApplicationStatus(
                new Map<Id, String>{ ineligibleApp.Id => CampusConstants.APP_STATUS_SELECTED }
            );
        } catch (CampusException.ValidationException ex) {
            invalidTransition = true;
        }
        System.assert(invalidTransition, 'Invalid status transition should throw ValidationException.');

        // Missing resume rejected for Shortlisted
        Boolean missingResume = false;
        try {
            PlacementService.progressApplicationStatus(
                new Map<Id, String>{ ineligibleApp.Id => CampusConstants.APP_STATUS_SHORTLISTED }
            );
        } catch (CampusException.ValidationException ex) {
            missingResume = true;
        }
        System.assert(missingResume, 'Shortlisting without Resume URL should throw ValidationException.');

        // Notify status changes helper
        Map<Id, Job_Application__c> oldAppMap = new Map<Id, Job_Application__c>{
            eligibleApp.Id => new Job_Application__c(
                Id = eligibleApp.Id,
                Student__c = students[0].Id,
                Application_Status__c = CampusConstants.APP_STATUS_APPLIED
            )
        };
        eligibleApp.Application_Status__c = CampusConstants.APP_STATUS_SELECTED;
        PlacementService.notifyApplicationStatusChanges(
            new List<Job_Application__c>{ eligibleApp },
            oldAppMap
        );

        // Additional eligibility negative checks
        System.assertEquals(false, PlacementService.isApplicationEligible(null, queriedJob));
        Job_Posting__c closedJob = queriedJob.clone(false, true, false, false);
        closedJob.Job_Status__c = CampusConstants.JOB_STATUS_CLOSED;
        System.assertEquals(false, PlacementService.isApplicationEligible(eligibleApp, closedJob));
        Job_Posting__c expiredJob = queriedJob.clone(false, true, false, false);
        expiredJob.Application_Deadline__c = Date.today().addDays(-1);
        System.assertEquals(false, PlacementService.isApplicationEligible(eligibleApp, expiredJob));
        Job_Application__c wrongYearApp = new Job_Application__c(CGPA__c = 9.0, Graduation_Year__c = 2025);
        System.assertEquals(false, PlacementService.isApplicationEligible(wrongYearApp, queriedJob));

        // Invalid interview times
        Boolean badTime = false;
        try {
            PlacementService.validateInterviewSchedules(new List<Interview__c>{
                new Interview__c(
                    Job_Application__c = eligibleApp.Id,
                    Interview_Date__c = Date.today().addDays(3),
                    Start_Time__c = Time.newInstance(12, 0, 0, 0),
                    End_Time__c = Time.newInstance(11, 0, 0, 0)
                )
            });
        } catch (CampusException.ValidationException ex) {
            badTime = true;
        }
        System.assert(badTime, 'End time before start time should throw ValidationException.');
        Test.stopTest();
    }

    @IsTest
    static void testServiceEdgeCasesAndNullGuards() {
        Course__c course = [SELECT Id FROM Course__c WHERE Course_Code__c = 'CSE101' LIMIT 1];
        Course_Subject__c subject = [SELECT Id FROM Course_Subject__c LIMIT 1];
        Academic_Term__c term = [SELECT Id, Start_Date__c, End_Date__c FROM Academic_Term__c LIMIT 1];
        Student_Fee__c stuFee = [SELECT Id FROM Student_Fee__c LIMIT 1];

        Test.startTest();
        // Null/empty guards across all 5 services
        System.assertEquals(0, StudentEnrollmentService.updateStudentStatus(null, CampusConstants.STUDENT_STATUS_ACTIVE).size());
        System.assertEquals(0, StudentEnrollmentService.enrollStudents(null).size());
        System.assertEquals(0, StudentEnrollmentService.getRemainingCourseSeats(null, null).size());
        StudentEnrollmentService.validateEnrollments(null);

        System.assertEquals(0, AttendanceService.recordBulkAttendance(null).size());
        System.assertEquals(0, AttendanceService.calculateAttendancePercentages(null, null, null).size());
        System.assertEquals(0, AttendanceService.generateLowAttendanceAlerts(null).size());
        AttendanceService.evaluateLowAttendanceAfterInsert(null);

        ExaminationResultService.validateExamSchedules(null);
        System.assertEquals(0, ExaminationResultService.calculateStudentGPA(null).size());
        System.assertEquals(0, ExaminationResultService.publishResults(null).size());
        ExaminationResultService.notifyPublishedResults(null, null);

        System.assertEquals(0, FeePaymentService.applyDiscount(null).size());
        System.assertEquals(0, FeePaymentService.recordPayments(null).size());
        System.assertEquals(0, FeePaymentService.recalculateStudentFees(null).size());
        FeePaymentService.recalculateStudentFees(new Set<Id>{ stuFee.Id });

        System.assertEquals(0, PlacementService.evaluateEligibility(null).size());
        PlacementService.validateInterviewSchedules(null);
        System.assertEquals(0, PlacementService.progressApplicationStatus(null).size());
        PlacementService.notifyApplicationStatusChanges(null, null);

        // ExaminationResultService validation branches
        Boolean badExamTime = false;
        try {
            ExaminationResultService.validateExamSchedules(new List<Examination__c>{
                new Examination__c(
                    Course__c = course.Id,
                    Course_Subject__c = subject.Id,
                    Academic_Term__c = term.Id,
                    Exam_Date__c = term.Start_Date__c,
                    Start_Time__c = Time.newInstance(12, 0, 0, 0),
                    End_Time__c = Time.newInstance(10, 0, 0, 0)
                )
            });
        } catch (CampusException.ValidationException ex) {
            badExamTime = true;
        }
        System.assert(badExamTime);

        Boolean badExamMarks = false;
        try {
            ExaminationResultService.validateExamSchedules(new List<Examination__c>{
                new Examination__c(
                    Course__c = course.Id,
                    Course_Subject__c = subject.Id,
                    Academic_Term__c = term.Id,
                    Exam_Date__c = term.Start_Date__c,
                    Start_Time__c = Time.newInstance(10, 0, 0, 0),
                    End_Time__c = Time.newInstance(12, 0, 0, 0),
                    Maximum_Marks__c = 50,
                    Passing_Marks__c = 60
                )
            });
        } catch (CampusException.ValidationException ex) {
            badExamMarks = true;
        }
        System.assert(badExamMarks);

        Boolean outOfTermDate = false;
        try {
            ExaminationResultService.validateExamSchedules(new List<Examination__c>{
                new Examination__c(
                    Course__c = course.Id,
                    Course_Subject__c = subject.Id,
                    Academic_Term__c = term.Id,
                    Exam_Date__c = term.End_Date__c.addDays(5),
                    Start_Time__c = Time.newInstance(10, 0, 0, 0),
                    End_Time__c = Time.newInstance(12, 0, 0, 0)
                )
            });
        } catch (CampusException.ValidationException ex) {
            outOfTermDate = true;
        }
        System.assert(outOfTermDate);

        Boolean invalidMarks = false;
        try {
            ExaminationResultService.calculateGrade(110, 100);
        } catch (CampusException.ValidationException ex) {
            invalidMarks = true;
        }
        System.assert(invalidMarks);

        System.assertEquals(8.0, ExaminationResultService.calculateGradePoints('B'));
        System.assertEquals(7.0, ExaminationResultService.calculateGradePoints('C'));
        System.assertEquals(6.0, ExaminationResultService.calculateGradePoints('D'));
        System.assertEquals(0.0, ExaminationResultService.calculateGradePoints('F'));
        Test.stopTest();
    }

    @IsTest
    static void testAdditionalServiceEdgeCasesAndFactoryBulk() {
        Department__c dept = [SELECT Id FROM Department__c LIMIT 1];
        Course__c course = [SELECT Id FROM Course__c LIMIT 1];
        Course_Subject__c subject = [SELECT Id FROM Course_Subject__c LIMIT 1];
        Academic_Term__c term = [SELECT Id, Start_Date__c, End_Date__c FROM Academic_Term__c LIMIT 1];
        Student__c stu = [SELECT Id FROM Student__c LIMIT 1];

        Academic_Term__c cancelledTerm = CampusTestDataFactory.createAcademicTerm(false);
        cancelledTerm.Status__c = CampusConstants.TERM_STATUS_CANCELLED;
        insert cancelledTerm;

        Company__c comp = CampusTestDataFactory.createCompany(true);
        Job_Posting__c job = CampusTestDataFactory.createJobPosting(comp.Id, true);
        Job_Application__c app = CampusTestDataFactory.createJobApplication(stu.Id, job.Id, 8.5, true);

        Test.startTest();
        // ExaminationResultService: missing date/time
        Boolean missingExamFields = false;
        try {
            ExaminationResultService.validateExamSchedules(new List<Examination__c>{
                new Examination__c(Course__c = course.Id, Course_Subject__c = subject.Id)
            });
        } catch (CampusException.ValidationException ex) {
            missingExamFields = true;
        }
        System.assert(missingExamFields);

        // ExaminationResultService: cancelled term
        Boolean cancelledTermErr = false;
        try {
            ExaminationResultService.validateExamSchedules(new List<Examination__c>{
                new Examination__c(
                    Course__c = course.Id,
                    Course_Subject__c = subject.Id,
                    Academic_Term__c = cancelledTerm.Id,
                    Exam_Date__c = cancelledTerm.Start_Date__c,
                    Start_Time__c = Time.newInstance(10, 0, 0, 0),
                    End_Time__c = Time.newInstance(12, 0, 0, 0)
                )
            });
        } catch (CampusException.ValidationException ex) {
            cancelledTermErr = true;
        }
        System.assert(cancelledTermErr);

        // ExaminationResultService: in-batch peer overlap
        Boolean peerExamOverlap = false;
        try {
            ExaminationResultService.validateExamSchedules(new List<Examination__c>{
                new Examination__c(
                    Course__c = course.Id,
                    Course_Subject__c = subject.Id,
                    Academic_Term__c = term.Id,
                    Exam_Date__c = term.Start_Date__c.addDays(2),
                    Start_Time__c = Time.newInstance(10, 0, 0, 0),
                    End_Time__c = Time.newInstance(12, 0, 0, 0),
                    Exam_Status__c = CampusConstants.EXAM_STATUS_SCHEDULED
                ),
                new Examination__c(
                    Course__c = course.Id,
                    Course_Subject__c = subject.Id,
                    Academic_Term__c = term.Id,
                    Exam_Date__c = term.Start_Date__c.addDays(2),
                    Start_Time__c = Time.newInstance(11, 0, 0, 0),
                    End_Time__c = Time.newInstance(13, 0, 0, 0),
                    Exam_Status__c = CampusConstants.EXAM_STATUS_SCHEDULED
                )
            });
        } catch (CampusException.ValidationException ex) {
            peerExamOverlap = true;
        }
        System.assert(peerExamOverlap);

        // PlacementService: missing interview fields
        Boolean missingIvFields = false;
        try {
            PlacementService.validateInterviewSchedules(new List<Interview__c>{
                new Interview__c(Job_Application__c = app.Id)
            });
        } catch (CampusException.ValidationException ex) {
            missingIvFields = true;
        }
        System.assert(missingIvFields);

        // PlacementService: in-batch peer overlap
        Boolean peerIvOverlap = false;
        try {
            PlacementService.validateInterviewSchedules(new List<Interview__c>{
                new Interview__c(
                    Job_Application__c = app.Id,
                    Interview_Date__c = Date.today().addDays(5),
                    Start_Time__c = Time.newInstance(10, 0, 0, 0),
                    End_Time__c = Time.newInstance(11, 0, 0, 0),
                    Interview_Status__c = 'Scheduled'
                ),
                new Interview__c(
                    Job_Application__c = app.Id,
                    Interview_Date__c = Date.today().addDays(5),
                    Start_Time__c = Time.newInstance(10, 30, 0, 0),
                    End_Time__c = Time.newInstance(11, 30, 0, 0),
                    Interview_Status__c = 'Scheduled'
                )
            });
        } catch (CampusException.ValidationException ex) {
            peerIvOverlap = true;
        }
        System.assert(peerIvOverlap);

        // PlacementService: progressApplicationStatus no-op & blank status
        List<Job_Application__c> sameStatus = PlacementService.progressApplicationStatus(
            new Map<Id, String>{ app.Id => CampusConstants.APP_STATUS_APPLIED }
        );
        System.assertEquals(0, sameStatus.size());

        Boolean blankTarget = false;
        try {
            PlacementService.progressApplicationStatus(new Map<Id, String>{ app.Id => '' });
        } catch (CampusException.ValidationException ex) {
            blankTarget = true;
        }
        System.assert(blankTarget);

        // Bulk 200-record factory verification & governor limit check
        List<Student__c> bulkStudents = CampusTestDataFactory.createStudents(200, dept.Id, true);
        System.assertEquals(200, bulkStudents.size(), 'Factory should create 200 students in a single DML');
        System.assert(Limits.getDmlStatements() < Limits.getLimitDmlStatements(), 'DML within governor limits');
        System.assert(Limits.getQueries() < Limits.getLimitQueries(), 'SOQL within governor limits');
        Test.stopTest();
    }

    @IsTest
    static void testAdditionalServiceValidationPaths() {
        Department__c dept = [SELECT Id FROM Department__c LIMIT 1];
        Course__c course = [SELECT Id FROM Course__c LIMIT 1];
        Academic_Term__c term = [SELECT Id FROM Academic_Term__c LIMIT 1];
        List<Student__c> students = [SELECT Id FROM Student__c ORDER BY Name ASC LIMIT 2];
        Student_Fee__c fee = [SELECT Id, Total_Fee__c FROM Student_Fee__c LIMIT 1];

        Test.startTest();
        // StudentEnrollmentService: non-existent student Id returns empty list
        System.assertEquals(
            0,
            StudentEnrollmentService.updateStudentStatus(
                new Set<Id>{ dept.Id },
                CampusConstants.STUDENT_STATUS_ACTIVE
            ).size()
        );

        // StudentEnrollmentService: missing required fields
        Boolean threwMissingEnr = false;
        try {
            StudentEnrollmentService.validateEnrollments(
                new List<Student_Enrollment__c>{ new Student_Enrollment__c() }
            );
        } catch (CampusException.ValidationException ex) {
            threwMissingEnr = true;
        }
        System.assert(threwMissingEnr, 'Expected validation exception for missing enrollment fields');

        // StudentEnrollmentService: inactive student & inactive course
        Student__c inactiveStu = CampusTestDataFactory.createStudent(dept.Id, false);
        inactiveStu.Status__c = 'Inactive';
        inactiveStu.Student_Status__c = 'Inactive';
        insert inactiveStu;

        Boolean threwInactiveStu = false;
        try {
            StudentEnrollmentService.validateEnrollments(new List<Student_Enrollment__c>{
                new Student_Enrollment__c(
                    Student__c = inactiveStu.Id,
                    Course__c = course.Id,
                    Academic_Term__c = term.Id
                )
            });
        } catch (CampusException.ValidationException ex) {
            threwInactiveStu = true;
        }
        System.assert(threwInactiveStu, 'Expected validation exception for inactive student');

        Faculty__c fac = [SELECT Id FROM Faculty__c LIMIT 1];
        Course__c inactiveCourse = CampusTestDataFactory.createCourse(dept.Id, fac.Id, false);
        inactiveCourse.Status__c = 'Inactive';
        insert inactiveCourse;

        Boolean threwInactiveCrs = false;
        try {
            StudentEnrollmentService.validateEnrollments(new List<Student_Enrollment__c>{
                new Student_Enrollment__c(
                    Student__c = students[0].Id,
                    Course__c = inactiveCourse.Id,
                    Academic_Term__c = term.Id
                )
            });
        } catch (CampusException.ValidationException ex) {
            threwInactiveCrs = true;
        }
        System.assert(threwInactiveCrs, 'Expected validation exception for inactive course');

        // FeePaymentService: non-existent Student_Fee__c Id returns empty list
        System.assertEquals(
            0,
            FeePaymentService.applyDiscount(new Map<Id, Decimal>{ dept.Id => 100 }).size()
        );

        // FeePaymentService: discount exceeding gross fee
        Boolean threwExcessDiscount = false;
        try {
            FeePaymentService.applyDiscount(new Map<Id, Decimal>{ fee.Id => 9999999 });
        } catch (CampusException.ValidationException ex) {
            threwExcessDiscount = true;
        }
        System.assert(threwExcessDiscount, 'Expected validation exception for discount > gross');

        // FeePaymentService: missing Student_Fee__c / Student__c in recordPayments
        Boolean threwMissingPayRefs = false;
        try {
            FeePaymentService.recordPayments(new List<Payment__c>{ new Payment__c(Payment_Amount__c = 100) });
        } catch (CampusException.ValidationException ex) {
            threwMissingPayRefs = true;
        }
        System.assert(threwMissingPayRefs, 'Expected validation exception for missing Student/Fee');

        // FeePaymentService: non-positive payment amount
        Boolean threwZeroPay = false;
        try {
            FeePaymentService.recordPayments(new List<Payment__c>{
                new Payment__c(Student_Fee__c = fee.Id, Student__c = students[0].Id, Payment_Amount__c = 0)
            });
        } catch (CampusException.ValidationException ex) {
            threwZeroPay = true;
        }
        System.assert(threwZeroPay, 'Expected validation exception for zero payment amount');
        Test.stopTest();
    }
}
