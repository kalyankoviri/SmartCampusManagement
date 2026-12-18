/**
 * @description Bulkified SOQL (WITH USER_MODE) and SOSL selector layer for Smart Campus
 *              Management. All queries enforce user sharing, CRUD, and FLS via WITH USER_MODE.
 * @author Smart Campus Engineering
 * @group Foundation
 */
public with sharing class CampusSelector {

    /**
     * @description Queries Student__c records by a set of record Ids.
     * @param studentIds Set of Student__c Ids.
     * @return List of matching Student__c records.
     */
    public static List<Student__c> getStudentsByIds(Set<Id> studentIds) {
        if (studentIds == null || studentIds.isEmpty()) {
            return new List<Student__c>();
        }
        return [
            SELECT Id, Name, Student_Id__c, Email__c, Phone_Number__c,
                   Department__c, Department__r.Name, Status__c, Student_Status__c,
                   Gender__c, Admission_Date__c, DOB__c, Age__c
            FROM Student__c
            WHERE Id IN :studentIds
            WITH USER_MODE
            ORDER BY Name ASC
        ];
    }

    /**
     * @description Queries Student__c records belonging to a specific Department__c.
     * @param departmentId Target Department__c Id.
     * @param limitCount Maximum rows to return (defaults to CampusConstants.DEFAULT_QUERY_LIMIT).
     * @return List of Student__c records in the department.
     */
    public static List<Student__c> getStudentsByDepartment(Id departmentId, Integer limitCount) {
        if (departmentId == null) {
            return new List<Student__c>();
        }
        Integer effectiveLimit = resolveLimit(limitCount, CampusConstants.DEFAULT_QUERY_LIMIT);
        return [
            SELECT Id, Name, Student_Id__c, Email__c, Phone_Number__c,
                   Department__c, Department__r.Name, Status__c, Student_Status__c,
                   Gender__c, Admission_Date__c, Age__c
            FROM Student__c
            WHERE Department__c = :departmentId
            WITH USER_MODE
            ORDER BY Name ASC
            LIMIT :effectiveLimit
        ];
    }

    /**
     * @description Queries Faculty__c records by a set of record Ids.
     * @param facultyIds Set of Faculty__c Ids.
     * @return List of matching Faculty__c records.
     */
    public static List<Faculty__c> getFacultyByIds(Set<Id> facultyIds) {
        if (facultyIds == null || facultyIds.isEmpty()) {
            return new List<Faculty__c>();
        }
        return [
            SELECT Id, Name, Faculty_ID__c, Email__c, Phone_Number__c,
                   Department__c, Department__r.Name, Designation__c,
                   Qualification__c, Specialization__c, Experience_Years__c,
                   Status__c, Joining_Date__c
            FROM Faculty__c
            WHERE Id IN :facultyIds
            WITH USER_MODE
            ORDER BY Name ASC
        ];
    }

    /**
     * @description Queries Faculty__c records belonging to a specific Department__c.
     * @param departmentId Target Department__c Id.
     * @param limitCount Maximum rows to return.
     * @return List of Faculty__c records in the department.
     */
    public static List<Faculty__c> getFacultyByDepartment(Id departmentId, Integer limitCount) {
        if (departmentId == null) {
            return new List<Faculty__c>();
        }
        Integer effectiveLimit = resolveLimit(limitCount, CampusConstants.DEFAULT_QUERY_LIMIT);
        return [
            SELECT Id, Name, Faculty_ID__c, Email__c, Phone_Number__c,
                   Department__c, Department__r.Name, Designation__c,
                   Qualification__c, Specialization__c, Experience_Years__c,
                   Status__c, Joining_Date__c
            FROM Faculty__c
            WHERE Department__c = :departmentId
            WITH USER_MODE
            ORDER BY Name ASC
            LIMIT :effectiveLimit
        ];
    }

    /**
     * @description Queries Attendance__c records for a set of students within an optional date range.
     * @param studentIds Set of Student__c Ids.
     * @param startDate Optional inclusive start date filter.
     * @param endDate Optional inclusive end date filter.
     * @return List of matching Attendance__c records.
     */
    public static List<Attendance__c> getAttendanceByStudentIds(
        Set<Id> studentIds,
        Date startDate,
        Date endDate
    ) {
        if (studentIds == null || studentIds.isEmpty()) {
            return new List<Attendance__c>();
        }
        if (startDate != null && endDate != null) {
            return [
                SELECT Id, Name, Attendance_Number__c, Student__c, Student__r.Name,
                       Class_Schedule__c, Class_Schedule__r.Name, Faculty__c, Faculty__r.Name,
                       Attendance_Date__c, Attendance_Status__c, Attendance_Method__c,
                       Check_In_Time__c, Check_Out_Time__c, Remarks__c
                FROM Attendance__c
                WHERE Student__c IN :studentIds
                  AND Attendance_Date__c >= :startDate
                  AND Attendance_Date__c <= :endDate
                WITH USER_MODE
                ORDER BY Attendance_Date__c DESC
            ];
        }
        return [
            SELECT Id, Name, Attendance_Number__c, Student__c, Student__r.Name,
                   Class_Schedule__c, Class_Schedule__r.Name, Faculty__c, Faculty__r.Name,
                   Attendance_Date__c, Attendance_Status__c, Attendance_Method__c,
                   Check_In_Time__c, Check_Out_Time__c, Remarks__c
            FROM Attendance__c
            WHERE Student__c IN :studentIds
            WITH USER_MODE
            ORDER BY Attendance_Date__c DESC
        ];
    }

    /**
     * @description Queries Exam_Result__c records for a set of students.
     * @param studentIds Set of Student__c Ids.
     * @param publishedOnly When true, returns only published exam results.
     * @return List of matching Exam_Result__c records.
     */
    public static List<Exam_Result__c> getExamResultsByStudentIds(
        Set<Id> studentIds,
        Boolean publishedOnly
    ) {
        if (studentIds == null || studentIds.isEmpty()) {
            return new List<Exam_Result__c>();
        }
        if (publishedOnly == true) {
            return [
                SELECT Id, Name, Result_Number__c, Student__c, Student__r.Name,
                       Examination__c, Examination__r.Name, Marks_Obtained__c,
                       Maximum_Marks__c, Percentage__c, Grade__c, Result_Status__c,
                       Published__c, Result_Date__c, Remarks__c
                FROM Exam_Result__c
                WHERE Student__c IN :studentIds
                  AND Published__c = true
                WITH USER_MODE
                ORDER BY Result_Date__c DESC
            ];
        }
        return [
            SELECT Id, Name, Result_Number__c, Student__c, Student__r.Name,
                   Examination__c, Examination__r.Name, Marks_Obtained__c,
                   Maximum_Marks__c, Percentage__c, Grade__c, Result_Status__c,
                   Published__c, Result_Date__c, Remarks__c
            FROM Exam_Result__c
            WHERE Student__c IN :studentIds
            WITH USER_MODE
            ORDER BY Result_Date__c DESC
        ];
    }

    /**
     * @description Queries Student_Fee__c records for a set of students and optional payment statuses.
     * @param studentIds Set of Student__c Ids.
     * @param statuses Optional set of Payment_Status__c values to filter by.
     * @return List of matching Student_Fee__c records.
     */
    public static List<Student_Fee__c> getStudentFeesByStudentIds(
        Set<Id> studentIds,
        Set<String> statuses
    ) {
        if (studentIds == null || studentIds.isEmpty()) {
            return new List<Student_Fee__c>();
        }
        if (statuses != null && !statuses.isEmpty()) {
            return [
                SELECT Id, Name, Student_Fee_Number__c, Student__c, Student__r.Name,
                       Academic_Term__c, Academic_Term__r.Name, Fee_Structure__c, Fee_Structure__r.Name,
                       Total_Fee__c, Amount_Paid__c, Discount__c, Late_Fee__c,
                       Balance_Amount__c, Due_Date__c, Payment_Status__c
                FROM Student_Fee__c
                WHERE Student__c IN :studentIds
                  AND Payment_Status__c IN :statuses
                WITH USER_MODE
                ORDER BY Due_Date__c ASC
            ];
        }
        return [
            SELECT Id, Name, Student_Fee_Number__c, Student__c, Student__r.Name,
                   Academic_Term__c, Academic_Term__r.Name, Fee_Structure__c, Fee_Structure__r.Name,
                   Total_Fee__c, Amount_Paid__c, Discount__c, Late_Fee__c,
                   Balance_Amount__c, Due_Date__c, Payment_Status__c
            FROM Student_Fee__c
            WHERE Student__c IN :studentIds
            WITH USER_MODE
            ORDER BY Due_Date__c ASC
        ];
    }

    /**
     * @description Queries Job_Application__c records for a set of students.
     * @param studentIds Set of Student__c Ids.
     * @return List of matching Job_Application__c records.
     */
    public static List<Job_Application__c> getJobApplicationsByStudentIds(Set<Id> studentIds) {
        if (studentIds == null || studentIds.isEmpty()) {
            return new List<Job_Application__c>();
        }
        return [
            SELECT Id, Name, Application_Number__c, Student__c, Student__r.Name,
                   Job_Posting__c, Job_Posting__r.Name, Job_Posting__r.Job_Status__c,
                   Job_Posting__r.Company__r.Name, Application_Status__c,
                   Applied_Through__c, Application_Date__c, CGPA__c, Graduation_Year__c, Status_Date__c
            FROM Job_Application__c
            WHERE Student__c IN :studentIds
            WITH USER_MODE
            ORDER BY Application_Date__c DESC
        ];
    }

    /**
     * @description Queries currently Open Job_Posting__c records.
     * @param limitCount Maximum rows to return.
     * @return List of open Job_Posting__c records.
     */
    public static List<Job_Posting__c> getOpenJobPostings(Integer limitCount) {
        Integer effectiveLimit = resolveLimit(limitCount, CampusConstants.DEFAULT_QUERY_LIMIT);
        return [
            SELECT Id, Name, Company__c, Company__r.Name, Job_Status__c, Job_Type__c,
                   Employment_Type__c, Location__c, Minimum_Salary__c, Maximum_Salary__c,
                   Minimum_CGPA__c, Vacancies__c, Application_Deadline__c
            FROM Job_Posting__c
            WHERE Job_Status__c = :CampusConstants.JOB_STATUS_OPEN
            WITH USER_MODE
            ORDER BY Application_Deadline__c ASC
            LIMIT :effectiveLimit
        ];
    }

    /**
     * @description Queries all Active Department__c records.
     * @return List of active Department__c records.
     */
    public static List<Department__c> getActiveDepartments() {
        return [
            SELECT Id, Name, Department_Code__c, Department_Email__c,
                   Department_Head__c, Status__c, Student_Count__c, Minimum_Student_Fee__c
            FROM Department__c
            WHERE Status__c = :CampusConstants.STATUS_ACTIVE
            WITH USER_MODE
            ORDER BY Name ASC
        ];
    }

    /**
     * @description Queries Course__c records for a specific Department__c.
     * @param departmentId Target Department__c Id.
     * @return List of Course__c records in the department.
     */
    public static List<Course__c> getCoursesByDepartment(Id departmentId) {
        if (departmentId == null) {
            return new List<Course__c>();
        }
        return [
            SELECT Id, Name, Course_Code__c, Department__c, Course_Level__c,
                   Course_Duration__c, Course_Fee__c, Total_Seats__c, Status__c
            FROM Course__c
            WHERE Department__c = :departmentId
            WITH USER_MODE
            ORDER BY Name ASC
        ];
    }

    /**
     * @description Queries Published Campus_Announcement__c records.
     * @param limitCount Maximum rows to return.
     * @return List of published Campus_Announcement__c records.
     */
    public static List<Campus_Announcement__c> getPublishedAnnouncements(Integer limitCount) {
        Integer effectiveLimit = resolveLimit(limitCount, CampusConstants.DEFAULT_PAGE_SIZE);
        return [
            SELECT Id, Name, Announcement_Type__c, Priority__c, Status__c,
                   Target_Audience__c, Publish_Date__c, Expiry_Date__c,
                   Featured_Announcement__c, Description__c
            FROM Campus_Announcement__c
            WHERE Status__c = 'Published'
            WITH USER_MODE
            ORDER BY Publish_Date__c DESC
            LIMIT :effectiveLimit
        ];
    }

    /**
     * @description Executes a SOSL global search across core Smart Campus objects
     *              (Student__c, Faculty__c, Course__c, Company__c, Job_Posting__c)
     *              enforcing WITH USER_MODE.
     * @param searchTerm Search text (minimum 2 non-whitespace characters required).
     * @param limitCount Maximum records per object / overall SOSL limit.
     * @return List of SObject lists returned by Search.query, or empty list if searchTerm is invalid.
     */
    public static List<List<SObject>> globalSearch(String searchTerm, Integer limitCount) {
        if (String.isBlank(searchTerm) || searchTerm.trim().length() < 2) {
            return new List<List<SObject>>();
        }
        // Strip backslashes and SOSL reserved operators before escaping single quotes to prevent SOSL injection.
        String cleaned = searchTerm.trim()
            .replace('\\', ' ')
            .replaceAll('[?&|!{}\\[\\]()^~*:"+-]', ' ')
            .replaceAll('\\s+', ' ')
            .trim();
        if (cleaned.length() < 2) {
            return new List<List<SObject>>();
        }
        Integer effectiveLimit = resolveLimit(limitCount, CampusConstants.MAX_SOSL_LIMIT);
        String sanitized = String.escapeSingleQuotes(cleaned);
        String sosl = 'FIND \'' + sanitized + '*\' IN ALL FIELDS RETURNING '
            + 'Student__c(Id, Name, Student_Id__c, Email__c, Status__c), '
            + 'Faculty__c(Id, Name, Faculty_ID__c, Email__c, Designation__c), '
            + 'Course__c(Id, Name, Course_Code__c, Course_Level__c, Status__c), '
            + 'Company__c(Id, Name, Company_Code__c, Industry__c, Partnership_Status__c), '
            + 'Job_Posting__c(Id, Name, Job_Status__c, Job_Type__c, Location__c) '
            + 'WITH USER_MODE '
            + 'LIMIT ' + effectiveLimit;
        return Search.query(sosl);
    }

    private static Integer resolveLimit(Integer requestedLimit, Integer defaultLimit) {
        if (requestedLimit == null || requestedLimit <= 0) {
            return defaultLimit;
        }
        return Math.min(requestedLimit, CampusConstants.MAX_SOSL_LIMIT);
    }
}
