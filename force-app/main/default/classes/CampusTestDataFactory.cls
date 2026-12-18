/**
 * @description Reusable @IsTest data factory for all Smart Campus Management objects.
 *              Provides single-record and bulk-record builders with sensible defaults
 *              that satisfy all validation rules, triggers, and security checks.
 * @author Smart Campus Engineering
 * @group TestInfrastructure
 */
@IsTest
public class CampusTestDataFactory {

    private static Integer counter = 0;

    private static Integer nextSeq() {
        counter++;
        return counter;
    }

    // -------------------------------------------------------------------------
    // Core Academic Hierarchy
    // -------------------------------------------------------------------------

    public static Department__c createDepartment(Boolean doInsert) {
        Integer seq = nextSeq();
        Department__c dept = new Department__c(
            Name = 'Computer Science ' + seq,
            Department_Code__c = 'DEPT' + seq,
            Department_Email__c = 'dept' + seq + '@smartcampus.edu',
            Department_Phone__c = '9876543210',
            Established_Date__c = Date.today().addYears(-10),
            Status__c = CampusConstants.STATUS_ACTIVE
        );
        if (doInsert) {
            insert dept;
        }
        return dept;
    }

    public static Faculty__c createFaculty(Id departmentId, Boolean doInsert) {
        Integer seq = nextSeq();
        Faculty__c fac = new Faculty__c(
            Name = 'Dr. Faculty ' + seq,
            Department__c = departmentId,
            Designation__c = CampusConstants.DESIGNATION_PROFESSOR,
            Email__c = 'faculty' + seq + '@smartcampus.edu',
            Experience_Years__c = 10,
            Faculty_ID__c = 'FAC' + String.valueOf(1000 + seq),
            Date_of_Birth__c = Date.today().addYears(-38),
            Joining_Date__c = Date.today().addYears(-4),
            Phone_Number__c = '9876543211',
            Qualification__c = 'PhD Computer Science',
            Specialization__c = 'Distributed Systems',
            Status__c = CampusConstants.FACULTY_STATUS_ACTIVE
        );
        if (doInsert) {
            insert fac;
        }
        return fac;
    }

    public static Course__c createCourse(Id departmentId, Id coordinatorId, Boolean doInsert) {
        Integer seq = nextSeq();
        Course__c course = new Course__c(
            Name = 'B.Tech Computer Science ' + seq,
            Course_Code__c = 'CRS' + String.valueOf(100 + seq),
            Course_Coordinator__c = coordinatorId,
            Department__c = departmentId,
            Description__c = 'Undergraduate degree program.',
            Course_Duration__c = 4,
            Course_Fee__c = 50000,
            Total_Seats__c = 250,
            Course_Level__c = CampusConstants.COURSE_LEVEL_UG,
            Course_Type__c = CampusConstants.COURSE_LEVEL_UG,
            Eligibility_Criteria__c = '10+2 with Mathematics and Physics',
            Status__c = CampusConstants.STATUS_ACTIVE
        );
        if (doInsert) {
            insert course;
        }
        return course;
    }

    public static Academic_Term__c createAcademicTerm(Boolean doInsert) {
        Integer seq = nextSeq();
        Academic_Term__c term = new Academic_Term__c(
            Name = 'Fall Term ' + seq,
            Academic_Year__c = '2026-2027',
            Semester__c = 'Semester 1',
            Status__c = CampusConstants.TERM_STATUS_UPCOMING,
            Start_Date__c = Date.today().addDays(10),
            End_Date__c = Date.today().addDays(180),
            Registration_Start_Date__c = Date.today(),
            Registration_End_Date__c = Date.today().addDays(5),
            Description__c = 'Academic term ' + seq
        );
        if (doInsert) {
            insert term;
        }
        return term;
    }

    public static Course_Subject__c createCourseSubject(Id courseId, Id facultyId, Boolean doInsert) {
        Integer seq = nextSeq();
        Course_Subject__c subject = new Course_Subject__c(
            Name = 'Data Structures ' + seq,
            Course__c = courseId,
            Faculty__c = facultyId,
            Subject_Name__c = 'Data Structures ' + seq,
            Subject_Code__c = 'SUB' + String.valueOf(100 + seq),
            Subject_Type__c = 'Core',
            Credits__c = 4,
            Semester_Number__c = 1,
            Maximum_Marks__c = 100,
            Passing_Marks__c = 40,
            Description__c = 'Core algorithms and data structures.',
            Status__c = CampusConstants.STATUS_ACTIVE
        );
        if (doInsert) {
            insert subject;
        }
        return subject;
    }

    public static Class_Schedule__c createClassSchedule(
        Id subjectId,
        Id facultyId,
        Id termId,
        Boolean doInsert
    ) {
        Integer seq = nextSeq();
        Class_Schedule__c schedule = new Class_Schedule__c(
            Name = 'SCH-' + seq,
            Course_Subject__c = subjectId,
            Faculty__c = facultyId,
            Academic_Term__c = termId,
            Class_Date__c = Date.today(),
            Day_of_Week__c = 'Monday',
            Start_Time__c = Time.newInstance(9, 0, 0, 0),
            End_Time__c = Time.newInstance(10, 0, 0, 0),
            Building__c = 'Engineering Block',
            Classroom__c = 'Room ' + seq,
            Schedule_Status__c = CampusConstants.SCHEDULE_STATUS_SCHEDULED
        );
        if (doInsert) {
            insert schedule;
        }
        return schedule;
    }

    // -------------------------------------------------------------------------
    // Students, Enrollments & Attendance
    // -------------------------------------------------------------------------

    public static Student__c createStudent(Id departmentId, Boolean doInsert) {
        List<Student__c> results = createStudents(1, departmentId, doInsert);
        return results[0];
    }

    public static List<Student__c> createStudents(Integer count, Id departmentId, Boolean doInsert) {
        List<Student__c> students = new List<Student__c>();
        for (Integer i = 0; i < count; i++) {
            Integer seq = nextSeq();
            students.add(new Student__c(
                Name = 'Test Student ' + seq,
                Department__c = departmentId,
                Student_Id__c = 'STU' + String.valueOf(10000 + seq),
                Email__c = 'student' + seq + '@smartcampus.edu',
                Phone_Number__c = '987650' + String.valueOf(1000 + Math.mod(seq, 9000)),
                Status__c = CampusConstants.STUDENT_STATUS_ACTIVE,
                Student_Status__c = CampusConstants.STUDENT_STATUS_ACTIVE,
                Gender__c = CampusConstants.GENDER_FEMALE,
                Blood_Group__c = 'O+',
                Guardian_Name__c = 'Guardian ' + seq,
                Guardian_Email__c = 'guardian' + seq + '@smartcampus.edu',
                Guardian_Phone__c = '9876543200',
                Admission_Date__c = Date.today().addMonths(-6),
                DOB__c = Date.today().addYears(-20)
            ));
        }
        if (doInsert && !students.isEmpty()) {
            insert students;
        }
        return students;
    }

    public static Student_Enrollment__c createEnrollment(
        Id studentId,
        Id courseId,
        Id termId,
        Boolean doInsert
    ) {
        Integer seq = nextSeq();
        Student_Enrollment__c enrollment = new Student_Enrollment__c(
            Student__c = studentId,
            Course__c = courseId,
            Academic_Term__c = termId,
            Enrollment_Date__c = Date.today().addDays(10),
            Registration_Number__c = 'REG2026' + seq,
            Enrollment_Status__c = CampusConstants.ENROLLMENT_STATUS_CONFIRMED,
            Enrollment_Type__c = CampusConstants.ENROLLMENT_TYPE_REGULAR,
            Total_Fee__c = 50000
        );
        if (doInsert) {
            insert enrollment;
        }
        return enrollment;
    }

    public static Attendance__c createAttendance(
        Id studentId,
        Id scheduleId,
        Id facultyId,
        String status,
        Boolean doInsert
    ) {
        Attendance__c att = new Attendance__c(
            Student__c = studentId,
            Class_Schedule__c = scheduleId,
            Faculty__c = facultyId,
            Attendance_Date__c = Date.today(),
            Attendance_Status__c = String.isNotBlank(status) ? status : CampusConstants.ATTENDANCE_PRESENT,
            Attendance_Method__c = CampusConstants.ATTENDANCE_METHOD_MANUAL,
            Check_In_Time__c = Datetime.now()
        );
        if (doInsert) {
            insert att;
        }
        return att;
    }

    // -------------------------------------------------------------------------
    // Examinations & Results
    // -------------------------------------------------------------------------

    public static Examination__c createExamination(
        Id courseId,
        Id subjectId,
        Id termId,
        Boolean doInsert
    ) {
        Integer seq = nextSeq();
        Examination__c exam = new Examination__c(
            Name = 'Midterm Exam ' + seq,
            Course__c = courseId,
            Course_Subject__c = subjectId,
            Academic_Term__c = termId,
            Exam_Type__c = 'Mid Examination',
            Exam_Date__c = Date.today().addDays(15),
            Start_Time__c = Time.newInstance(10, 0, 0, 0),
            End_Time__c = Time.newInstance(12, 0, 0, 0),
            Maximum_Marks__c = 100,
            Passing_Marks__c = 40,
            Examination_Venue__c = 'Exam Hall ' + seq,
            Exam_Status__c = CampusConstants.EXAM_STATUS_SCHEDULED
        );
        if (doInsert) {
            insert exam;
        }
        return exam;
    }

    public static Exam_Result__c createExamResult(
        Id studentId,
        Id examId,
        Decimal marksObtained,
        Boolean doInsert
    ) {
        Exam_Result__c result = new Exam_Result__c(
            Student__c = studentId,
            Examination__c = examId,
            Marks_Obtained__c = marksObtained,
            Maximum_Marks__c = 100,
            Result_Date__c = Date.today(),
            Published__c = true
        );
        if (doInsert) {
            insert result;
        }
        return result;
    }

    // -------------------------------------------------------------------------
    // Fees & Payments
    // -------------------------------------------------------------------------

    public static Fee_Structure__c createFeeStructure(Id courseId, Id termId, Boolean doInsert) {
        Integer seq = nextSeq();
        Fee_Structure__c fs = new Fee_Structure__c(
            Name = 'Tuition Fee ' + seq,
            Course__c = courseId,
            Academic_Term__c = termId,
            Fee_Category__c = 'Tuition Fee',
            Fee_Amount__c = 50000,
            Late_Fee__c = 0,
            Due_Date__c = Date.today().addDays(30),
            Mandatory__c = true,
            Status__c = CampusConstants.STATUS_ACTIVE
        );
        if (doInsert) {
            insert fs;
        }
        return fs;
    }

    public static Student_Fee__c createStudentFee(
        Id studentId,
        Id termId,
        Id feeStructureId,
        Boolean doInsert
    ) {
        Integer seq = nextSeq();
        Student_Fee__c sf = new Student_Fee__c(
            Name = 'Student Fee ' + seq,
            Student__c = studentId,
            Academic_Term__c = termId,
            Fee_Structure__c = feeStructureId,
            Total_Fee__c = 50000,
            Amount_Paid__c = 0,
            Discount__c = 0,
            Late_Fee__c = 0,
            Due_Date__c = Date.today().addDays(15),
            Payment_Status__c = CampusConstants.FEE_STATUS_PENDING
        );
        if (doInsert) {
            insert sf;
        }
        return sf;
    }

    public static Payment__c createPayment(
        Id studentId,
        Id studentFeeId,
        Decimal amount,
        String status,
        Boolean doInsert
    ) {
        Integer seq = nextSeq();
        Payment__c pmt = new Payment__c(
            Student__c = studentId,
            Student_Fee__c = studentFeeId,
            Payment_Amount__c = amount,
            Payment_Date__c = Date.today(),
            Payment_Method__c = CampusConstants.PAYMENT_METHOD_UPI,
            Payment_Status__c = String.isNotBlank(status) ? status : CampusConstants.PAYMENT_STATUS_SUCCESSFUL,
            Transaction_ID__c = 'TXN-' + seq,
            Payment_Reference__c = 'REF-' + seq
        );
        if (doInsert) {
            insert pmt;
        }
        return pmt;
    }

    // -------------------------------------------------------------------------
    // Placements
    // -------------------------------------------------------------------------

    public static Company__c createCompany(Boolean doInsert) {
        Integer seq = nextSeq();
        Company__c comp = new Company__c(
            Name = 'TechNova Corp ' + seq,
            Company_Code__c = 'CMP' + String.valueOf(100 + seq),
            Email__c = 'hr' + seq + '@technova.example.com',
            Phone_Number__c = '9876543210',
            Website__c = 'https://technova.example.com',
            Industry__c = 'Information Technology',
            Company_Size__c = 'Medium',
            Partnership_Status__c = CampusConstants.PARTNERSHIP_ACTIVE,
            HR_Contact_Name__c = 'HR Lead ' + seq,
            HR_Contact_Email__c = 'lead' + seq + '@technova.example.com',
            HR_Contact_Phone__c = '9876543211'
        );
        if (doInsert) {
            insert comp;
        }
        return comp;
    }

    public static Job_Posting__c createJobPosting(Id companyId, Boolean doInsert) {
        Integer seq = nextSeq();
        Job_Posting__c job = new Job_Posting__c(
            Name = 'Software Engineer ' + seq,
            Company__c = companyId,
            Job_Status__c = CampusConstants.JOB_STATUS_OPEN,
            Job_Type__c = 'Full-Time',
            Employment_Type__c = 'On-Campus',
            Job_Description__c = 'Campus placement engineering role.',
            Location__c = 'Bengaluru',
            Minimum_Salary__c = 800000,
            Maximum_Salary__c = 1200000,
            Minimum_CGPA__c = 7.5,
            Passing_Year__c = 2026,
            Vacancies__c = 5,
            Application_Deadline__c = Date.today().addDays(20)
        );
        if (doInsert) {
            insert job;
        }
        return job;
    }

    public static Job_Application__c createJobApplication(
        Id studentId,
        Id jobPostingId,
        Decimal cgpa,
        Boolean doInsert
    ) {
        Job_Application__c app = new Job_Application__c(
            Student__c = studentId,
            Job_Posting__c = jobPostingId,
            Application_Status__c = CampusConstants.APP_STATUS_APPLIED,
            Applied_Through__c = 'Campus Placement',
            Application_Date__c = Date.today(),
            Status_Date__c = Date.today(),
            CGPA__c = cgpa,
            Graduation_Year__c = 2026,
            Resume_URL__c = 'https://resumes.example.com/candidate.pdf'
        );
        if (doInsert) {
            insert app;
        }
        return app;
    }

    public static Interview__c createInterview(Id jobApplicationId, Boolean doInsert) {
        Integer seq = nextSeq();
        Interview__c iv = new Interview__c(
            Job_Application__c = jobApplicationId,
            Interview_Round__c = 'Technical',
            Interview_Mode__c = 'Online',
            Interview_Location__c = 'https://meet.smartcampus.edu/room-' + seq,
            Interview_Date__c = Date.today().addDays(3),
            Start_Time__c = Time.newInstance(10, 0, 0, 0),
            End_Time__c = Time.newInstance(11, 0, 0, 0),
            Interview_Status__c = 'Scheduled',
            Interviewer_Name__c = 'Panel Lead ' + seq,
            Interviewer_Email__c = 'panel' + seq + '@smartcampus.edu'
        );
        if (doInsert) {
            insert iv;
        }
        return iv;
    }

    // -------------------------------------------------------------------------
    // Communications
    // -------------------------------------------------------------------------

    public static Campus_Announcement__c createAnnouncement(Boolean doInsert) {
        Integer seq = nextSeq();
        Campus_Announcement__c ann = new Campus_Announcement__c(
            Name = 'Campus Notice ' + seq,
            Announcement_Type__c = 'Academic',
            Priority__c = 'High',
            Status__c = 'Published',
            Target_Audience__c = 'All',
            Publish_Date__c = Date.today(),
            Expiry_Date__c = Date.today().addDays(30),
            Featured_Announcement__c = true,
            Description__c = 'Important campus announcement ' + seq
        );
        if (doInsert) {
            insert ann;
        }
        return ann;
    }

    public static Notification__c createNotification(Id studentId, Boolean doInsert) {
        Integer seq = nextSeq();
        Notification__c notif = new Notification__c(
            Name = 'Notice ' + seq,
            Student__c = studentId,
            Notification_Title__c = 'Campus Update ' + seq,
            Message__c = 'Semester update message.',
            Channel__c = CampusConstants.NOTIFICATION_CHANNEL_IN_APP,
            Notification_Type__c = CampusConstants.NOTIFICATION_TYPE_GENERAL,
            Priority__c = CampusConstants.NOTIFICATION_PRIORITY_NORMAL,
            Status__c = CampusConstants.NOTIFICATION_STATUS_SENT,
            Sent_Date__c = Datetime.now().addMinutes(-5)
        );
        if (doInsert) {
            insert notif;
        }
        return notif;
    }
}
