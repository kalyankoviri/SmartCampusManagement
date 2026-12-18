/**
 * @description Business logic service for student registration status management,
 *              course capacity validation, duplicate enrollment prevention, and
 *              bulkified course enrollment.
 * @author Smart Campus Engineering
 * @group Services
 */
public with sharing class StudentEnrollmentService {

    private static final Set<String> VALID_STUDENT_STATUSES = new Set<String>{
        CampusConstants.STUDENT_STATUS_ACTIVE,
        CampusConstants.STUDENT_STATUS_INACTIVE,
        CampusConstants.STUDENT_STATUS_GRADUATED,
        CampusConstants.STUDENT_STATUS_SUSPENDED
    };

    private static final Set<String> OCCUPIED_ENROLLMENT_STATUSES = new Set<String>{
        CampusConstants.ENROLLMENT_STATUS_APPLIED,
        CampusConstants.ENROLLMENT_STATUS_CONFIRMED,
        CampusConstants.ENROLLMENT_STATUS_IN_PROGRESS,
        CampusConstants.ENROLLMENT_STATUS_COMPLETED
    };

    /**
     * @description Retrieves students in a department wrapped as DTOs.
     * @param departmentId Target Department__c Id.
     * @param limitCount Maximum number of records to return.
     * @return List of CampusWrappers.StudentWrapper DTOs.
     */
    public static List<CampusWrappers.StudentWrapper> getStudentsByDepartment(
        Id departmentId,
        Integer limitCount
    ) {
        List<Student__c> students = CampusSelector.getStudentsByDepartment(departmentId, limitCount);
        List<CampusWrappers.StudentWrapper> wrappers = new List<CampusWrappers.StudentWrapper>();
        for (Student__c stu : students) {
            wrappers.add(new CampusWrappers.StudentWrapper(stu));
        }
        return wrappers;
    }

    /**
     * @description Updates the status of one or more Student__c records in bulk.
     * @param studentIds Set of Student__c record Ids to update.
     * @param newStatus Target status from CampusConstants.STUDENT_STATUS_*.
     * @return List of updated Student__c records.
     */
    public static List<Student__c> updateStudentStatus(Set<Id> studentIds, String newStatus) {
        if (studentIds == null || studentIds.isEmpty()) {
            return new List<Student__c>();
        }
        if (String.isBlank(newStatus) || !VALID_STUDENT_STATUSES.contains(newStatus)) {
            throw new CampusException.ValidationException(
                'Invalid student status: ' + newStatus
            );
        }

        List<Student__c> students = CampusSelector.getStudentsByIds(studentIds);
        if (students.isEmpty()) {
            return new List<Student__c>();
        }

        List<Student__c> toUpdate = new List<Student__c>();
        for (Student__c stu : students) {
            toUpdate.add(new Student__c(
                Id = stu.Id,
                Status__c = newStatus,
                Student_Status__c = newStatus
            ));
        }

        List<SObject> sanitized = CampusSecurityUtil.enforceUpdatable(toUpdate);
        update sanitized;
        CampusLogger.info(
            'StudentEnrollmentService.updateStudentStatus',
            'Updated status to ' + newStatus + ' for ' + sanitized.size() + ' student(s).'
        );
        return (List<Student__c>) sanitized;
    }

    /**
     * @description Validates a batch of Student_Enrollment__c records for active student/course,
     *              non-cancelled term, duplicate enrollment, and course seat capacity.
     *              Throws CampusException.ValidationException on the first validation failure.
     * @param enrollments List of Student_Enrollment__c records to validate.
     */
    public static void validateEnrollments(List<Student_Enrollment__c> enrollments) {
        if (enrollments == null || enrollments.isEmpty()) {
            return;
        }

        Set<Id> studentIds = new Set<Id>();
        Set<Id> courseIds = new Set<Id>();
        Set<Id> termIds = new Set<Id>();

        for (Student_Enrollment__c enr : enrollments) {
            if (enr.Student__c == null || enr.Course__c == null || enr.Academic_Term__c == null) {
                throw new CampusException.ValidationException(
                    'Student, Course, and Academic Term are required for enrollment.'
                );
            }
            studentIds.add(enr.Student__c);
            courseIds.add(enr.Course__c);
            termIds.add(enr.Academic_Term__c);
        }

        Map<Id, Student__c> studentMap = new Map<Id, Student__c>(
            CampusSelector.getStudentsByIds(studentIds)
        );
        Map<Id, Course__c> courseMap = new Map<Id, Course__c>([
            SELECT Id, Name, Status__c, Total_Seats__c, Course_Fee__c
            FROM Course__c
            WHERE Id IN :courseIds
            WITH USER_MODE
        ]);
        Map<Id, Academic_Term__c> termMap = new Map<Id, Academic_Term__c>([
            SELECT Id, Name, Status__c, Start_Date__c, End_Date__c
            FROM Academic_Term__c
            WHERE Id IN :termIds
            WITH USER_MODE
        ]);

        // Query existing occupied enrollments for these courses and terms
        Map<String, Integer> occupiedSeatsByCourseTerm = new Map<String, Integer>();
        Set<String> existingKeys = new Set<String>();

        for (Student_Enrollment__c existing : [
            SELECT Id, Student__c, Course__c, Academic_Term__c, Enrollment_Status__c
            FROM Student_Enrollment__c
            WHERE Course__c IN :courseIds
              AND Academic_Term__c IN :termIds
              AND Enrollment_Status__c IN :OCCUPIED_ENROLLMENT_STATUSES
            WITH USER_MODE
        ]) {
            String studentKey = buildEnrollmentKey(
                existing.Student__c,
                existing.Course__c,
                existing.Academic_Term__c
            );
            existingKeys.add(studentKey);

            String courseTermKey = String.valueOf(existing.Course__c) + '-' + String.valueOf(existing.Academic_Term__c);
            Integer currentCount = occupiedSeatsByCourseTerm.containsKey(courseTermKey)
                ? occupiedSeatsByCourseTerm.get(courseTermKey)
                : 0;
            occupiedSeatsByCourseTerm.put(courseTermKey, currentCount + 1);
        }

        Set<String> incomingKeys = new Set<String>();

        for (Student_Enrollment__c enr : enrollments) {
            Student__c stu = studentMap.get(enr.Student__c);
            if (stu == null || stu.Status__c != CampusConstants.STUDENT_STATUS_ACTIVE) {
                throw new CampusException.ValidationException(
                    'Only active students can enroll in courses.'
                );
            }

            Course__c course = courseMap.get(enr.Course__c);
            if (course == null || course.Status__c != CampusConstants.STATUS_ACTIVE) {
                throw new CampusException.ValidationException(
                    'Enrollments are only allowed for active courses.'
                );
            }

            Academic_Term__c term = termMap.get(enr.Academic_Term__c);
            if (term == null || term.Status__c == CampusConstants.TERM_STATUS_CANCELLED) {
                throw new CampusException.ValidationException(
                    'Students cannot enroll in a cancelled academic term.'
                );
            }

            String studentKey = buildEnrollmentKey(enr.Student__c, enr.Course__c, enr.Academic_Term__c);
            if (existingKeys.contains(studentKey) || incomingKeys.contains(studentKey)) {
                throw new CampusException.ValidationException(
                    'Student is already enrolled in this course for the selected academic term.'
                );
            }
            incomingKeys.add(studentKey);

            if (OCCUPIED_ENROLLMENT_STATUSES.contains(enr.Enrollment_Status__c)
                || String.isBlank(enr.Enrollment_Status__c)) {
                String courseTermKey = String.valueOf(enr.Course__c) + '-' + String.valueOf(enr.Academic_Term__c);
                Integer usedSeats = occupiedSeatsByCourseTerm.containsKey(courseTermKey)
                    ? occupiedSeatsByCourseTerm.get(courseTermKey)
                    : 0;
                if (course.Total_Seats__c != null && usedSeats + 1 > course.Total_Seats__c) {
                    throw new CampusException.ValidationException(
                        'Course capacity exceeded for ' + course.Name + '.'
                    );
                }
                occupiedSeatsByCourseTerm.put(courseTermKey, usedSeats + 1);
            }
        }
    }

    /**
     * @description Validates and inserts a bulk list of Student_Enrollment__c records.
     *              Populates default enrollment date, status, type, and course fee when omitted.
     * @param enrollments List of Student_Enrollment__c records to create.
     * @return List of inserted Student_Enrollment__c records.
     */
    public static List<Student_Enrollment__c> enrollStudents(List<Student_Enrollment__c> enrollments) {
        if (enrollments == null || enrollments.isEmpty()) {
            return new List<Student_Enrollment__c>();
        }

        Set<Id> courseIds = new Set<Id>();
        for (Student_Enrollment__c enr : enrollments) {
            if (enr.Course__c != null) {
                courseIds.add(enr.Course__c);
            }
        }

        Map<Id, Course__c> courseMap = new Map<Id, Course__c>([
            SELECT Id, Course_Fee__c
            FROM Course__c
            WHERE Id IN :courseIds
            WITH USER_MODE
        ]);

        for (Student_Enrollment__c enr : enrollments) {
            if (enr.Enrollment_Date__c == null) {
                enr.Enrollment_Date__c = Date.today();
            }
            if (String.isBlank(enr.Enrollment_Status__c)) {
                enr.Enrollment_Status__c = CampusConstants.ENROLLMENT_STATUS_CONFIRMED;
            }
            if (String.isBlank(enr.Enrollment_Type__c)) {
                enr.Enrollment_Type__c = CampusConstants.ENROLLMENT_TYPE_REGULAR;
            }
            if (enr.Total_Fee__c == null && courseMap.containsKey(enr.Course__c)) {
                enr.Total_Fee__c = courseMap.get(enr.Course__c).Course_Fee__c;
            }
        }

        validateEnrollments(enrollments);

        List<SObject> sanitized = CampusSecurityUtil.enforceCreatable(enrollments);
        insert sanitized;
        CampusLogger.info(
            'StudentEnrollmentService.enrollStudents',
            'Created ' + sanitized.size() + ' student enrollment(s).'
        );
        return (List<Student_Enrollment__c>) sanitized;
    }

    /**
     * @description Calculates remaining available seats per Course__c for a given Academic_Term__c.
     * @param courseIds Set of Course__c Ids.
     * @param academicTermId Target Academic_Term__c Id.
     * @return Map of Course__c Id to remaining seat count.
     */
    public static Map<Id, Integer> getRemainingCourseSeats(Set<Id> courseIds, Id academicTermId) {
        Map<Id, Integer> remainingByCourse = new Map<Id, Integer>();
        if (courseIds == null || courseIds.isEmpty() || academicTermId == null) {
            return remainingByCourse;
        }

        Map<Id, Integer> usedByCourse = new Map<Id, Integer>();
        for (AggregateResult ar : [
            SELECT Course__c courseId, COUNT(Id) cnt
            FROM Student_Enrollment__c
            WHERE Course__c IN :courseIds
              AND Academic_Term__c = :academicTermId
              AND Enrollment_Status__c IN :OCCUPIED_ENROLLMENT_STATUSES
            WITH USER_MODE
            GROUP BY Course__c
        ]) {
            usedByCourse.put((Id) ar.get('courseId'), (Integer) ar.get('cnt'));
        }

        for (Course__c c : [
            SELECT Id, Total_Seats__c
            FROM Course__c
            WHERE Id IN :courseIds
            WITH USER_MODE
        ]) {
            Integer total = c.Total_Seats__c != null ? Integer.valueOf(c.Total_Seats__c) : 0;
            Integer used = usedByCourse.containsKey(c.Id) ? usedByCourse.get(c.Id) : 0;
            remainingByCourse.put(c.Id, Math.max(0, total - used));
        }
        return remainingByCourse;
    }

    private static String buildEnrollmentKey(Id studentId, Id courseId, Id termId) {
        return String.valueOf(studentId) + '-' + String.valueOf(courseId) + '-' + String.valueOf(termId);
    }
}
