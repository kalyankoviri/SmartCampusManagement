/**
 * @description Business logic service for placement eligibility evaluation,
 *              interview scheduling conflict validation, and job application
 *              status progression.
 * @author Smart Campus Engineering
 * @group Services
 */
public with sharing class PlacementService {

    private static final Map<String, Set<String>> ALLOWED_TRANSITIONS = new Map<String, Set<String>>{
        CampusConstants.APP_STATUS_APPLIED => new Set<String>{
            CampusConstants.APP_STATUS_SHORTLISTED,
            CampusConstants.APP_STATUS_ASSESSMENT,
            CampusConstants.APP_STATUS_REJECTED,
            CampusConstants.APP_STATUS_WITHDRAWN
        },
        CampusConstants.APP_STATUS_SHORTLISTED => new Set<String>{
            CampusConstants.APP_STATUS_ASSESSMENT,
            CampusConstants.APP_STATUS_INTERVIEW,
            CampusConstants.APP_STATUS_REJECTED,
            CampusConstants.APP_STATUS_WITHDRAWN
        },
        CampusConstants.APP_STATUS_ASSESSMENT => new Set<String>{
            CampusConstants.APP_STATUS_INTERVIEW,
            CampusConstants.APP_STATUS_SELECTED,
            CampusConstants.APP_STATUS_REJECTED,
            CampusConstants.APP_STATUS_WITHDRAWN
        },
        CampusConstants.APP_STATUS_INTERVIEW => new Set<String>{
            CampusConstants.APP_STATUS_SELECTED,
            CampusConstants.APP_STATUS_REJECTED,
            CampusConstants.APP_STATUS_WITHDRAWN
        },
        CampusConstants.APP_STATUS_SELECTED => new Set<String>(),
        CampusConstants.APP_STATUS_REJECTED => new Set<String>(),
        CampusConstants.APP_STATUS_WITHDRAWN => new Set<String>()
    };

    private static final Set<String> RESUME_REQUIRED_STATUSES = new Set<String>{
        CampusConstants.APP_STATUS_SHORTLISTED,
        CampusConstants.APP_STATUS_ASSESSMENT,
        CampusConstants.APP_STATUS_INTERVIEW,
        CampusConstants.APP_STATUS_SELECTED
    };

    /**
     * @description Retrieves currently open Job_Posting__c records wrapped as DTOs.
     * @param limitCount Maximum number of records to return.
     * @return List of CampusWrappers.PlacementWrapper DTOs.
     */
    public static List<CampusWrappers.PlacementWrapper> getOpenJobs(Integer limitCount) {
        List<Job_Posting__c> postings = CampusSelector.getOpenJobPostings(limitCount);
        List<CampusWrappers.PlacementWrapper> wrappers = new List<CampusWrappers.PlacementWrapper>();
        for (Job_Posting__c jp : postings) {
            wrappers.add(new CampusWrappers.PlacementWrapper(jp));
        }
        return wrappers;
    }

    /**
     * @description Retrieves Job_Application__c records for students wrapped as DTOs.
     * @param studentIds Set of Student__c Ids.
     * @return List of CampusWrappers.PlacementWrapper DTOs.
     */
    public static List<CampusWrappers.PlacementWrapper> getStudentApplications(Set<Id> studentIds) {
        List<Job_Application__c> apps = CampusSelector.getJobApplicationsByStudentIds(studentIds);
        List<CampusWrappers.PlacementWrapper> wrappers = new List<CampusWrappers.PlacementWrapper>();
        for (Job_Application__c app : apps) {
            wrappers.add(new CampusWrappers.PlacementWrapper(app));
        }
        return wrappers;
    }

    /**
     * @description Evaluates placement eligibility for a list of Job_Application__c records
     *              against their target Job_Posting__c requirements (open status, active partner,
     *              deadline, minimum CGPA, and passing year).
     * @param applications List of Job_Application__c records to evaluate.
     * @return Map of Job_Application__c Id to eligibility Boolean.
     */
    public static Map<Id, Boolean> evaluateEligibility(List<Job_Application__c> applications) {
        Map<Id, Boolean> eligibilityByAppId = new Map<Id, Boolean>();
        if (applications == null || applications.isEmpty()) {
            return eligibilityByAppId;
        }

        Set<Id> postingIds = new Set<Id>();
        for (Job_Application__c app : applications) {
            if (app.Job_Posting__c != null) {
                postingIds.add(app.Job_Posting__c);
            }
        }

        Map<Id, Job_Posting__c> postingMap = postingIds.isEmpty()
            ? new Map<Id, Job_Posting__c>()
            : new Map<Id, Job_Posting__c>([
                SELECT Id, Job_Status__c, Minimum_CGPA__c, Passing_Year__c,
                       Application_Deadline__c, Company__r.Partnership_Status__c
                FROM Job_Posting__c
                WHERE Id IN :postingIds
                WITH USER_MODE
            ]);

        for (Job_Application__c app : applications) {
            if (app.Id == null) {
                continue;
            }
            Job_Posting__c posting = postingMap.get(app.Job_Posting__c);
            eligibilityByAppId.put(app.Id, isApplicationEligible(app, posting));
        }
        return eligibilityByAppId;
    }

    /**
     * @description Evaluates whether a single Job_Application__c satisfies a Job_Posting__c.
     * @param app Job_Application__c record.
     * @param posting Target Job_Posting__c record (with Company__r.Partnership_Status__c).
     * @return True if eligible; false otherwise.
     */
    public static Boolean isApplicationEligible(Job_Application__c app, Job_Posting__c posting) {
        if (app == null || posting == null) {
            return false;
        }
        if (posting.Job_Status__c != CampusConstants.JOB_STATUS_OPEN) {
            return false;
        }
        if (posting.Company__r == null
            || posting.Company__r.Partnership_Status__c != CampusConstants.PARTNERSHIP_ACTIVE) {
            return false;
        }
        if (posting.Application_Deadline__c != null && Date.today() > posting.Application_Deadline__c) {
            return false;
        }
        if (posting.Minimum_CGPA__c != null
            && (app.CGPA__c == null || app.CGPA__c < posting.Minimum_CGPA__c)) {
            return false;
        }
        if (posting.Passing_Year__c != null
            && (app.Graduation_Year__c == null || app.Graduation_Year__c != posting.Passing_Year__c)) {
            return false;
        }
        return true;
    }

    /**
     * @description Validates Interview__c records for time sequence, active job application
     *              status, and overlapping interview slots for the same application/date.
     * @param interviews List of Interview__c records to validate.
     */
    public static void validateInterviewSchedules(List<Interview__c> interviews) {
        if (interviews == null || interviews.isEmpty()) {
            return;
        }

        Set<Id> appIds = new Set<Id>();
        Set<Date> interviewDates = new Set<Date>();

        for (Interview__c iv : interviews) {
            if (iv.Job_Application__c == null || iv.Interview_Date__c == null
                || iv.Start_Time__c == null || iv.End_Time__c == null) {
                throw new CampusException.ValidationException(
                    'Job Application, Interview Date, Start Time, and End Time are required.'
                );
            }
            if (iv.End_Time__c <= iv.Start_Time__c) {
                throw new CampusException.ValidationException(
                    'Interview End Time must be later than Start Time.'
                );
            }
            appIds.add(iv.Job_Application__c);
            interviewDates.add(iv.Interview_Date__c);
        }

        Map<Id, Job_Application__c> appMap = new Map<Id, Job_Application__c>([
            SELECT Id, Application_Status__c
            FROM Job_Application__c
            WHERE Id IN :appIds
            WITH USER_MODE
        ]);

        for (Interview__c iv : interviews) {
            Job_Application__c app = appMap.get(iv.Job_Application__c);
            if (app == null
                || app.Application_Status__c == CampusConstants.APP_STATUS_REJECTED
                || app.Application_Status__c == CampusConstants.APP_STATUS_WITHDRAWN) {
                throw new CampusException.ValidationException(
                    'Interviews cannot be scheduled for rejected or withdrawn job applications.'
                );
            }
        }

        List<Interview__c> existingInterviews = [
            SELECT Id, Job_Application__c, Interview_Date__c, Start_Time__c, End_Time__c,
                   Interview_Status__c
            FROM Interview__c
            WHERE Job_Application__c IN :appIds
              AND Interview_Date__c IN :interviewDates
              AND Interview_Status__c NOT IN (
                  :CampusConstants.INTERVIEW_STATUS_CANCELLED,
                  :CampusConstants.INTERVIEW_STATUS_RESCHEDULED
              )
            WITH USER_MODE
        ];

        for (Integer i = 0; i < interviews.size(); i++) {
            Interview__c current = interviews[i];
            if (!isActiveInterview(current)) {
                continue;
            }
            for (Interview__c other : existingInterviews) {
                if (other.Id != current.Id
                    && other.Job_Application__c == current.Job_Application__c
                    && other.Interview_Date__c == current.Interview_Date__c
                    && interviewTimesOverlap(current, other)) {
                    throw new CampusException.ValidationException(
                        'An overlapping interview is already scheduled for this application.'
                    );
                }
            }
            for (Integer j = i + 1; j < interviews.size(); j++) {
                Interview__c peer = interviews[j];
                if (isActiveInterview(peer)
                    && current.Job_Application__c == peer.Job_Application__c
                    && current.Interview_Date__c == peer.Interview_Date__c
                    && interviewTimesOverlap(current, peer)) {
                    throw new CampusException.ValidationException(
                        'Overlapping interview schedules detected in the submitted batch.'
                    );
                }
            }
        }
    }

    /**
     * @description Transitions Job_Application__c records through valid placement stages
     *              in bulk, enforcing transition rules and resume requirements.
     * @param targetStatusByAppId Map of Job_Application__c Id to target Application_Status__c.
     * @return List of updated Job_Application__c records.
     */
    public static List<Job_Application__c> progressApplicationStatus(
        Map<Id, String> targetStatusByAppId
    ) {
        if (targetStatusByAppId == null || targetStatusByAppId.isEmpty()) {
            return new List<Job_Application__c>();
        }

        List<Job_Application__c> apps = [
            SELECT Id, Student__c, Application_Status__c, Resume_URL__c, Status_Date__c
            FROM Job_Application__c
            WHERE Id IN :targetStatusByAppId.keySet()
            WITH USER_MODE
        ];
        if (apps.isEmpty()) {
            return new List<Job_Application__c>();
        }

        List<Job_Application__c> toUpdate = new List<Job_Application__c>();
        for (Job_Application__c app : apps) {
            String targetStatus = targetStatusByAppId.get(app.Id);
            if (String.isBlank(targetStatus)) {
                throw new CampusException.ValidationException('Target application status is required.');
            }
            if (app.Application_Status__c == targetStatus) {
                continue;
            }
            Set<String> allowed = ALLOWED_TRANSITIONS.get(app.Application_Status__c);
            if (allowed == null || !allowed.contains(targetStatus)) {
                throw new CampusException.ValidationException(
                    'Invalid application status transition from '
                    + app.Application_Status__c + ' to ' + targetStatus + '.'
                );
            }
            if (RESUME_REQUIRED_STATUSES.contains(targetStatus) && String.isBlank(app.Resume_URL__c)) {
                throw new CampusException.ValidationException(
                    'Resume URL is required before advancing application to ' + targetStatus + '.'
                );
            }

            toUpdate.add(new Job_Application__c(
                Id = app.Id,
                Application_Status__c = targetStatus,
                Status_Date__c = Date.today()
            ));
        }

        if (toUpdate.isEmpty()) {
            return new List<Job_Application__c>();
        }

        List<SObject> sanitized = CampusSecurityUtil.enforceUpdatable(toUpdate);
        update sanitized;
        CampusLogger.info(
            'PlacementService.progressApplicationStatus',
            'Progressed ' + sanitized.size() + ' job application(s).'
        );
        return (List<Job_Application__c>) sanitized;
    }

    /**
     * @description After-trigger helper that sends Placement notifications to students
     *              when Job_Application__c.Application_Status__c changes.
     * @param newApps List of updated Job_Application__c records.
     * @param oldMap Map of prior Job_Application__c records.
     */
    public static void notifyApplicationStatusChanges(
        List<Job_Application__c> newApps,
        Map<Id, Job_Application__c> oldMap
    ) {
        if (newApps == null || newApps.isEmpty() || oldMap == null) {
            return;
        }
        List<Notification__c> notifications = new List<Notification__c>();
        for (Job_Application__c app : newApps) {
            Job_Application__c oldApp = oldMap.get(app.Id);
            if (oldApp != null
                && app.Application_Status__c != oldApp.Application_Status__c
                && app.Student__c != null) {
                notifications.add(new Notification__c(
                    Name = 'Placement Status Update',
                    Student__c = app.Student__c,
                    Notification_Title__c = 'Application Status Updated',
                    Message__c = 'Your job application status has been updated to '
                        + app.Application_Status__c + '.',
                    Channel__c = CampusConstants.NOTIFICATION_CHANNEL_IN_APP,
                    Notification_Type__c = CampusConstants.NOTIFICATION_TYPE_PLACEMENT,
                    Priority__c = app.Application_Status__c == CampusConstants.APP_STATUS_SELECTED
                        ? CampusConstants.NOTIFICATION_PRIORITY_HIGH
                        : CampusConstants.NOTIFICATION_PRIORITY_NORMAL,
                    Status__c = CampusConstants.NOTIFICATION_STATUS_SENT,
                    Sent_Date__c = Datetime.now().addSeconds(-1)
                ));
            }
        }
        if (!notifications.isEmpty()) {
            CampusLogger.logToNotifications(notifications);
        }
    }

    private static Boolean isActiveInterview(Interview__c iv) {
        return iv.Interview_Status__c != CampusConstants.INTERVIEW_STATUS_CANCELLED
            && iv.Interview_Status__c != CampusConstants.INTERVIEW_STATUS_RESCHEDULED;
    }

    private static Boolean interviewTimesOverlap(Interview__c a, Interview__c b) {
        return a.Start_Time__c < b.End_Time__c && b.Start_Time__c < a.End_Time__c;
    }
}
