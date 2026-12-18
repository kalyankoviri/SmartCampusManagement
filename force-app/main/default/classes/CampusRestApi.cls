/**
 * @description REST API resource exposing Smart Campus Management endpoints for external
 *              systems (student/dashboard summaries via GET and attendance/payment webhooks via POST).
 * @author Smart Campus Engineering
 * @group Integration
 */
@RestResource(urlMapping='/smartcampus/v1/*')
global with sharing class CampusRestApi {

    private static final String ROUTE_DASHBOARD = 'dashboard';
    private static final String ROUTE_STUDENTS = 'students';
    private static final String ROUTE_ATTENDANCE = 'attendance';
    private static final String ROUTE_PAYMENTS = 'payments';

    /**
     * @description Response DTO for dashboard summary GET requests.
     */
    global class DashboardSummaryResponse {
        public Boolean success { get; set; }
        public Integer activeStudents { get; set; }
        public Integer activeFaculty { get; set; }
        public Integer openJobPostings { get; set; }
        public Integer overdueFeeCount { get; set; }
        public Decimal totalOverdueBalance { get; set; }
        public Datetime generatedAt { get; set; }
    }

    /**
     * @description Response DTO for student summary GET requests.
     */
    global class StudentSummaryResponse {
        public Boolean success { get; set; }
        public CampusWrappers.StudentWrapper student { get; set; }
        public Decimal attendancePercentage { get; set; }
        public Integer feeRecordCount { get; set; }
        public Decimal totalBalanceAmount { get; set; }
        public Integer examResultCount { get; set; }
    }

    /**
     * @description Request DTO for bulk attendance webhook POST payloads.
     */
    global class AttendanceWebhookRequest {
        public List<AttendanceWebhookItem> records { get; set; }
    }

    /**
     * @description Individual attendance item within AttendanceWebhookRequest.
     */
    global class AttendanceWebhookItem {
        public String studentId { get; set; }
        public String classScheduleId { get; set; }
        public String facultyId { get; set; }
        public Date attendanceDate { get; set; }
        public String attendanceStatus { get; set; }
        public String attendanceMethod { get; set; }
        public Datetime checkInTime { get; set; }
        public String remarks { get; set; }
    }

    /**
     * @description Request DTO for bulk payment webhook POST payloads.
     */
    global class PaymentWebhookRequest {
        public List<PaymentWebhookItem> payments { get; set; }
    }

    /**
     * @description Individual payment item within PaymentWebhookRequest.
     */
    global class PaymentWebhookItem {
        public String studentId { get; set; }
        public String studentFeeId { get; set; }
        public Decimal paymentAmount { get; set; }
        public Date paymentDate { get; set; }
        public String paymentMethod { get; set; }
        public String paymentStatus { get; set; }
        public String transactionId { get; set; }
        public String paymentReference { get; set; }
    }

    /**
     * @description Standard response DTO for webhook POST operations and API errors.
     */
    global class WebhookResponse {
        public Boolean success { get; set; }
        public String eventType { get; set; }
        public Integer processedCount { get; set; }
        public List<Id> recordIds { get; set; }
        public String message { get; set; }
        public String errorCode { get; set; }
    }

    /**
     * @description Handles HTTP GET requests for /smartcampus/v1/dashboard and
     *              /smartcampus/v1/students/{studentId}.
     */
    @HttpGet
    global static void handleGet() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');
        res.addHeader('X-Content-Type-Options', 'nosniff');

        try {
            List<String> segments = extractPathSegments(req != null ? req.requestURI : null);
            if (segments.isEmpty() || segments[0] == ROUTE_DASHBOARD) {
                writeJsonResponse(res, 200, buildDashboardSummary());
                return;
            }

            if (segments[0] == ROUTE_STUDENTS && segments.size() >= 2) {
                Id studentId = parseId(segments[1], 'studentId');
                StudentSummaryResponse summary = buildStudentSummary(studentId);
                if (summary == null) {
                    writeErrorResponse(res, 404, 'NOT_FOUND', 'Student record not found.');
                    return;
                }
                writeJsonResponse(res, 200, summary);
                return;
            }

            writeErrorResponse(res, 404, 'ROUTE_NOT_FOUND', 'Unsupported GET endpoint.');
        } catch (CampusException ex) {
            CampusLogger.logException('CampusRestApi.handleGet', ex);
            writeErrorResponse(res, 400, 'VALIDATION_ERROR', ex.getMessage());
        } catch (Exception ex) {
            CampusLogger.logException('CampusRestApi.handleGet', ex);
            writeErrorResponse(res, 500, 'INTERNAL_ERROR', 'An internal error occurred.');
        }
    }

    /**
     * @description Handles HTTP POST webhooks for /smartcampus/v1/attendance and
     *              /smartcampus/v1/payments.
     */
    @HttpPost
    global static void handlePost() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');
        res.addHeader('X-Content-Type-Options', 'nosniff');

        try {
            List<String> segments = extractPathSegments(req != null ? req.requestURI : null);
            String body = (req != null && req.requestBody != null) ? req.requestBody.toString() : '';

            if (segments.isEmpty()) {
                writeErrorResponse(res, 404, 'ROUTE_NOT_FOUND', 'Missing POST resource path.');
                return;
            }

            if (segments[0] == ROUTE_ATTENDANCE) {
                WebhookResponse response = processAttendanceWebhook(body);
                writeJsonResponse(res, 201, response);
                return;
            }

            if (segments[0] == ROUTE_PAYMENTS) {
                WebhookResponse response = processPaymentWebhook(body);
                writeJsonResponse(res, 201, response);
                return;
            }

            writeErrorResponse(res, 404, 'ROUTE_NOT_FOUND', 'Unsupported POST endpoint.');
        } catch (JSONException ex) {
            CampusLogger.logException('CampusRestApi.handlePost', ex);
            writeErrorResponse(res, 400, 'INVALID_JSON', 'Malformed JSON payload.');
        } catch (CampusException ex) {
            CampusLogger.logException('CampusRestApi.handlePost', ex);
            writeErrorResponse(res, 400, 'VALIDATION_ERROR', ex.getMessage());
        } catch (DmlException ex) {
            CampusLogger.logException('CampusRestApi.handlePost', ex);
            writeErrorResponse(res, 400, 'DML_VALIDATION_ERROR', ex.getDmlMessage(0));
        } catch (Exception ex) {
            CampusLogger.logException('CampusRestApi.handlePost', ex);
            writeErrorResponse(res, 500, 'INTERNAL_ERROR', 'An internal error occurred.');
        }
    }

    private static DashboardSummaryResponse buildDashboardSummary() {
        CampusSecurityUtil.enforceReadable(Student__c.SObjectType);
        CampusSecurityUtil.enforceReadable(Faculty__c.SObjectType);
        CampusSecurityUtil.enforceReadable(Job_Posting__c.SObjectType);
        CampusSecurityUtil.enforceReadable(Student_Fee__c.SObjectType);

        DashboardSummaryResponse summary = new DashboardSummaryResponse();
        summary.success = true;
        summary.activeStudents = [
            SELECT COUNT()
            FROM Student__c
            WHERE Student_Status__c = :CampusConstants.STUDENT_STATUS_ACTIVE
               OR Status__c = :CampusConstants.STUDENT_STATUS_ACTIVE
            WITH USER_MODE
        ];
        summary.activeFaculty = [
            SELECT COUNT()
            FROM Faculty__c
            WHERE Status__c = :CampusConstants.FACULTY_STATUS_ACTIVE
            WITH USER_MODE
        ];
        summary.openJobPostings = [
            SELECT COUNT()
            FROM Job_Posting__c
            WHERE Job_Status__c = :CampusConstants.JOB_STATUS_OPEN
            WITH USER_MODE
        ];

        AggregateResult[] overdueAgg = [
            SELECT COUNT(Id) cnt, SUM(Balance_Amount__c) totalBal
            FROM Student_Fee__c
            WHERE Payment_Status__c = :CampusConstants.FEE_STATUS_OVERDUE
            WITH USER_MODE
        ];
        summary.overdueFeeCount = overdueAgg.isEmpty() || overdueAgg[0].get('cnt') == null
            ? 0
            : (Integer) overdueAgg[0].get('cnt');
        summary.totalOverdueBalance = overdueAgg.isEmpty() || overdueAgg[0].get('totalBal') == null
            ? 0
            : (Decimal) overdueAgg[0].get('totalBal');
        summary.generatedAt = Datetime.now();

        CampusLogger.info('CampusRestApi.buildDashboardSummary', 'Served dashboard summary. ' + CampusLogger.getGovernorLimitSummary());
        return summary;
    }

    private static StudentSummaryResponse buildStudentSummary(Id studentId) {
        List<Student__c> students = CampusSelector.getStudentsByIds(new Set<Id>{ studentId });
        if (students.isEmpty()) {
            return null;
        }

        Set<Id> studentIds = new Set<Id>{ studentId };
        Map<Id, Decimal> attendancePctMap = AttendanceService.calculateAttendancePercentages(studentIds, null, null);
        List<Student_Fee__c> fees = CampusSelector.getStudentFeesByStudentIds(studentIds, null);
        List<Exam_Result__c> results = CampusSelector.getExamResultsByStudentIds(studentIds, null);

        Decimal totalBalance = 0;
        for (Student_Fee__c fee : fees) {
            if (fee.Balance_Amount__c != null) {
                totalBalance += fee.Balance_Amount__c;
            }
        }

        StudentSummaryResponse summary = new StudentSummaryResponse();
        summary.success = true;
        summary.student = new CampusWrappers.StudentWrapper(students[0]);
        summary.attendancePercentage = attendancePctMap.containsKey(studentId)
            ? attendancePctMap.get(studentId)
            : 100.0;
        summary.feeRecordCount = fees.size();
        summary.totalBalanceAmount = totalBalance;
        summary.examResultCount = results.size();
        return summary;
    }

    private static WebhookResponse processAttendanceWebhook(String body) {
        if (String.isBlank(body)) {
            throw new CampusException.ValidationException('Request body is required for attendance webhook.');
        }

        AttendanceWebhookRequest payload = (AttendanceWebhookRequest) JSON.deserialize(
            body,
            AttendanceWebhookRequest.class
        );
        if (payload == null || payload.records == null || payload.records.isEmpty()) {
            throw new CampusException.ValidationException('Attendance records list cannot be empty.');
        }
        if (payload.records.size() > 200) {
            throw new CampusException.ValidationException('Maximum 200 attendance records allowed per request.');
        }

        List<Attendance__c> toInsert = new List<Attendance__c>();
        for (AttendanceWebhookItem item : payload.records) {
            if (item == null) {
                throw new CampusException.ValidationException('Attendance record item cannot be null.');
            }
            Attendance__c att = new Attendance__c(
                Student__c = parseId(item.studentId, 'studentId'),
                Class_Schedule__c = parseId(item.classScheduleId, 'classScheduleId'),
                Faculty__c = String.isNotBlank(item.facultyId) ? parseId(item.facultyId, 'facultyId') : null,
                Attendance_Date__c = item.attendanceDate,
                Attendance_Status__c = item.attendanceStatus,
                Attendance_Method__c = item.attendanceMethod,
                Check_In_Time__c = item.checkInTime != null
                    ? item.checkInTime
                    : (item.attendanceStatus == CampusConstants.ATTENDANCE_PRESENT ? Datetime.now() : null),
                Remarks__c = item.remarks
            );
            toInsert.add(att);
        }

        List<Attendance__c> inserted = AttendanceService.recordBulkAttendance(toInsert);
        List<Id> recordIds = new List<Id>();
        for (Attendance__c att : inserted) {
            recordIds.add(att.Id);
        }

        publishCampusEvent('ATTENDANCE_SYNCED', recordIds.isEmpty() ? null : String.valueOf(recordIds[0]), body);

        WebhookResponse resp = new WebhookResponse();
        resp.success = true;
        resp.eventType = 'ATTENDANCE_SYNCED';
        resp.processedCount = inserted.size();
        resp.recordIds = recordIds;
        resp.message = 'Recorded ' + inserted.size() + ' attendance record(s).';
        return resp;
    }

    private static WebhookResponse processPaymentWebhook(String body) {
        if (String.isBlank(body)) {
            throw new CampusException.ValidationException('Request body is required for payment webhook.');
        }

        PaymentWebhookRequest payload = (PaymentWebhookRequest) JSON.deserialize(
            body,
            PaymentWebhookRequest.class
        );
        if (payload == null || payload.payments == null || payload.payments.isEmpty()) {
            throw new CampusException.ValidationException('Payments list cannot be empty.');
        }
        if (payload.payments.size() > 200) {
            throw new CampusException.ValidationException('Maximum 200 payment records allowed per request.');
        }

        List<Payment__c> toInsert = new List<Payment__c>();
        for (PaymentWebhookItem item : payload.payments) {
            if (item == null) {
                throw new CampusException.ValidationException('Payment record item cannot be null.');
            }
            if (item.paymentAmount == null || item.paymentAmount <= 0) {
                throw new CampusException.ValidationException('paymentAmount must be greater than zero.');
            }
            Payment__c pay = new Payment__c(
                Student__c = parseId(item.studentId, 'studentId'),
                Student_Fee__c = parseId(item.studentFeeId, 'studentFeeId'),
                Payment_Amount__c = item.paymentAmount,
                Payment_Date__c = item.paymentDate,
                Payment_Method__c = item.paymentMethod,
                Payment_Status__c = item.paymentStatus,
                Transaction_ID__c = item.transactionId,
                Payment_Reference__c = item.paymentReference
            );
            toInsert.add(pay);
        }

        List<Payment__c> inserted = FeePaymentService.recordPayments(toInsert);
        List<Id> recordIds = new List<Id>();
        for (Payment__c pay : inserted) {
            recordIds.add(pay.Id);
        }

        publishCampusEvent('PAYMENT_RECEIVED', recordIds.isEmpty() ? null : String.valueOf(recordIds[0]), body);

        WebhookResponse resp = new WebhookResponse();
        resp.success = true;
        resp.eventType = 'PAYMENT_RECEIVED';
        resp.processedCount = inserted.size();
        resp.recordIds = recordIds;
        resp.message = 'Recorded ' + inserted.size() + ' payment record(s).';
        return resp;
    }

    private static void publishCampusEvent(String eventType, String recordId, String payloadJson) {
        Campus_Event__e evt = new Campus_Event__e(
            Event_Type__c = eventType,
            Record_Id__c = recordId,
            Payload__c = payloadJson != null && payloadJson.length() > 32768
                ? payloadJson.substring(0, 32768)
                : payloadJson
        );
        Database.SaveResult sr = EventBus.publish(evt);
        if (!sr.isSuccess()) {
            CampusLogger.warn('CampusRestApi.publishCampusEvent', 'Failed to publish Campus_Event__e: ' + sr.getErrors()[0].getMessage());
        }
    }

    private static List<String> extractPathSegments(String requestUri) {
        List<String> segments = new List<String>();
        if (String.isBlank(requestUri)) {
            return segments;
        }
        String normalized = requestUri;
        Integer idx = normalized.indexOf('/smartcampus/v1');
        if (idx >= 0) {
            normalized = normalized.substring(idx + '/smartcampus/v1'.length());
        }
        for (String part : normalized.split('/')) {
            if (String.isNotBlank(part)) {
                segments.add(part);
            }
        }
        return segments;
    }

    private static Id parseId(String rawId, String fieldName) {
        if (String.isBlank(rawId)) {
            throw new CampusException.ValidationException(fieldName + ' is required.');
        }
        try {
            return Id.valueOf(rawId.trim());
        } catch (Exception ex) {
            throw new CampusException.ValidationException('Invalid Salesforce Id for ' + fieldName + '.');
        }
    }

    private static void writeJsonResponse(RestResponse res, Integer statusCode, Object payload) {
        res.statusCode = statusCode;
        res.responseBody = Blob.valueOf(JSON.serialize(payload));
    }

    private static void writeErrorResponse(RestResponse res, Integer statusCode, String errorCode, String message) {
        WebhookResponse err = new WebhookResponse();
        err.success = false;
        err.errorCode = errorCode;
        err.message = message;
        err.processedCount = 0;
        writeJsonResponse(res, statusCode, err);
    }
}
