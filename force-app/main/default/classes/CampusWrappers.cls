/**
 * @description AuraEnabled DTO and Wrapper classes for Smart Campus Management LWC
 *              components and service layers.
 * @author Smart Campus Engineering
 * @group Foundation
 */
public with sharing class CampusWrappers {

    /**
     * @description DTO representing a Student__c record.
     */
    public class StudentWrapper {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String studentId { get; set; }
        @AuraEnabled public String email { get; set; }
        @AuraEnabled public String phoneNumber { get; set; }
        @AuraEnabled public Id departmentId { get; set; }
        @AuraEnabled public String departmentName { get; set; }
        @AuraEnabled public String status { get; set; }
        @AuraEnabled public String gender { get; set; }
        @AuraEnabled public Date admissionDate { get; set; }
        @AuraEnabled public Decimal age { get; set; }

        /**
         * @description Default constructor.
         */
        public StudentWrapper() {
        }

        /**
         * @description Constructs a StudentWrapper from a Student__c SObject.
         * @param student Queried Student__c record.
         */
        public StudentWrapper(Student__c student) {
            if (student == null) {
                return;
            }
            this.id = student.Id;
            this.name = student.Name;
            this.studentId = student.Student_Id__c;
            this.email = student.Email__c;
            this.phoneNumber = student.Phone_Number__c;
            this.departmentId = student.Department__c;
            this.departmentName = student.Department__r != null ? student.Department__r.Name : null;
            this.status = String.isNotBlank(student.Student_Status__c)
                ? student.Student_Status__c
                : student.Status__c;
            this.gender = student.Gender__c;
            this.admissionDate = student.Admission_Date__c;
            this.age = student.Age__c;
        }
    }

    /**
     * @description DTO representing a Faculty__c record.
     */
    public class FacultyWrapper {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String facultyId { get; set; }
        @AuraEnabled public String email { get; set; }
        @AuraEnabled public String phoneNumber { get; set; }
        @AuraEnabled public Id departmentId { get; set; }
        @AuraEnabled public String departmentName { get; set; }
        @AuraEnabled public String designation { get; set; }
        @AuraEnabled public String qualification { get; set; }
        @AuraEnabled public String specialization { get; set; }
        @AuraEnabled public Decimal experienceYears { get; set; }
        @AuraEnabled public String status { get; set; }
        @AuraEnabled public Date joiningDate { get; set; }

        /**
         * @description Default constructor.
         */
        public FacultyWrapper() {
        }

        /**
         * @description Constructs a FacultyWrapper from a Faculty__c SObject.
         * @param faculty Queried Faculty__c record.
         */
        public FacultyWrapper(Faculty__c faculty) {
            if (faculty == null) {
                return;
            }
            this.id = faculty.Id;
            this.name = faculty.Name;
            this.facultyId = faculty.Faculty_ID__c;
            this.email = faculty.Email__c;
            this.phoneNumber = faculty.Phone_Number__c;
            this.departmentId = faculty.Department__c;
            this.departmentName = faculty.Department__r != null ? faculty.Department__r.Name : null;
            this.designation = faculty.Designation__c;
            this.qualification = faculty.Qualification__c;
            this.specialization = faculty.Specialization__c;
            this.experienceYears = faculty.Experience_Years__c;
            this.status = faculty.Status__c;
            this.joiningDate = faculty.Joining_Date__c;
        }
    }

    /**
     * @description DTO representing an Attendance__c record.
     */
    public class AttendanceWrapper {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String attendanceNumber { get; set; }
        @AuraEnabled public Id studentId { get; set; }
        @AuraEnabled public String studentName { get; set; }
        @AuraEnabled public Id classScheduleId { get; set; }
        @AuraEnabled public String classScheduleName { get; set; }
        @AuraEnabled public Id facultyId { get; set; }
        @AuraEnabled public String facultyName { get; set; }
        @AuraEnabled public Date attendanceDate { get; set; }
        @AuraEnabled public String attendanceStatus { get; set; }
        @AuraEnabled public String attendanceMethod { get; set; }
        @AuraEnabled public Datetime checkInTime { get; set; }
        @AuraEnabled public Datetime checkOutTime { get; set; }
        @AuraEnabled public String remarks { get; set; }

        /**
         * @description Default constructor.
         */
        public AttendanceWrapper() {
        }

        /**
         * @description Constructs an AttendanceWrapper from an Attendance__c SObject.
         * @param attendance Queried Attendance__c record.
         */
        public AttendanceWrapper(Attendance__c attendance) {
            if (attendance == null) {
                return;
            }
            this.id = attendance.Id;
            this.name = attendance.Name;
            this.attendanceNumber = attendance.Attendance_Number__c;
            this.studentId = attendance.Student__c;
            this.studentName = attendance.Student__r != null ? attendance.Student__r.Name : null;
            this.classScheduleId = attendance.Class_Schedule__c;
            this.classScheduleName = attendance.Class_Schedule__r != null ? attendance.Class_Schedule__r.Name : null;
            this.facultyId = attendance.Faculty__c;
            this.facultyName = attendance.Faculty__r != null ? attendance.Faculty__r.Name : null;
            this.attendanceDate = attendance.Attendance_Date__c;
            this.attendanceStatus = attendance.Attendance_Status__c;
            this.attendanceMethod = attendance.Attendance_Method__c;
            this.checkInTime = attendance.Check_In_Time__c;
            this.checkOutTime = attendance.Check_Out_Time__c;
            this.remarks = attendance.Remarks__c;
        }
    }

    /**
     * @description DTO representing an Exam_Result__c record.
     */
    public class ExamResultWrapper {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String resultNumber { get; set; }
        @AuraEnabled public Id studentId { get; set; }
        @AuraEnabled public String studentName { get; set; }
        @AuraEnabled public Id examinationId { get; set; }
        @AuraEnabled public String examinationName { get; set; }
        @AuraEnabled public Decimal marksObtained { get; set; }
        @AuraEnabled public Decimal maximumMarks { get; set; }
        @AuraEnabled public Decimal percentage { get; set; }
        @AuraEnabled public String grade { get; set; }
        @AuraEnabled public String resultStatus { get; set; }
        @AuraEnabled public Boolean published { get; set; }
        @AuraEnabled public Date resultDate { get; set; }
        @AuraEnabled public String remarks { get; set; }

        /**
         * @description Default constructor.
         */
        public ExamResultWrapper() {
        }

        /**
         * @description Constructs an ExamResultWrapper from an Exam_Result__c SObject.
         * @param result Queried Exam_Result__c record.
         */
        public ExamResultWrapper(Exam_Result__c result) {
            if (result == null) {
                return;
            }
            this.id = result.Id;
            this.name = result.Name;
            this.resultNumber = result.Result_Number__c;
            this.studentId = result.Student__c;
            this.studentName = result.Student__r != null ? result.Student__r.Name : null;
            this.examinationId = result.Examination__c;
            this.examinationName = result.Examination__r != null ? result.Examination__r.Name : null;
            this.marksObtained = result.Marks_Obtained__c;
            this.maximumMarks = result.Maximum_Marks__c;
            this.percentage = result.Percentage__c;
            this.grade = result.Grade__c;
            this.resultStatus = result.Result_Status__c;
            this.published = result.Published__c;
            this.resultDate = result.Result_Date__c;
            this.remarks = result.Remarks__c;
        }
    }

    /**
     * @description DTO representing a Student_Fee__c record.
     */
    public class StudentFeeWrapper {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String studentFeeNumber { get; set; }
        @AuraEnabled public Id studentId { get; set; }
        @AuraEnabled public String studentName { get; set; }
        @AuraEnabled public Id academicTermId { get; set; }
        @AuraEnabled public String academicTermName { get; set; }
        @AuraEnabled public Id feeStructureId { get; set; }
        @AuraEnabled public String feeStructureName { get; set; }
        @AuraEnabled public Decimal totalFee { get; set; }
        @AuraEnabled public Decimal amountPaid { get; set; }
        @AuraEnabled public Decimal discount { get; set; }
        @AuraEnabled public Decimal lateFee { get; set; }
        @AuraEnabled public Decimal balanceAmount { get; set; }
        @AuraEnabled public Date dueDate { get; set; }
        @AuraEnabled public String paymentStatus { get; set; }

        /**
         * @description Default constructor.
         */
        public StudentFeeWrapper() {
        }

        /**
         * @description Constructs a StudentFeeWrapper from a Student_Fee__c SObject.
         * @param fee Queried Student_Fee__c record.
         */
        public StudentFeeWrapper(Student_Fee__c fee) {
            if (fee == null) {
                return;
            }
            this.id = fee.Id;
            this.name = fee.Name;
            this.studentFeeNumber = fee.Student_Fee_Number__c;
            this.studentId = fee.Student__c;
            this.studentName = fee.Student__r != null ? fee.Student__r.Name : null;
            this.academicTermId = fee.Academic_Term__c;
            this.academicTermName = fee.Academic_Term__r != null ? fee.Academic_Term__r.Name : null;
            this.feeStructureId = fee.Fee_Structure__c;
            this.feeStructureName = fee.Fee_Structure__r != null ? fee.Fee_Structure__r.Name : null;
            this.totalFee = fee.Total_Fee__c;
            this.amountPaid = fee.Amount_Paid__c;
            this.discount = fee.Discount__c;
            this.lateFee = fee.Late_Fee__c;
            this.balanceAmount = fee.Balance_Amount__c;
            this.dueDate = fee.Due_Date__c;
            this.paymentStatus = fee.Payment_Status__c;
        }
    }

    /**
     * @description DTO representing placement activity for Job_Application__c or Job_Posting__c.
     */
    public class PlacementWrapper {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String applicationNumber { get; set; }
        @AuraEnabled public Id studentId { get; set; }
        @AuraEnabled public String studentName { get; set; }
        @AuraEnabled public Id jobPostingId { get; set; }
        @AuraEnabled public String jobTitle { get; set; }
        @AuraEnabled public String companyName { get; set; }
        @AuraEnabled public String applicationStatus { get; set; }
        @AuraEnabled public String appliedThrough { get; set; }
        @AuraEnabled public Date applicationDate { get; set; }
        @AuraEnabled public Decimal cgpa { get; set; }
        @AuraEnabled public String jobStatus { get; set; }
        @AuraEnabled public String jobType { get; set; }
        @AuraEnabled public Decimal vacancies { get; set; }
        @AuraEnabled public Date applicationDeadline { get; set; }

        /**
         * @description Default constructor.
         */
        public PlacementWrapper() {
        }

        /**
         * @description Constructs a PlacementWrapper from a Job_Application__c SObject.
         * @param application Queried Job_Application__c record.
         */
        public PlacementWrapper(Job_Application__c application) {
            if (application == null) {
                return;
            }
            this.id = application.Id;
            this.name = application.Name;
            this.applicationNumber = application.Application_Number__c;
            this.studentId = application.Student__c;
            this.studentName = application.Student__r != null ? application.Student__r.Name : null;
            this.jobPostingId = application.Job_Posting__c;
            if (application.Job_Posting__r != null) {
                this.jobTitle = application.Job_Posting__r.Name;
                this.jobStatus = application.Job_Posting__r.Job_Status__c;
                this.companyName = application.Job_Posting__r.Company__r != null
                    ? application.Job_Posting__r.Company__r.Name
                    : null;
            }
            this.applicationStatus = application.Application_Status__c;
            this.appliedThrough = application.Applied_Through__c;
            this.applicationDate = application.Application_Date__c;
            this.cgpa = application.CGPA__c;
        }

        /**
         * @description Constructs a PlacementWrapper from a Job_Posting__c SObject.
         * @param posting Queried Job_Posting__c record.
         */
        public PlacementWrapper(Job_Posting__c posting) {
            if (posting == null) {
                return;
            }
            this.id = posting.Id;
            this.jobPostingId = posting.Id;
            this.name = posting.Name;
            this.jobTitle = posting.Name;
            this.companyName = posting.Company__r != null ? posting.Company__r.Name : null;
            this.jobStatus = posting.Job_Status__c;
            this.jobType = posting.Job_Type__c;
            this.vacancies = posting.Vacancies__c;
            this.applicationDeadline = posting.Application_Deadline__c;
        }
    }

    /**
     * @description Aggregated KPI metrics for Smart Campus executive and role dashboards.
     */
    public class DashboardKPIs {
        @AuraEnabled public Integer totalStudents { get; set; }
        @AuraEnabled public Integer activeStudents { get; set; }
        @AuraEnabled public Integer totalFaculty { get; set; }
        @AuraEnabled public Integer activeCourses { get; set; }
        @AuraEnabled public Integer openJobPostings { get; set; }
        @AuraEnabled public Integer totalApplications { get; set; }
        @AuraEnabled public Decimal totalFeeBilled { get; set; }
        @AuraEnabled public Decimal totalFeeCollected { get; set; }
        @AuraEnabled public Integer overdueFeeCount { get; set; }
        @AuraEnabled public Decimal averageAttendanceRate { get; set; }
        @AuraEnabled public Integer unreadNotifications { get; set; }

        /**
         * @description Default constructor initializing numeric KPI counters to zero.
         */
        public DashboardKPIs() {
            this.totalStudents = 0;
            this.activeStudents = 0;
            this.totalFaculty = 0;
            this.activeCourses = 0;
            this.openJobPostings = 0;
            this.totalApplications = 0;
            this.totalFeeBilled = 0;
            this.totalFeeCollected = 0;
            this.overdueFeeCount = 0;
            this.averageAttendanceRate = 0;
            this.unreadNotifications = 0;
        }
    }
}
