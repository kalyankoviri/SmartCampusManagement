/**
 * @description Lightning Web Component controller for Smart Campus Management portals.
 *              Exposes cacheable read endpoints and DML actions backed by Phase 4/5 services,
 *              CampusSelector, CampusSecurityUtil, and CampusLogger.
 * @author Smart Campus Engineering
 * @group Controllers
 */
public with sharing class CampusPortalController {

    /**
     * @description Wrapper for department-level chart statistics on the executive dashboard.
     */
    public class DepartmentStatWrapper {
        @AuraEnabled public Id departmentId { get; set; }
        @AuraEnabled public String departmentName { get; set; }
        @AuraEnabled public String departmentCode { get; set; }
        @AuraEnabled public Integer studentCount { get; set; }
        @AuraEnabled public Integer courseCount { get; set; }
    }

    /**
     * @description Wrapper for global SOSL search results.
     */
    public class SearchResultWrapper {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String title { get; set; }
        @AuraEnabled public String subtitle { get; set; }
        @AuraEnabled public String objectApiName { get; set; }
        @AuraEnabled public String objectLabel { get; set; }
        @AuraEnabled public String status { get; set; }
    }

    /**
     * @description Wrapper for Student_Enrollment__c rows in Student Portal.
     */
    public class EnrollmentWrapper {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String courseName { get; set; }
        @AuraEnabled public String termName { get; set; }
        @AuraEnabled public String status { get; set; }
        @AuraEnabled public Date enrollmentDate { get; set; }
        @AuraEnabled public Decimal totalFee { get; set; }
    }

    /**
     * @description Wrapper for Notification__c rows in Student Portal.
     */
    public class NotificationWrapper {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String title { get; set; }
        @AuraEnabled public String message { get; set; }
        @AuraEnabled public String notificationType { get; set; }
        @AuraEnabled public String priority { get; set; }
        @AuraEnabled public String status { get; set; }
        @AuraEnabled public Datetime sentDate { get; set; }
        @AuraEnabled public Boolean isUnread { get; set; }
    }

    /**
     * @description Composite DTO for the Student Portal view.
     */
    public class StudentPortalData {
        @AuraEnabled public CampusWrappers.StudentWrapper student { get; set; }
        @AuraEnabled public List<EnrollmentWrapper> enrollments { get; set; }
        @AuraEnabled public Decimal attendancePercentage { get; set; }
        @AuraEnabled public List<CampusWrappers.AttendanceWrapper> attendanceRecords { get; set; }
        @AuraEnabled public List<CampusWrappers.ExamResultWrapper> examResults { get; set; }
        @AuraEnabled public List<CampusWrappers.StudentFeeWrapper> fees { get; set; }
        @AuraEnabled public List<NotificationWrapper> notifications { get; set; }
    }

    /**
     * @description Wrapper for Course_Subject__c rows in Faculty Portal.
     */
    public class SubjectWrapper {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String subjectCode { get; set; }
        @AuraEnabled public String courseName { get; set; }
        @AuraEnabled public Decimal credits { get; set; }
        @AuraEnabled public Decimal semesterNumber { get; set; }
        @AuraEnabled public String subjectType { get; set; }
    }

    /**
     * @description Wrapper for Class_Schedule__c rows in Faculty Portal and Attendance Screen.
     */
    public class ScheduleWrapper {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String subjectName { get; set; }
        @AuraEnabled public Id facultyId { get; set; }
        @AuraEnabled public String facultyName { get; set; }
        @AuraEnabled public String dayOfWeek { get; set; }
        @AuraEnabled public Date classDate { get; set; }
        @AuraEnabled public String classroom { get; set; }
        @AuraEnabled public String building { get; set; }
        @AuraEnabled public String status { get; set; }
        @AuraEnabled public String label { get; set; }
    }

    /**
     * @description Composite DTO for the Faculty Portal view.
     */
    public class FacultyPortalData {
        @AuraEnabled public CampusWrappers.FacultyWrapper faculty { get; set; }
        @AuraEnabled public List<SubjectWrapper> subjects { get; set; }
        @AuraEnabled public List<ScheduleWrapper> schedules { get; set; }
    }

    /**
     * @description Input DTO for bulk attendance submission from LWC.
     */
    public class AttendanceInput {
        @AuraEnabled public Id studentId { get; set; }
        @AuraEnabled public String status { get; set; }
        @AuraEnabled public String remarks { get; set; }
    }

    /**
     * @description Wrapper for Interview__c rows in Placement Portal.
     */
    public class InterviewWrapper {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String studentName { get; set; }
        @AuraEnabled public String jobTitle { get; set; }
        @AuraEnabled public String interviewRound { get; set; }
        @AuraEnabled public String interviewMode { get; set; }
        @AuraEnabled public Date interviewDate { get; set; }
        @AuraEnabled public String interviewStatus { get; set; }
        @AuraEnabled public String result { get; set; }
        @AuraEnabled public String interviewerName { get; set; }
    }

    /**
     * @description Composite DTO for Placement Portal view.
     */
    public class PlacementPortalData {
        @AuraEnabled public List<CampusWrappers.PlacementWrapper> openJobs { get; set; }
        @AuraEnabled public List<CampusWrappers.PlacementWrapper> applications { get; set; }
        @AuraEnabled public List<InterviewWrapper> interviews { get; set; }
    }

    /**
     * @description Returns aggregated KPI metrics for the Executive Campus Dashboard.
     * @return CampusWrappers.DashboardKPIs populated with live counts and totals.
     */
    @AuraEnabled(cacheable=true)
    public static CampusWrappers.DashboardKPIs getDashboardKPIs() {
        try {
            CampusWrappers.DashboardKPIs kpis = new CampusWrappers.DashboardKPIs();

            kpis.totalStudents = [SELECT COUNT() FROM Student__c WITH USER_MODE];
            kpis.activeStudents = [
                SELECT COUNT() FROM Student__c
                WHERE Status__c = :CampusConstants.STUDENT_STATUS_ACTIVE
                WITH USER_MODE
            ];
            kpis.totalFaculty = [
                SELECT COUNT() FROM Faculty__c
                WHERE Status__c = :CampusConstants.FACULTY_STATUS_ACTIVE
                WITH USER_MODE
            ];
            kpis.activeCourses = [
                SELECT COUNT() FROM Course__c
                WHERE Status__c = :CampusConstants.STATUS_ACTIVE
                WITH USER_MODE
            ];
            kpis.openJobPostings = [
                SELECT COUNT() FROM Job_Posting__c
                WHERE Job_Status__c = :CampusConstants.JOB_STATUS_OPEN
                WITH USER_MODE
            ];
            kpis.totalApplications = [SELECT COUNT() FROM Job_Application__c WITH USER_MODE];
            kpis.overdueFeeCount = [
                SELECT COUNT() FROM Student_Fee__c
                WHERE Payment_Status__c = :CampusConstants.FEE_STATUS_OVERDUE
                WITH USER_MODE
            ];
            kpis.unreadNotifications = [
                SELECT COUNT() FROM Notification__c
                WHERE Status__c != :CampusConstants.NOTIFICATION_STATUS_READ
                WITH USER_MODE
            ];

            AggregateResult[] feeAgg = [
                SELECT SUM(Total_Fee__c) billed, SUM(Amount_Paid__c) collected
                FROM Student_Fee__c
                WITH USER_MODE
            ];
            if (!feeAgg.isEmpty()) {
                Decimal billed = (Decimal) feeAgg[0].get('billed');
                Decimal collected = (Decimal) feeAgg[0].get('collected');
                kpis.totalFeeBilled = billed != null ? billed : 0;
                kpis.totalFeeCollected = collected != null ? collected : 0;
            }

            Integer totalAtt = [
                SELECT COUNT() FROM Attendance__c
                WHERE Attendance_Status__c != :CampusConstants.ATTENDANCE_EXCUSED
                WITH USER_MODE
            ];
            if (totalAtt > 0) {
                Integer presentAtt = [
                    SELECT COUNT() FROM Attendance__c
                    WHERE Attendance_Status__c IN (
                        :CampusConstants.ATTENDANCE_PRESENT,
                        :CampusConstants.ATTENDANCE_LATE
                    )
                    WITH USER_MODE
                ];
                kpis.averageAttendanceRate = ((Decimal.valueOf(presentAtt) / Decimal.valueOf(totalAtt)) * 100)
                    .setScale(1, RoundingMode.HALF_UP);
            }

            return kpis;
        } catch (Exception ex) {
            throw buildAuraException('CampusPortalController.getDashboardKPIs', ex);
        }
    }

    /**
     * @description Returns department-level student and course counts for dashboard bar charts.
     * @return List of DepartmentStatWrapper sorted by student count descending.
     */
    @AuraEnabled(cacheable=true)
    public static List<DepartmentStatWrapper> getDepartmentStats() {
        try {
            List<Department__c> departments = CampusSelector.getActiveDepartments();
            Map<Id, Integer> courseCounts = new Map<Id, Integer>();
            for (AggregateResult ar : [
                SELECT Department__c deptId, COUNT(Id) cnt
                FROM Course__c
                WHERE Department__c != null
                  AND Status__c = :CampusConstants.STATUS_ACTIVE
                WITH USER_MODE
                GROUP BY Department__c
            ]) {
                courseCounts.put((Id) ar.get('deptId'), (Integer) ar.get('cnt'));
            }

            Map<Id, Integer> studentCounts = new Map<Id, Integer>();
            for (AggregateResult ar : [
                SELECT Department__c deptId, COUNT(Id) cnt
                FROM Student__c
                WHERE Department__c != null
                WITH USER_MODE
                GROUP BY Department__c
            ]) {
                studentCounts.put((Id) ar.get('deptId'), (Integer) ar.get('cnt'));
            }

            List<DepartmentStatWrapper> stats = new List<DepartmentStatWrapper>();
            for (Department__c dept : departments) {
                DepartmentStatWrapper w = new DepartmentStatWrapper();
                w.departmentId = dept.Id;
                w.departmentName = dept.Name;
                w.departmentCode = dept.Department_Code__c;
                w.studentCount = studentCounts.containsKey(dept.Id)
                    ? studentCounts.get(dept.Id)
                    : (dept.Student_Count__c != null ? dept.Student_Count__c.intValue() : 0);
                w.courseCount = courseCounts.containsKey(dept.Id) ? courseCounts.get(dept.Id) : 0;
                stats.add(w);
            }
            return stats;
        } catch (Exception ex) {
            throw buildAuraException('CampusPortalController.getDepartmentStats', ex);
        }
    }

    /**
     * @description Returns published campus announcements for the dashboard.
     * @param limitCount Maximum records to return.
     * @return List of Campus_Announcement__c records.
     */
    @AuraEnabled(cacheable=true)
    public static List<Campus_Announcement__c> getPublishedAnnouncements(Integer limitCount) {
        try {
            return CampusSelector.getPublishedAnnouncements(limitCount);
        } catch (Exception ex) {
            throw buildAuraException('CampusPortalController.getPublishedAnnouncements', ex);
        }
    }

    /**
     * @description Executes a SOSL global search across Student, Faculty, Course, Company, and Job Posting.
     * @param searchTerm Minimum 2-character search query.
     * @return Flattened list of SearchResultWrapper DTOs.
     */
    @AuraEnabled(cacheable=true)
    public static List<SearchResultWrapper> globalSearch(String searchTerm) {
        try {
            List<SearchResultWrapper> results = new List<SearchResultWrapper>();
            if (String.isBlank(searchTerm) || searchTerm.trim().length() < 2) {
                return results;
            }
            List<List<SObject>> searchLists = CampusSelector.globalSearch(searchTerm, 25);
            for (List<SObject> sobjectList : searchLists) {
                for (SObject record : sobjectList) {
                    SearchResultWrapper item = new SearchResultWrapper();
                    item.id = record.Id;
                    if (record instanceof Student__c) {
                        Student__c s = (Student__c) record;
                        item.title = s.Name;
                        item.subtitle = s.Student_Id__c + (String.isNotBlank(s.Email__c) ? ' • ' + s.Email__c : '');
                        item.objectApiName = 'Student__c';
                        item.objectLabel = 'Student';
                        item.status = s.Status__c;
                    } else if (record instanceof Faculty__c) {
                        Faculty__c f = (Faculty__c) record;
                        item.title = f.Name;
                        item.subtitle = f.Faculty_ID__c + (String.isNotBlank(f.Designation__c) ? ' • ' + f.Designation__c : '');
                        item.objectApiName = 'Faculty__c';
                        item.objectLabel = 'Faculty';
                        item.status = f.Designation__c;
                    } else if (record instanceof Course__c) {
                        Course__c c = (Course__c) record;
                        item.title = c.Name;
                        item.subtitle = c.Course_Code__c + (String.isNotBlank(c.Course_Level__c) ? ' • ' + c.Course_Level__c : '');
                        item.objectApiName = 'Course__c';
                        item.objectLabel = 'Course';
                        item.status = c.Status__c;
                    } else if (record instanceof Company__c) {
                        Company__c co = (Company__c) record;
                        item.title = co.Name;
                        item.subtitle = co.Company_Code__c + (String.isNotBlank(co.Industry__c) ? ' • ' + co.Industry__c : '');
                        item.objectApiName = 'Company__c';
                        item.objectLabel = 'Company';
                        item.status = co.Partnership_Status__c;
                    } else if (record instanceof Job_Posting__c) {
                        Job_Posting__c jp = (Job_Posting__c) record;
                        item.title = jp.Name;
                        item.subtitle = jp.Job_Type__c + (String.isNotBlank(jp.Location__c) ? ' • ' + jp.Location__c : '');
                        item.objectApiName = 'Job_Posting__c';
                        item.objectLabel = 'Job Posting';
                        item.status = jp.Job_Status__c;
                    }
                    results.add(item);
                }
            }
            return results;
        } catch (Exception ex) {
            throw buildAuraException('CampusPortalController.globalSearch', ex);
        }
    }

    /**
     * @description Lists students optionally filtered by Department__c.
     * @param departmentId Optional Department__c Id.
     * @param limitCount Maximum rows to return.
     * @return List of CampusWrappers.StudentWrapper DTOs.
     */
    @AuraEnabled(cacheable=true)
    public static List<CampusWrappers.StudentWrapper> getStudents(Id departmentId, Integer limitCount) {
        try {
            if (departmentId != null) {
                return StudentEnrollmentService.getStudentsByDepartment(departmentId, limitCount);
            }
            Integer effectiveLimit = (limitCount != null && limitCount > 0)
                ? Math.min(limitCount, CampusConstants.DEFAULT_QUERY_LIMIT)
                : CampusConstants.DEFAULT_QUERY_LIMIT;
            List<CampusWrappers.StudentWrapper> wrappers = new List<CampusWrappers.StudentWrapper>();
            for (Student__c stu : [
                SELECT Id, Name, Student_Id__c, Email__c, Phone_Number__c,
                       Department__c, Department__r.Name, Status__c, Student_Status__c,
                       Gender__c, Admission_Date__c, Age__c
                FROM Student__c
                WITH USER_MODE
                ORDER BY Name ASC
                LIMIT :effectiveLimit
            ]) {
                wrappers.add(new CampusWrappers.StudentWrapper(stu));
            }
            return wrappers;
        } catch (Exception ex) {
            throw buildAuraException('CampusPortalController.getStudents', ex);
        }
    }

    /**
     * @description Loads complete portal data for a selected Student__c record.
     * @param studentId Target Student__c Id.
     * @return StudentPortalData composite DTO.
     */
    @AuraEnabled(cacheable=true)
    public static StudentPortalData getStudentPortalData(Id studentId) {
        try {
            if (studentId == null) {
                throw new CampusException.ValidationException('Student Id is required.');
            }
            Set<Id> studentIds = new Set<Id>{ studentId };
            List<Student__c> students = CampusSelector.getStudentsByIds(studentIds);
            if (students.isEmpty()) {
                throw new CampusException.ValidationException('Student record not found.');
            }

            StudentPortalData data = new StudentPortalData();
            data.student = new CampusWrappers.StudentWrapper(students[0]);

            data.enrollments = new List<EnrollmentWrapper>();
            for (Student_Enrollment__c enr : [
                SELECT Id, Name, Course__r.Name, Academic_Term__r.Name,
                       Enrollment_Status__c, Enrollment_Date__c, Total_Fee__c
                FROM Student_Enrollment__c
                WHERE Student__c = :studentId
                WITH USER_MODE
                ORDER BY Enrollment_Date__c DESC
            ]) {
                EnrollmentWrapper ew = new EnrollmentWrapper();
                ew.id = enr.Id;
                ew.name = enr.Name;
                ew.courseName = enr.Course__r != null ? enr.Course__r.Name : null;
                ew.termName = enr.Academic_Term__r != null ? enr.Academic_Term__r.Name : null;
                ew.status = enr.Enrollment_Status__c;
                ew.enrollmentDate = enr.Enrollment_Date__c;
                ew.totalFee = enr.Total_Fee__c;
                data.enrollments.add(ew);
            }

            Map<Id, Decimal> pctMap = AttendanceService.calculateAttendancePercentages(studentIds, null, null);
            data.attendancePercentage = pctMap.containsKey(studentId) ? pctMap.get(studentId) : 0;
            data.attendanceRecords = AttendanceService.getStudentAttendance(studentIds, null, null);
            data.examResults = ExaminationResultService.getStudentResults(studentIds, false);
            data.fees = FeePaymentService.getStudentFees(studentIds, null);

            data.notifications = new List<NotificationWrapper>();
            for (Notification__c n : [
                SELECT Id, Notification_Title__c, Message__c, Notification_Type__c,
                       Priority__c, Status__c, Sent_Date__c
                FROM Notification__c
                WHERE Student__c = :studentId
                WITH USER_MODE
                ORDER BY Sent_Date__c DESC
                LIMIT 50
            ]) {
                NotificationWrapper nw = new NotificationWrapper();
                nw.id = n.Id;
                nw.title = n.Notification_Title__c;
                nw.message = n.Message__c;
                nw.notificationType = n.Notification_Type__c;
                nw.priority = n.Priority__c;
                nw.status = n.Status__c;
                nw.sentDate = n.Sent_Date__c;
                nw.isUnread = n.Status__c != CampusConstants.NOTIFICATION_STATUS_READ;
                data.notifications.add(nw);
            }

            return data;
        } catch (Exception ex) {
            throw buildAuraException('CampusPortalController.getStudentPortalData', ex);
        }
    }

    /**
     * @description Marks a Notification__c record as Read.
     * @param notificationId Target Notification__c Id.
     */
    @AuraEnabled
    public static void markNotificationRead(Id notificationId) {
        try {
            if (notificationId == null) {
                throw new CampusException.ValidationException('Notification Id is required.');
            }
            List<Notification__c> toUpdate = new List<Notification__c>{
                new Notification__c(
                    Id = notificationId,
                    Status__c = CampusConstants.NOTIFICATION_STATUS_READ,
                    Read_Date__c = Datetime.now()
                )
            };
            List<SObject> sanitized = CampusSecurityUtil.enforceUpdatable(toUpdate);
            update sanitized;
        } catch (Exception ex) {
            throw buildAuraException('CampusPortalController.markNotificationRead', ex);
        }
    }

    /**
     * @description Lists active and inactive Faculty__c records.
     * @return List of CampusWrappers.FacultyWrapper DTOs.
     */
    @AuraEnabled(cacheable=true)
    public static List<CampusWrappers.FacultyWrapper> getFacultyList() {
        try {
            List<CampusWrappers.FacultyWrapper> wrappers = new List<CampusWrappers.FacultyWrapper>();
            for (Faculty__c fac : [
                SELECT Id, Name, Faculty_ID__c, Email__c, Phone_Number__c,
                       Department__c, Department__r.Name, Designation__c,
                       Qualification__c, Specialization__c, Experience_Years__c,
                       Status__c, Joining_Date__c
                FROM Faculty__c
                WITH USER_MODE
                ORDER BY Name ASC
                LIMIT :CampusConstants.DEFAULT_QUERY_LIMIT
            ]) {
                wrappers.add(new CampusWrappers.FacultyWrapper(fac));
            }
            return wrappers;
        } catch (Exception ex) {
            throw buildAuraException('CampusPortalController.getFacultyList', ex);
        }
    }

    /**
     * @description Loads assigned subjects and class schedules for a selected Faculty__c.
     * @param facultyId Target Faculty__c Id.
     * @return FacultyPortalData composite DTO.
     */
    @AuraEnabled(cacheable=true)
    public static FacultyPortalData getFacultyPortalData(Id facultyId) {
        try {
            if (facultyId == null) {
                throw new CampusException.ValidationException('Faculty Id is required.');
            }
            List<Faculty__c> facultyList = CampusSelector.getFacultyByIds(new Set<Id>{ facultyId });
            if (facultyList.isEmpty()) {
                throw new CampusException.ValidationException('Faculty record not found.');
            }

            FacultyPortalData data = new FacultyPortalData();
            data.faculty = new CampusWrappers.FacultyWrapper(facultyList[0]);

            data.subjects = new List<SubjectWrapper>();
            for (Course_Subject__c subj : [
                SELECT Id, Name, Subject_Code__c, Subject_Name__c, Course__r.Name,
                       Credits__c, Semester_Number__c, Subject_Type__c
                FROM Course_Subject__c
                WHERE Faculty__c = :facultyId
                WITH USER_MODE
                ORDER BY Semester_Number__c ASC, Name ASC
            ]) {
                SubjectWrapper sw = new SubjectWrapper();
                sw.id = subj.Id;
                sw.name = String.isNotBlank(subj.Subject_Name__c) ? subj.Subject_Name__c : subj.Name;
                sw.subjectCode = subj.Subject_Code__c;
                sw.courseName = subj.Course__r != null ? subj.Course__r.Name : null;
                sw.credits = subj.Credits__c;
                sw.semesterNumber = subj.Semester_Number__c;
                sw.subjectType = subj.Subject_Type__c;
                data.subjects.add(sw);
            }

            data.schedules = new List<ScheduleWrapper>();
            for (Class_Schedule__c cs : [
                SELECT Id, Name, Course_Subject__r.Subject_Name__c, Course_Subject__r.Name,
                       Faculty__c, Faculty__r.Name, Day_of_Week__c, Class_Date__c,
                       Classroom__c, Building__c, Schedule_Status__c
                FROM Class_Schedule__c
                WHERE Faculty__c = :facultyId
                WITH USER_MODE
                ORDER BY Class_Date__c DESC, Name ASC
                LIMIT 100
            ]) {
                data.schedules.add(mapSchedule(cs));
            }

            return data;
        } catch (Exception ex) {
            throw buildAuraException('CampusPortalController.getFacultyPortalData', ex);
        }
    }

    /**
     * @description Loads Class_Schedule__c options for the bulk attendance marking screen.
     * @return List of ScheduleWrapper DTOs.
     */
    @AuraEnabled(cacheable=true)
    public static List<ScheduleWrapper> getClassSchedules() {
        try {
            List<ScheduleWrapper> schedules = new List<ScheduleWrapper>();
            for (Class_Schedule__c cs : [
                SELECT Id, Name, Course_Subject__r.Subject_Name__c, Course_Subject__r.Name,
                       Faculty__c, Faculty__r.Name, Day_of_Week__c, Class_Date__c,
                       Classroom__c, Building__c, Schedule_Status__c
                FROM Class_Schedule__c
                WHERE Schedule_Status__c != :CampusConstants.SCHEDULE_STATUS_CANCELLED
                WITH USER_MODE
                ORDER BY Class_Date__c DESC, Name ASC
                LIMIT 100
            ]) {
                schedules.add(mapSchedule(cs));
            }
            return schedules;
        } catch (Exception ex) {
            throw buildAuraException('CampusPortalController.getClassSchedules', ex);
        }
    }

    /**
     * @description Resolves students enrolled in the course/term of a Class_Schedule__c,
     *              falling back to active students if no course enrollments exist yet.
     * @param classScheduleId Target Class_Schedule__c Id.
     * @return List of CampusWrappers.StudentWrapper DTOs.
     */
    @AuraEnabled(cacheable=true)
    public static List<CampusWrappers.StudentWrapper> getStudentsForSchedule(Id classScheduleId) {
        try {
            if (classScheduleId == null) {
                return getStudents(null, CampusConstants.DEFAULT_QUERY_LIMIT);
            }
            List<Class_Schedule__c> schedules = [
                SELECT Id, Course_Subject__r.Course__c, Academic_Term__c
                FROM Class_Schedule__c
                WHERE Id = :classScheduleId
                WITH USER_MODE
                LIMIT 1
            ];
            if (schedules.isEmpty() || schedules[0].Course_Subject__r == null
                || schedules[0].Course_Subject__r.Course__c == null) {
                return getStudents(null, CampusConstants.DEFAULT_QUERY_LIMIT);
            }

            Id courseId = schedules[0].Course_Subject__r.Course__c;
            Id termId = schedules[0].Academic_Term__c;
            Set<Id> enrolledStudentIds = new Set<Id>();
            for (Student_Enrollment__c enr : [
                SELECT Student__c
                FROM Student_Enrollment__c
                WHERE Course__c = :courseId
                  AND Academic_Term__c = :termId
                  AND Enrollment_Status__c IN (
                      :CampusConstants.ENROLLMENT_STATUS_CONFIRMED,
                      :CampusConstants.ENROLLMENT_STATUS_IN_PROGRESS
                  )
                WITH USER_MODE
            ]) {
                if (enr.Student__c != null) {
                    enrolledStudentIds.add(enr.Student__c);
                }
            }

            if (enrolledStudentIds.isEmpty()) {
                return getStudents(null, CampusConstants.DEFAULT_QUERY_LIMIT);
            }

            List<CampusWrappers.StudentWrapper> wrappers = new List<CampusWrappers.StudentWrapper>();
            for (Student__c stu : CampusSelector.getStudentsByIds(enrolledStudentIds)) {
                wrappers.add(new CampusWrappers.StudentWrapper(stu));
            }
            return wrappers;
        } catch (Exception ex) {
            throw buildAuraException('CampusPortalController.getStudentsForSchedule', ex);
        }
    }

    /**
     * @description Records bulk attendance for a class schedule and date via AttendanceService.
     * @param entries List of AttendanceInput entries from LWC.
     * @param classScheduleId Target Class_Schedule__c Id.
     * @param attendanceDate Date of attendance.
     * @param attendanceMethod Attendance capture method (Manual, QR Code, etc.).
     * @return Number of attendance records created.
     */
    @AuraEnabled
    public static Integer recordBulkAttendance(
        List<AttendanceInput> entries,
        Id classScheduleId,
        Date attendanceDate,
        String attendanceMethod
    ) {
        try {
            if (entries == null || entries.isEmpty()) {
                throw new CampusException.ValidationException('At least one student attendance entry is required.');
            }
            if (classScheduleId == null) {
                throw new CampusException.ValidationException('Class Schedule is required.');
            }

            Id facultyId = null;
            List<Class_Schedule__c> scheds = [
                SELECT Id, Faculty__c FROM Class_Schedule__c
                WHERE Id = :classScheduleId
                WITH USER_MODE
                LIMIT 1
            ];
            if (!scheds.isEmpty()) {
                facultyId = scheds[0].Faculty__c;
            }

            List<Attendance__c> records = new List<Attendance__c>();
            for (AttendanceInput entry : entries) {
                if (entry == null || entry.studentId == null || String.isBlank(entry.status)) {
                    continue;
                }
                Boolean needsCheckIn = entry.status == CampusConstants.ATTENDANCE_PRESENT
                    || entry.status == CampusConstants.ATTENDANCE_LATE;
                records.add(new Attendance__c(
                    Student__c = entry.studentId,
                    Class_Schedule__c = classScheduleId,
                    Faculty__c = facultyId,
                    Attendance_Date__c = attendanceDate != null ? attendanceDate : Date.today(),
                    Attendance_Status__c = entry.status,
                    Attendance_Method__c = String.isNotBlank(attendanceMethod)
                        ? attendanceMethod
                        : CampusConstants.ATTENDANCE_METHOD_MANUAL,
                    Check_In_Time__c = needsCheckIn ? Datetime.now() : null,
                    Remarks__c = entry.remarks
                ));
            }
            if (records.isEmpty()) {
                throw new CampusException.ValidationException('No valid attendance entries were provided.');
            }
            List<Attendance__c> inserted = AttendanceService.recordBulkAttendance(records);
            return inserted.size();
        } catch (Exception ex) {
            throw buildAuraException('CampusPortalController.recordBulkAttendance', ex);
        }
    }

    /**
     * @description Retrieves Student_Fee__c records optionally filtered by Payment_Status__c.
     * @param statusFilter Optional Payment_Status__c filter (e.g. 'Overdue').
     * @return List of CampusWrappers.StudentFeeWrapper DTOs.
     */
    @AuraEnabled(cacheable=true)
    public static List<CampusWrappers.StudentFeeWrapper> getAllStudentFees(String statusFilter) {
        try {
            List<CampusWrappers.StudentFeeWrapper> wrappers = new List<CampusWrappers.StudentFeeWrapper>();
            List<Student_Fee__c> fees;
            if (String.isNotBlank(statusFilter) && statusFilter != 'All') {
                fees = [
                    SELECT Id, Name, Student_Fee_Number__c, Student__c, Student__r.Name,
                           Academic_Term__c, Academic_Term__r.Name, Fee_Structure__c, Fee_Structure__r.Name,
                           Total_Fee__c, Amount_Paid__c, Discount__c, Late_Fee__c,
                           Balance_Amount__c, Due_Date__c, Payment_Status__c
                    FROM Student_Fee__c
                    WHERE Payment_Status__c = :statusFilter
                    WITH USER_MODE
                    ORDER BY Due_Date__c ASC
                    LIMIT :CampusConstants.DEFAULT_QUERY_LIMIT
                ];
            } else {
                fees = [
                    SELECT Id, Name, Student_Fee_Number__c, Student__c, Student__r.Name,
                           Academic_Term__c, Academic_Term__r.Name, Fee_Structure__c, Fee_Structure__r.Name,
                           Total_Fee__c, Amount_Paid__c, Discount__c, Late_Fee__c,
                           Balance_Amount__c, Due_Date__c, Payment_Status__c
                    FROM Student_Fee__c
                    WITH USER_MODE
                    ORDER BY Due_Date__c ASC
                    LIMIT :CampusConstants.DEFAULT_QUERY_LIMIT
                ];
            }
            for (Student_Fee__c fee : fees) {
                wrappers.add(new CampusWrappers.StudentFeeWrapper(fee));
            }
            return wrappers;
        } catch (Exception ex) {
            throw buildAuraException('CampusPortalController.getAllStudentFees', ex);
        }
    }

    /**
     * @description Records a Payment__c against a Student_Fee__c via FeePaymentService.
     * @param studentFeeId Target Student_Fee__c Id.
     * @param studentId Target Student__c Id.
     * @param amount Payment amount.
     * @param paymentMethod Payment method picklist value.
     * @param referenceNumber Optional external payment reference.
     * @return Updated CampusWrappers.StudentFeeWrapper DTO.
     */
    @AuraEnabled
    public static CampusWrappers.StudentFeeWrapper recordFeePayment(
        Id studentFeeId,
        Id studentId,
        Decimal amount,
        String paymentMethod,
        String referenceNumber
    ) {
        try {
            if (studentFeeId == null || studentId == null) {
                throw new CampusException.ValidationException('Student Fee and Student are required.');
            }
            if (amount == null || amount <= 0) {
                throw new CampusException.ValidationException('Payment amount must be greater than zero.');
            }
            Payment__c payment = new Payment__c(
                Student_Fee__c = studentFeeId,
                Student__c = studentId,
                Payment_Amount__c = amount,
                Payment_Date__c = Date.today(),
                Payment_Method__c = String.isNotBlank(paymentMethod)
                    ? paymentMethod
                    : CampusConstants.PAYMENT_METHOD_UPI,
                Payment_Status__c = CampusConstants.PAYMENT_STATUS_SUCCESSFUL,
                Payment_Reference__c = referenceNumber
            );
            FeePaymentService.recordPayments(new List<Payment__c>{ payment });

            List<Student_Fee__c> refreshed = [
                SELECT Id, Name, Student_Fee_Number__c, Student__c, Student__r.Name,
                       Academic_Term__c, Academic_Term__r.Name, Fee_Structure__c, Fee_Structure__r.Name,
                       Total_Fee__c, Amount_Paid__c, Discount__c, Late_Fee__c,
                       Balance_Amount__c, Due_Date__c, Payment_Status__c
                FROM Student_Fee__c
                WHERE Id = :studentFeeId
                WITH USER_MODE
                LIMIT 1
            ];
            return refreshed.isEmpty() ? null : new CampusWrappers.StudentFeeWrapper(refreshed[0]);
        } catch (Exception ex) {
            throw buildAuraException('CampusPortalController.recordFeePayment', ex);
        }
    }

    /**
     * @description Loads open jobs, applications, and scheduled interviews for Placement Portal.
     * @param studentId Optional Student__c Id to filter applications.
     * @return PlacementPortalData composite DTO.
     */
    @AuraEnabled(cacheable=true)
    public static PlacementPortalData getPlacementPortalData(Id studentId) {
        try {
            PlacementPortalData data = new PlacementPortalData();
            data.openJobs = PlacementService.getOpenJobs(50);

            if (studentId != null) {
                data.applications = PlacementService.getStudentApplications(new Set<Id>{ studentId });
            } else {
                data.applications = new List<CampusWrappers.PlacementWrapper>();
                for (Job_Application__c app : [
                    SELECT Id, Name, Application_Number__c, Student__c, Student__r.Name,
                           Job_Posting__c, Job_Posting__r.Name, Job_Posting__r.Job_Status__c,
                           Job_Posting__r.Company__r.Name, Application_Status__c,
                           Applied_Through__c, Application_Date__c, CGPA__c, Graduation_Year__c, Status_Date__c
                    FROM Job_Application__c
                    WITH USER_MODE
                    ORDER BY Application_Date__c DESC
                    LIMIT 50
                ]) {
                    data.applications.add(new CampusWrappers.PlacementWrapper(app));
                }
            }

            data.interviews = new List<InterviewWrapper>();
            List<Interview__c> interviewRows;
            if (studentId != null) {
                interviewRows = [
                    SELECT Id, Name, Job_Application__r.Student__r.Name,
                           Job_Application__r.Job_Posting__r.Name,
                           Interview_Round__c, Interview_Mode__c, Interview_Date__c,
                           Interview_Status__c, Result__c, Interviewer_Name__c
                    FROM Interview__c
                    WHERE Job_Application__r.Student__c = :studentId
                    WITH USER_MODE
                    ORDER BY Interview_Date__c DESC
                    LIMIT 50
                ];
            } else {
                interviewRows = [
                    SELECT Id, Name, Job_Application__r.Student__r.Name,
                           Job_Application__r.Job_Posting__r.Name,
                           Interview_Round__c, Interview_Mode__c, Interview_Date__c,
                           Interview_Status__c, Result__c, Interviewer_Name__c
                    FROM Interview__c
                    WITH USER_MODE
                    ORDER BY Interview_Date__c DESC
                    LIMIT 50
                ];
            }
            for (Interview__c iv : interviewRows) {
                InterviewWrapper iw = new InterviewWrapper();
                iw.id = iv.Id;
                iw.name = iv.Name;
                iw.studentName = iv.Job_Application__r != null && iv.Job_Application__r.Student__r != null
                    ? iv.Job_Application__r.Student__r.Name
                    : null;
                iw.jobTitle = iv.Job_Application__r != null && iv.Job_Application__r.Job_Posting__r != null
                    ? iv.Job_Application__r.Job_Posting__r.Name
                    : null;
                iw.interviewRound = iv.Interview_Round__c;
                iw.interviewMode = iv.Interview_Mode__c;
                iw.interviewDate = iv.Interview_Date__c;
                iw.interviewStatus = iv.Interview_Status__c;
                iw.result = iv.Result__c;
                iw.interviewerName = iv.Interviewer_Name__c;
                data.interviews.add(iw);
            }
            return data;
        } catch (Exception ex) {
            throw buildAuraException('CampusPortalController.getPlacementPortalData', ex);
        }
    }

    /**
     * @description Evaluates whether a student's CGPA and graduation year satisfy a Job_Posting__c.
     * @param jobPostingId Target Job_Posting__c Id.
     * @param cgpa Student CGPA.
     * @param graduationYear Student graduation year.
     * @return True if eligible; false otherwise.
     */
    @AuraEnabled
    public static Boolean checkJobEligibility(Id jobPostingId, Decimal cgpa, Decimal graduationYear) {
        try {
            if (jobPostingId == null) {
                throw new CampusException.ValidationException('Job Posting is required.');
            }
            List<Job_Posting__c> postings = [
                SELECT Id, Job_Status__c, Minimum_CGPA__c, Passing_Year__c,
                       Application_Deadline__c, Company__r.Partnership_Status__c
                FROM Job_Posting__c
                WHERE Id = :jobPostingId
                WITH USER_MODE
                LIMIT 1
            ];
            if (postings.isEmpty()) {
                throw new CampusException.ValidationException('Job Posting not found.');
            }
            Job_Application__c candidateApp = new Job_Application__c(
                Job_Posting__c = jobPostingId,
                CGPA__c = cgpa,
                Graduation_Year__c = graduationYear
            );
            return PlacementService.isApplicationEligible(candidateApp, postings[0]);
        } catch (Exception ex) {
            throw buildAuraException('CampusPortalController.checkJobEligibility', ex);
        }
    }

    /**
     * @description Submits a new Job_Application__c for a student.
     * @param studentId Target Student__c Id.
     * @param jobPostingId Target Job_Posting__c Id.
     * @param cgpa Student CGPA.
     * @param graduationYear Student graduation year.
     * @param resumeUrl Optional resume URL.
     * @return Created Job_Application__c Id.
     */
    @AuraEnabled
    public static Id submitJobApplication(
        Id studentId,
        Id jobPostingId,
        Decimal cgpa,
        Decimal graduationYear,
        String resumeUrl
    ) {
        try {
            if (studentId == null || jobPostingId == null) {
                throw new CampusException.ValidationException('Student and Job Posting are required.');
            }
            if (cgpa != null && (cgpa < 0 || cgpa > 10)) {
                throw new CampusException.ValidationException('CGPA must be between 0 and 10.');
            }
            if (graduationYear != null && (graduationYear < 1950 || graduationYear > 2100)) {
                throw new CampusException.ValidationException('Graduation year must be between 1950 and 2100.');
            }
            String sanitizedResumeUrl = null;
            if (String.isNotBlank(resumeUrl)) {
                sanitizedResumeUrl = resumeUrl.trim();
                String lowerUrl = sanitizedResumeUrl.toLowerCase();
                if ((!lowerUrl.startsWith('https://') && !lowerUrl.startsWith('http://'))
                    || Pattern.matches('.*\\s.*', sanitizedResumeUrl)) {
                    throw new CampusException.ValidationException(
                        'Resume URL must be a valid http:// or https:// URL.'
                    );
                }
            }
            Job_Application__c app = new Job_Application__c(
                Student__c = studentId,
                Job_Posting__c = jobPostingId,
                Application_Status__c = CampusConstants.APP_STATUS_APPLIED,
                Applied_Through__c = 'Campus Placement',
                Application_Date__c = Date.today(),
                Status_Date__c = Date.today(),
                CGPA__c = cgpa,
                Graduation_Year__c = graduationYear,
                Resume_URL__c = sanitizedResumeUrl
            );
            List<SObject> sanitized = CampusSecurityUtil.enforceCreatable(new List<SObject>{ app });
            insert sanitized;
            CampusLogger.info(
                'CampusPortalController.submitJobApplication',
                'Submitted Job_Application__c ' + sanitized[0].Id
            );
            return sanitized[0].Id;
        } catch (Exception ex) {
            throw buildAuraException('CampusPortalController.submitJobApplication', ex);
        }
    }

    private static ScheduleWrapper mapSchedule(Class_Schedule__c cs) {
        ScheduleWrapper sw = new ScheduleWrapper();
        sw.id = cs.Id;
        sw.name = cs.Name;
        sw.subjectName = cs.Course_Subject__r != null
            ? (String.isNotBlank(cs.Course_Subject__r.Subject_Name__c)
                ? cs.Course_Subject__r.Subject_Name__c
                : cs.Course_Subject__r.Name)
            : cs.Name;
        sw.facultyId = cs.Faculty__c;
        sw.facultyName = cs.Faculty__r != null ? cs.Faculty__r.Name : null;
        sw.dayOfWeek = cs.Day_of_Week__c;
        sw.classDate = cs.Class_Date__c;
        sw.classroom = cs.Classroom__c;
        sw.building = cs.Building__c;
        sw.status = cs.Schedule_Status__c;
        sw.label = sw.subjectName
            + (String.isNotBlank(sw.dayOfWeek) ? ' (' + sw.dayOfWeek + ')' : '')
            + (String.isNotBlank(sw.facultyName) ? ' - ' + sw.facultyName : '');
        return sw;
    }

    private static AuraHandledException buildAuraException(String source, Exception ex) {
        CampusLogger.logException(source, ex);
        String msg = ex != null ? ex.getMessage() : 'Unexpected error in CampusPortalController.';
        AuraHandledException ahe = new AuraHandledException(msg);
        ahe.setMessage(msg);
        return ahe;
    }
}
