/**
 * @description Business logic service for examination schedule conflict/date validation,
 *              marks-to-grade and GPA calculation, and bulkified result publishing.
 * @author Smart Campus Engineering
 * @group Services
 */
public with sharing class ExaminationResultService {

    /**
     * @description Retrieves exam results for students wrapped as DTOs.
     * @param studentIds Set of Student__c Ids.
     * @param publishedOnly When true, returns only published results.
     * @return List of CampusWrappers.ExamResultWrapper DTOs.
     */
    public static List<CampusWrappers.ExamResultWrapper> getStudentResults(
        Set<Id> studentIds,
        Boolean publishedOnly
    ) {
        List<Exam_Result__c> results = CampusSelector.getExamResultsByStudentIds(
            studentIds,
            publishedOnly
        );
        List<CampusWrappers.ExamResultWrapper> wrappers = new List<CampusWrappers.ExamResultWrapper>();
        for (Exam_Result__c res : results) {
            wrappers.add(new CampusWrappers.ExamResultWrapper(res));
        }
        return wrappers;
    }

    /**
     * @description Validates Examination__c records for time sequence, marks bounds,
     *              academic term date window, and overlapping schedules for the same subject.
     * @param examinations List of Examination__c records to validate.
     */
    public static void validateExamSchedules(List<Examination__c> examinations) {
        if (examinations == null || examinations.isEmpty()) {
            return;
        }

        Set<Id> subjectIds = new Set<Id>();
        Set<Id> termIds = new Set<Id>();
        Set<Date> examDates = new Set<Date>();

        for (Examination__c exam : examinations) {
            if (exam.Exam_Date__c == null || exam.Start_Time__c == null || exam.End_Time__c == null) {
                throw new CampusException.ValidationException(
                    'Exam Date, Start Time, and End Time are required.'
                );
            }
            if (exam.End_Time__c <= exam.Start_Time__c) {
                throw new CampusException.ValidationException(
                    'Exam End Time must be later than Start Time.'
                );
            }
            if (exam.Maximum_Marks__c != null && exam.Passing_Marks__c != null
                && exam.Passing_Marks__c > exam.Maximum_Marks__c) {
                throw new CampusException.ValidationException(
                    'Passing Marks cannot exceed Maximum Marks.'
                );
            }
            if (exam.Course_Subject__c != null) {
                subjectIds.add(exam.Course_Subject__c);
            }
            if (exam.Academic_Term__c != null) {
                termIds.add(exam.Academic_Term__c);
            }
            examDates.add(exam.Exam_Date__c);
        }

        Map<Id, Academic_Term__c> termMap = termIds.isEmpty()
            ? new Map<Id, Academic_Term__c>()
            : new Map<Id, Academic_Term__c>([
                SELECT Id, Name, Start_Date__c, End_Date__c, Status__c
                FROM Academic_Term__c
                WHERE Id IN :termIds
                WITH USER_MODE
            ]);

        for (Examination__c exam : examinations) {
            if (exam.Academic_Term__c != null && termMap.containsKey(exam.Academic_Term__c)) {
                Academic_Term__c term = termMap.get(exam.Academic_Term__c);
                if (term.Status__c == CampusConstants.TERM_STATUS_CANCELLED) {
                    throw new CampusException.ValidationException(
                        'Examinations cannot be scheduled in a cancelled academic term.'
                    );
                }
                if ((term.Start_Date__c != null && exam.Exam_Date__c < term.Start_Date__c)
                    || (term.End_Date__c != null && exam.Exam_Date__c > term.End_Date__c)) {
                    throw new CampusException.ValidationException(
                        'Exam Date must fall within the Academic Term date range.'
                    );
                }
            }
        }

        List<Examination__c> existingExams = subjectIds.isEmpty()
            ? new List<Examination__c>()
            : [
                SELECT Id, Course_Subject__c, Exam_Date__c, Start_Time__c, End_Time__c
                FROM Examination__c
                WHERE Course_Subject__c IN :subjectIds
                  AND Exam_Date__c IN :examDates
                  AND Exam_Status__c NOT IN (
                      :CampusConstants.EXAM_STATUS_CANCELLED,
                      :CampusConstants.EXAM_STATUS_POSTPONED
                  )
                WITH USER_MODE
            ];

        for (Integer i = 0; i < examinations.size(); i++) {
            Examination__c current = examinations[i];
            if (!isActiveSchedule(current)) {
                continue;
            }
            for (Examination__c other : existingExams) {
                if (other.Id != current.Id
                    && other.Course_Subject__c == current.Course_Subject__c
                    && other.Exam_Date__c == current.Exam_Date__c
                    && timesOverlap(current, other)) {
                    throw new CampusException.ValidationException(
                        'Another examination for this subject is already scheduled during this time.'
                    );
                }
            }
            for (Integer j = i + 1; j < examinations.size(); j++) {
                Examination__c peer = examinations[j];
                if (isActiveSchedule(peer)
                    && current.Course_Subject__c == peer.Course_Subject__c
                    && current.Exam_Date__c == peer.Exam_Date__c
                    && timesOverlap(current, peer)) {
                    throw new CampusException.ValidationException(
                        'Conflicting examination schedules detected in the submitted batch.'
                    );
                }
            }
        }
    }

    /**
     * @description Calculates the letter grade aligned with Exam_Result__c.Grade__c formula.
     * @param marksObtained Marks scored by the student.
     * @param maximumMarks Maximum possible marks for the examination.
     * @return Letter grade (A+, A, B, C, D, or F).
     */
    public static String calculateGrade(Decimal marksObtained, Decimal maximumMarks) {
        if (maximumMarks == null || maximumMarks <= 0 || marksObtained == null
            || marksObtained < 0 || marksObtained > maximumMarks) {
            throw new CampusException.ValidationException(
                'Invalid marks: Marks Obtained must be between 0 and Maximum Marks.'
            );
        }
        Decimal pct = (marksObtained / maximumMarks) * 100;
        if (pct >= 90) {
            return 'A+';
        }
        if (pct >= 80) {
            return 'A';
        }
        if (pct >= 70) {
            return 'B';
        }
        if (pct >= 60) {
            return 'C';
        }
        if (pct >= 40) {
            return 'D';
        }
        return 'F';
    }

    /**
     * @description Converts a letter grade to a 10-point GPA scale value.
     * @param grade Letter grade (A+, A, B, C, D, F).
     * @return Grade points between 0.0 and 10.0.
     */
    public static Decimal calculateGradePoints(String grade) {
        if (grade == 'A+') {
            return 10.0;
        }
        if (grade == 'A') {
            return 9.0;
        }
        if (grade == 'B') {
            return 8.0;
        }
        if (grade == 'C') {
            return 7.0;
        }
        if (grade == 'D') {
            return 6.0;
        }
        return 0.0;
    }

    /**
     * @description Computes the average 10-point GPA across all published Exam_Result__c
     *              records for each requested student.
     * @param studentIds Set of Student__c Ids.
     * @return Map of Student__c Id to calculated GPA (rounded to 2 decimal places).
     */
    public static Map<Id, Decimal> calculateStudentGPA(Set<Id> studentIds) {
        Map<Id, Decimal> gpaByStudent = new Map<Id, Decimal>();
        if (studentIds == null || studentIds.isEmpty()) {
            return gpaByStudent;
        }

        Map<Id, Decimal> totalPointsByStudent = new Map<Id, Decimal>();
        Map<Id, Integer> countByStudent = new Map<Id, Integer>();

        for (Exam_Result__c res : CampusSelector.getExamResultsByStudentIds(studentIds, true)) {
            if (res.Marks_Obtained__c == null || res.Maximum_Marks__c == null || res.Maximum_Marks__c <= 0) {
                continue;
            }
            String grade = String.isNotBlank(res.Grade__c)
                ? res.Grade__c
                : calculateGrade(res.Marks_Obtained__c, res.Maximum_Marks__c);
            Decimal pts = calculateGradePoints(grade);

            Decimal runningTotal = totalPointsByStudent.containsKey(res.Student__c)
                ? totalPointsByStudent.get(res.Student__c)
                : 0;
            totalPointsByStudent.put(res.Student__c, runningTotal + pts);

            Integer runningCount = countByStudent.containsKey(res.Student__c)
                ? countByStudent.get(res.Student__c)
                : 0;
            countByStudent.put(res.Student__c, runningCount + 1);
        }

        for (Id sid : studentIds) {
            Integer cnt = countByStudent.containsKey(sid) ? countByStudent.get(sid) : 0;
            if (cnt == 0) {
                gpaByStudent.put(sid, 0.0);
            } else {
                Decimal gpa = totalPointsByStudent.get(sid) / Decimal.valueOf(cnt);
                gpaByStudent.put(sid, gpa.setScale(2, RoundingMode.HALF_UP));
            }
        }
        return gpaByStudent;
    }

    /**
     * @description Publishes Exam_Result__c records in bulk, stamps Result_Date__c,
     *              and creates Notification__c alerts for affected students.
     * @param examResultIds Set of Exam_Result__c Ids to publish.
     * @return List of updated Exam_Result__c records.
     */
    public static List<Exam_Result__c> publishResults(Set<Id> examResultIds) {
        if (examResultIds == null || examResultIds.isEmpty()) {
            return new List<Exam_Result__c>();
        }

        List<Exam_Result__c> results = [
            SELECT Id, Student__c, Examination__c, Examination__r.Name,
                   Marks_Obtained__c, Maximum_Marks__c, Published__c, Result_Date__c
            FROM Exam_Result__c
            WHERE Id IN :examResultIds
            WITH USER_MODE
        ];
        if (results.isEmpty()) {
            return new List<Exam_Result__c>();
        }

        List<Exam_Result__c> toUpdate = new List<Exam_Result__c>();
        for (Exam_Result__c res : results) {
            if (res.Marks_Obtained__c == null || res.Maximum_Marks__c == null || res.Maximum_Marks__c <= 0) {
                throw new CampusException.ValidationException(
                    'Cannot publish exam result without valid Marks Obtained and Maximum Marks.'
                );
            }
            if (!res.Published__c) {
                toUpdate.add(new Exam_Result__c(
                    Id = res.Id,
                    Published__c = true,
                    Result_Date__c = res.Result_Date__c != null ? res.Result_Date__c : Date.today()
                ));
            }
        }

        if (toUpdate.isEmpty()) {
            return new List<Exam_Result__c>();
        }

        List<SObject> sanitized = CampusSecurityUtil.enforceUpdatable(toUpdate);
        update sanitized;
        CampusLogger.info(
            'ExaminationResultService.publishResults',
            'Published ' + sanitized.size() + ' exam result(s).'
        );
        return (List<Exam_Result__c>) sanitized;
    }

    /**
     * @description After-trigger helper that creates Examination notifications for students
     *              when Exam_Result__c.Published__c transitions to true.
     * @param newResults List of new/updated Exam_Result__c records.
     * @param oldMap Map of prior Exam_Result__c records (null on insert).
     */
    public static void notifyPublishedResults(
        List<Exam_Result__c> newResults,
        Map<Id, Exam_Result__c> oldMap
    ) {
        if (newResults == null || newResults.isEmpty()) {
            return;
        }
        List<Notification__c> notifications = new List<Notification__c>();
        for (Exam_Result__c res : newResults) {
            Boolean wasPublished = oldMap != null && oldMap.containsKey(res.Id)
                ? oldMap.get(res.Id).Published__c
                : false;
            if (res.Published__c && !wasPublished && res.Student__c != null) {
                notifications.add(new Notification__c(
                    Name = 'Exam Result Published',
                    Student__c = res.Student__c,
                    Notification_Title__c = 'Exam Result Published',
                    Message__c = 'Your examination result has been published. Please check your academic portal for marks and grade.',
                    Channel__c = CampusConstants.NOTIFICATION_CHANNEL_IN_APP,
                    Notification_Type__c = CampusConstants.NOTIFICATION_TYPE_EXAMINATION,
                    Priority__c = CampusConstants.NOTIFICATION_PRIORITY_NORMAL,
                    Status__c = CampusConstants.NOTIFICATION_STATUS_SENT,
                    Sent_Date__c = Datetime.now().addSeconds(-1)
                ));
            }
        }
        if (!notifications.isEmpty()) {
            CampusLogger.logToNotifications(notifications);
        }
    }

    private static Boolean isActiveSchedule(Examination__c exam) {
        return exam.Course_Subject__c != null
            && exam.Exam_Date__c != null
            && exam.Start_Time__c != null
            && exam.End_Time__c != null
            && exam.Exam_Status__c != CampusConstants.EXAM_STATUS_CANCELLED
            && exam.Exam_Status__c != CampusConstants.EXAM_STATUS_POSTPONED;
    }

    private static Boolean timesOverlap(Examination__c a, Examination__c b) {
        return a.Start_Time__c < b.End_Time__c && b.Start_Time__c < a.End_Time__c;
    }
}
