/**
 * @description Centralized constants for Smart Campus Management covering picklist values,
 *              permission set/role names, and governor/application limits.
 *              All values are aligned with object field metadata in force-app/main/default/objects/.
 * @author Smart Campus Engineering
 * @group Foundation
 */
public with sharing class CampusConstants {

    // -------------------------------------------------------------------------
    // Student & Faculty Constants
    // -------------------------------------------------------------------------
    public static final String STUDENT_STATUS_ACTIVE = 'Active';
    public static final String STUDENT_STATUS_INACTIVE = 'Inactive';
    public static final String STUDENT_STATUS_GRADUATED = 'Graduated';
    public static final String STUDENT_STATUS_SUSPENDED = 'Suspended';

    public static final String GENDER_MALE = 'Male';
    public static final String GENDER_FEMALE = 'Female';
    public static final String GENDER_OTHERS = 'Others';

    public static final String FACULTY_STATUS_ACTIVE = 'Active';
    public static final String FACULTY_STATUS_INACTIVE = 'Inactive';

    public static final String DESIGNATION_PROFESSOR = 'Professor';
    public static final String DESIGNATION_ASSOCIATE_PROFESSOR = 'Associate Professor';
    public static final String DESIGNATION_ASSISTANT_PROFESSOR = 'Assistant Professor';
    public static final String DESIGNATION_LECTURER = 'Lecturer';

    // -------------------------------------------------------------------------
    // Department, Course & Academic Term Constants
    // -------------------------------------------------------------------------
    public static final String STATUS_ACTIVE = 'Active';
    public static final String STATUS_INACTIVE = 'Inactive';
    public static final String STATUS_DISCONTINUED = 'Discontinued';

    public static final String COURSE_LEVEL_UG = 'Undergraduate';
    public static final String COURSE_LEVEL_PG = 'Postgraduate';
    public static final String COURSE_LEVEL_DIPLOMA = 'Diploma';
    public static final String COURSE_LEVEL_CERTIFICATE = 'Certificate';

    public static final String TERM_STATUS_UPCOMING = 'Upcoming';
    public static final String TERM_STATUS_ONGOING = 'Ongoing';
    public static final String TERM_STATUS_COMPLETED = 'Completed';
    public static final String TERM_STATUS_CANCELLED = 'Cancelled';

    // -------------------------------------------------------------------------
    // Enrollment, Schedule & Attendance Constants
    // -------------------------------------------------------------------------
    public static final String ENROLLMENT_STATUS_APPLIED = 'Applied';
    public static final String ENROLLMENT_STATUS_CONFIRMED = 'Confirmed';
    public static final String ENROLLMENT_STATUS_IN_PROGRESS = 'In Progress';
    public static final String ENROLLMENT_STATUS_COMPLETED = 'Completed';
    public static final String ENROLLMENT_STATUS_CANCELLED = 'Cancelled';
    public static final String ENROLLMENT_STATUS_WITHDRAWN = 'Withdrawn';

    public static final String ENROLLMENT_TYPE_REGULAR = 'Regular';
    public static final String ENROLLMENT_TYPE_LATERAL = 'Lateral Entry';
    public static final String ENROLLMENT_TYPE_TRANSFER = 'Transfer';

    public static final String SCHEDULE_STATUS_SCHEDULED = 'Scheduled';
    public static final String SCHEDULE_STATUS_COMPLETED = 'Completed';
    public static final String SCHEDULE_STATUS_CANCELLED = 'Cancelled';
    public static final String SCHEDULE_STATUS_RESCHEDULED = 'Rescheduled';

    public static final String ATTENDANCE_PRESENT = 'Present';
    public static final String ATTENDANCE_ABSENT = 'Absent';
    public static final String ATTENDANCE_LATE = 'Late';
    public static final String ATTENDANCE_HALF_DAY = 'Half Day';
    public static final String ATTENDANCE_EXCUSED = 'Excused';

    public static final String ATTENDANCE_METHOD_MANUAL = 'Manual';
    public static final String ATTENDANCE_METHOD_QR = 'QR Code';
    public static final String ATTENDANCE_METHOD_BIOMETRIC = 'Biometric';
    public static final String ATTENDANCE_METHOD_RFID = 'RFID';

    // -------------------------------------------------------------------------
    // Examination Constants
    // -------------------------------------------------------------------------
    public static final String EXAM_STATUS_SCHEDULED = 'Scheduled';
    public static final String EXAM_STATUS_ONGOING = 'Ongoing';
    public static final String EXAM_STATUS_COMPLETED = 'Completed';
    public static final String EXAM_STATUS_CANCELLED = 'Cancelled';
    public static final String EXAM_STATUS_POSTPONED = 'Postponed';

    // -------------------------------------------------------------------------
    // Fee & Payment Constants
    // -------------------------------------------------------------------------
    public static final String FEE_STATUS_PENDING = 'Pending';
    public static final String FEE_STATUS_PARTIALLY_PAID = 'Partially Paid';
    public static final String FEE_STATUS_PAID = 'Paid';
    public static final String FEE_STATUS_OVERDUE = 'Overdue';
    public static final String FEE_STATUS_WAIVED = 'Waived';

    public static final String PAYMENT_STATUS_INITIATED = 'Initiated';
    public static final String PAYMENT_STATUS_PENDING = 'Pending';
    public static final String PAYMENT_STATUS_SUCCESSFUL = 'Successful';
    public static final String PAYMENT_STATUS_FAILED = 'Failed';
    public static final String PAYMENT_STATUS_REFUNDED = 'Refunded';

    public static final String PAYMENT_METHOD_CASH = 'Cash';
    public static final String PAYMENT_METHOD_CREDIT_CARD = 'Credit Card';
    public static final String PAYMENT_METHOD_DEBIT_CARD = 'Debit Card';
    public static final String PAYMENT_METHOD_UPI = 'UPI';
    public static final String PAYMENT_METHOD_NET_BANKING = 'Net Banking';
    public static final String PAYMENT_METHOD_BANK_TRANSFER = 'Bank Transfer';
    public static final String PAYMENT_METHOD_CHEQUE = 'Cheque';

    // -------------------------------------------------------------------------
    // Placement Constants
    // -------------------------------------------------------------------------
    public static final String PARTNERSHIP_ACTIVE = 'Active';
    public static final String PARTNERSHIP_INACTIVE = 'Inactive';
    public static final String PARTNERSHIP_PENDING = 'Pending Approval';
    public static final String PARTNERSHIP_BLACKLISTED = 'Blacklisted';

    public static final String JOB_STATUS_DRAFT = 'Draft';
    public static final String JOB_STATUS_OPEN = 'Open';
    public static final String JOB_STATUS_CLOSED = 'Closed';
    public static final String JOB_STATUS_CANCELLED = 'Cancelled';
    public static final String JOB_STATUS_ON_HOLD = 'On Hold';

    public static final String APP_STATUS_APPLIED = 'Applied';
    public static final String APP_STATUS_SHORTLISTED = 'Shortlisted';
    public static final String APP_STATUS_ASSESSMENT = 'Assessment';
    public static final String APP_STATUS_INTERVIEW = 'Interview';
    public static final String APP_STATUS_SELECTED = 'Selected';
    public static final String APP_STATUS_REJECTED = 'Rejected';
    public static final String APP_STATUS_WITHDRAWN = 'Withdrawn';

    public static final String INTERVIEW_STATUS_SCHEDULED = 'Scheduled';
    public static final String INTERVIEW_STATUS_COMPLETED = 'Completed';
    public static final String INTERVIEW_STATUS_CANCELLED = 'Cancelled';
    public static final String INTERVIEW_STATUS_RESCHEDULED = 'Rescheduled';

    public static final String INTERVIEW_RESULT_PENDING = 'Pending';
    public static final String INTERVIEW_RESULT_PASSED = 'Passed';
    public static final String INTERVIEW_RESULT_FAILED = 'Failed';
    public static final String INTERVIEW_RESULT_ON_HOLD = 'On Hold';

    // -------------------------------------------------------------------------
    // Notification Constants
    // -------------------------------------------------------------------------
    public static final String NOTIFICATION_CHANNEL_IN_APP = 'In-App';
    public static final String NOTIFICATION_CHANNEL_EMAIL = 'Email';
    public static final String NOTIFICATION_CHANNEL_SMS = 'SMS';

    public static final String NOTIFICATION_TYPE_GENERAL = 'General';
    public static final String NOTIFICATION_TYPE_ACADEMIC = 'Academic';
    public static final String NOTIFICATION_TYPE_ATTENDANCE = 'Attendance';
    public static final String NOTIFICATION_TYPE_EXAMINATION = 'Examination';
    public static final String NOTIFICATION_TYPE_FEES = 'Fees';
    public static final String NOTIFICATION_TYPE_PLACEMENT = 'Placement';
    public static final String NOTIFICATION_TYPE_SYSTEM = 'System';

    public static final String NOTIFICATION_PRIORITY_LOW = 'Low';
    public static final String NOTIFICATION_PRIORITY_NORMAL = 'Normal';
    public static final String NOTIFICATION_PRIORITY_HIGH = 'High';
    public static final String NOTIFICATION_PRIORITY_URGENT = 'Urgent';

    public static final String NOTIFICATION_STATUS_DRAFT = 'Draft';
    public static final String NOTIFICATION_STATUS_SENT = 'Sent';
    public static final String NOTIFICATION_STATUS_READ = 'Read';
    public static final String NOTIFICATION_STATUS_FAILED = 'Failed';

    // -------------------------------------------------------------------------
    // Role & Permission Set API Names
    // -------------------------------------------------------------------------
    public static final String PERM_SET_ADMIN = 'Smart_Campus_Admin';
    public static final String PERM_SET_FACULTY = 'Smart_Campus_Faculty';
    public static final String PERM_SET_STUDENT = 'Smart_Campus_Student';
    public static final String PERM_SET_FINANCE = 'Smart_Campus_Finance';
    public static final String PERM_SET_PLACEMENT = 'Smart_Campus_Placement';

    // -------------------------------------------------------------------------
    // Limits & Thresholds
    // -------------------------------------------------------------------------
    public static final Integer DEFAULT_QUERY_LIMIT = 200;
    public static final Integer MAX_SOSL_LIMIT = 200;
    public static final Integer DEFAULT_PAGE_SIZE = 25;
    public static final Integer DEFAULT_TRIGGER_LOOP_LIMIT = 5;
    public static final Decimal MIN_ATTENDANCE_PERCENTAGE = 75.0;
}
