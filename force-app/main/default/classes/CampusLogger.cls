/**
 * @description Structured logging utility for Smart Campus Management with governor-limit
 *              telemetry and safe Notification__c persistence.
 *              Logging methods never throw unhandled exceptions to callers.
 * @author Smart Campus Engineering
 * @group Foundation
 */
public with sharing class CampusLogger {

    /**
     * @description Supported log severity levels.
     */
    public enum LogLevel {
        DEBUG,
        INFO,
        WARN,
        ERROR
    }

    @TestVisible
    private static List<Notification__c> pendingNotifications = new List<Notification__c>();

    /**
     * @description Logs a debug message with governor-limit telemetry.
     * @param source Class or method name originating the log.
     * @param message Log message body.
     */
    public static void debug(String source, String message) {
        log(LogLevel.DEBUG, source, message);
    }

    /**
     * @description Logs an informational message with governor-limit telemetry.
     * @param source Class or method name originating the log.
     * @param message Log message body.
     */
    public static void info(String source, String message) {
        log(LogLevel.INFO, source, message);
    }

    /**
     * @description Logs a warning message with governor-limit telemetry.
     * @param source Class or method name originating the log.
     * @param message Log message body.
     */
    public static void warn(String source, String message) {
        log(LogLevel.WARN, source, message);
    }

    /**
     * @description Logs an error message with governor-limit telemetry.
     * @param source Class or method name originating the log.
     * @param message Log message body.
     */
    public static void error(String source, String message) {
        log(LogLevel.ERROR, source, message);
    }

    /**
     * @description Emits a structured log entry to System.debug with governor-limit telemetry.
     * @param level Severity level.
     * @param source Class or method name originating the log.
     * @param message Log message body.
     */
    public static void log(LogLevel level, String source, String message) {
        LogLevel effectiveLevel = level != null ? level : LogLevel.INFO;
        String formatted = formatLogEntry(effectiveLevel, source, message);
        System.debug(toSystemLoggingLevel(effectiveLevel), formatted);
    }

    /**
     * @description Logs an exception with type, message, stack trace, and governor telemetry.
     * @param source Class or method name where the exception was caught.
     * @param ex Caught exception instance.
     */
    public static void logException(String source, Exception ex) {
        if (ex == null) {
            log(LogLevel.ERROR, source, 'Null exception passed to logException.');
            return;
        }
        String details = ex.getTypeName() + ': ' + ex.getMessage()
            + ' | StackTrace: ' + ex.getStackTraceString();
        log(LogLevel.ERROR, source, details);
    }

    /**
     * @description Returns a formatted summary of current Apex governor-limit usage.
     * @return Human-readable governor-limit telemetry string.
     */
    public static String getGovernorLimitSummary() {
        return 'SOQL=' + Limits.getQueries() + '/' + Limits.getLimitQueries()
            + ', Rows=' + Limits.getQueryRows() + '/' + Limits.getLimitQueryRows()
            + ', DML=' + Limits.getDmlStatements() + '/' + Limits.getLimitDmlStatements()
            + ', DmlRows=' + Limits.getDmlRows() + '/' + Limits.getLimitDmlRows()
            + ', CPU=' + Limits.getCpuTime() + '/' + Limits.getLimitCpuTime() + 'ms'
            + ', Heap=' + Limits.getHeapSize() + '/' + Limits.getLimitHeapSize() + 'B';
    }

    /**
     * @description Queues a Notification__c record for bulkified insertion via flushNotifications().
     *              At least one of studentId or facultyId must be provided to satisfy
     *              Notification__c validation rules.
     * @param studentId Target Student__c Id (optional if facultyId is provided).
     * @param facultyId Target Faculty__c Id (optional if studentId is provided).
     * @param title Notification title (minimum 5 characters enforced).
     * @param message Notification message (minimum 10 characters enforced).
     * @param priority Notification priority picklist value (defaults to Normal).
     */
    public static void addPendingNotification(
        Id studentId,
        Id facultyId,
        String title,
        String message,
        String priority
    ) {
        Notification__c notif = buildNotification(studentId, facultyId, title, message, priority);
        if (notif != null) {
            pendingNotifications.add(notif);
        }
    }

    /**
     * @description Safely inserts a single Notification__c log record if a valid recipient is
     *              supplied, otherwise falls back to System.debug without throwing.
     * @param studentId Target Student__c Id.
     * @param facultyId Target Faculty__c Id.
     * @param title Notification title.
     * @param message Notification message.
     * @param priority Notification priority picklist value.
     */
    public static void logToNotification(
        Id studentId,
        Id facultyId,
        String title,
        String message,
        String priority
    ) {
        Notification__c notif = buildNotification(studentId, facultyId, title, message, priority);
        if (notif == null) {
            warn('CampusLogger.logToNotification', 'Skipped Notification__c insert: no recipient supplied. Message=' + message);
            return;
        }
        logToNotifications(new List<Notification__c>{ notif });
    }

    /**
     * @description Flushes all queued Notification__c records in bulk and clears the buffer.
     */
    public static void flushNotifications() {
        if (pendingNotifications.isEmpty()) {
            return;
        }
        List<Notification__c> toInsert = pendingNotifications.clone();
        pendingNotifications.clear();
        logToNotifications(toInsert);
    }

    /**
     * @description Safely inserts a list of Notification__c records using partial success,
     *              logging any DML or security failures to System.debug without throwing.
     * @param notifications List of Notification__c records to insert.
     */
    public static void logToNotifications(List<Notification__c> notifications) {
        if (notifications == null || notifications.isEmpty()) {
            return;
        }
        try {
            if (!Schema.sObjectType.Notification__c.isCreateable()) {
                warn('CampusLogger.logToNotifications', 'Current user lacks create access on Notification__c.');
                return;
            }
            List<SObject> sanitized = Security.stripInaccessible(
                AccessType.CREATABLE,
                notifications
            ).getRecords();
            Database.SaveResult[] results = Database.insert(sanitized, false);
            for (Database.SaveResult sr : results) {
                if (!sr.isSuccess()) {
                    for (Database.Error err : sr.getErrors()) {
                        warn('CampusLogger.logToNotifications', 'Notification insert error: ' + err.getMessage());
                    }
                }
            }
        } catch (Exception ex) {
            logException('CampusLogger.logToNotifications', ex);
        }
    }

    private static Notification__c buildNotification(
        Id studentId,
        Id facultyId,
        String title,
        String message,
        String priority
    ) {
        if (studentId == null && facultyId == null) {
            return null;
        }
        String safeTitle = String.isBlank(title) ? 'System Alert' : title.trim();
        if (safeTitle.length() < 5) {
            safeTitle = (safeTitle + ' Alert').rightPad(5);
        }
        String safeMsg = String.isBlank(message) ? 'System event logged.' : message.trim();
        if (safeMsg.length() < 10) {
            safeMsg = safeMsg.rightPad(10, '.');
        }
        String safePriority = String.isBlank(priority)
            ? CampusConstants.NOTIFICATION_PRIORITY_NORMAL
            : priority;

        return new Notification__c(
            Name = safeTitle.left(80),
            Student__c = studentId,
            Faculty__c = facultyId,
            Notification_Title__c = safeTitle.left(255),
            Message__c = safeMsg,
            Channel__c = CampusConstants.NOTIFICATION_CHANNEL_IN_APP,
            Notification_Type__c = CampusConstants.NOTIFICATION_TYPE_SYSTEM,
            Priority__c = safePriority,
            Status__c = CampusConstants.NOTIFICATION_STATUS_SENT,
            Sent_Date__c = Datetime.now().addSeconds(-1)
        );
    }

    private static String formatLogEntry(LogLevel level, String source, String message) {
        String safeSource = String.isBlank(source) ? 'UnknownSource' : source;
        String safeMessage = String.isBlank(message) ? '' : message;
        return '[' + level.name() + '] '
            + '[' + Datetime.now().formatGmt('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'') + '] '
            + '[User:' + UserInfo.getUserId() + '] '
            + '[' + safeSource + '] '
            + safeMessage
            + ' | Telemetry={' + getGovernorLimitSummary() + '}';
    }

    private static System.LoggingLevel toSystemLoggingLevel(LogLevel level) {
        if (level == LogLevel.ERROR) {
            return System.LoggingLevel.ERROR;
        }
        if (level == LogLevel.WARN) {
            return System.LoggingLevel.WARN;
        }
        if (level == LogLevel.INFO) {
            return System.LoggingLevel.INFO;
        }
        return System.LoggingLevel.DEBUG;
    }
}
