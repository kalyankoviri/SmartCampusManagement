/**
 * @description Comprehensive unit tests for Phase 8 Integrations & Async Apex:
 *              CampusRestApi, CampusExternalCalloutService, CampusNightlyBatch,
 *              CampusIntegrationQueueable, and Campus_Event__e Platform Events.
 * @author Smart Campus Engineering
 * @group IntegrationTests
 */
@IsTest
private class CampusIntegrationTest {

    /**
     * @description Mock HTTP callout returning 200 OK with JSON payload.
     */
    private class SuccessCalloutMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"externalReferenceId":"ERP-9001","message":"Synced"}');
            return res;
        }
    }

    /**
     * @description Mock HTTP callout returning 503 for the first two attempts and 200 on the third.
     */
    private class RetryThenSuccessCalloutMock implements HttpCalloutMock {
        public Integer callCount = 0;

        public HttpResponse respond(HttpRequest req) {
            callCount++;
            HttpResponse res = new HttpResponse();
            if (callCount < 3) {
                res.setStatusCode(503);
                res.setBody('Service Unavailable');
            } else {
                res.setStatusCode(200);
                res.setBody('{"id":"ERP-RETRY-OK","message":"Recovered"}');
            }
            return res;
        }
    }

    /**
     * @description Mock HTTP callout returning 500 Internal Server Error on every attempt.
     */
    private class ServerErrorCalloutMock implements HttpCalloutMock {
        public Integer callCount = 0;

        public HttpResponse respond(HttpRequest req) {
            callCount++;
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('Internal Server Error');
            return res;
        }
    }

    /**
     * @description Mock HTTP callout returning 400 Bad Request (non-retryable).
     */
    private class ClientErrorCalloutMock implements HttpCalloutMock {
        public Integer callCount = 0;

        public HttpResponse respond(HttpRequest req) {
            callCount++;
            HttpResponse res = new HttpResponse();
            res.setStatusCode(400);
            res.setBody('Bad Request');
            return res;
        }
    }

    /**
     * @description Mock HTTP callout throwing a CalloutException timeout.
     */
    private class TimeoutCalloutMock implements HttpCalloutMock {
        public Integer callCount = 0;

        public HttpResponse respond(HttpRequest req) {
            callCount++;
            throw new System.CalloutException('Read timed out');
        }
    }

    @TestSetup
    static void setupIntegrationData() {
        Department__c dept = new Department__c(
            Name = 'Integration Engineering',
            Department_Code__c = 'INT',
            Department_Email__c = 'int@smartcampus.edu',
            Department_Phone__c = '9876543210',
            Established_Date__c = Date.today().addYears(-5),
            Status__c = CampusConstants.STATUS_ACTIVE
        );
        insert dept;

        Faculty__c fac = new Faculty__c(
            Name = 'Prof. Alan Turing',
            Department__c = dept.Id,
            Designation__c = CampusConstants.DESIGNATION_PROFESSOR,
            Email__c = 'alan.turing@smartcampus.edu',
            Experience_Years__c = 15,
            Faculty_ID__c = 'FAC8001',
            Date_of_Birth__c = Date.today().addYears(-42),
            Joining_Date__c = Date.today().addYears(-5),
            Phone_Number__c = '9876543211',
            Qualification__c = 'PhD Mathematics',
            Specialization__c = 'Distributed Systems',
            Status__c = CampusConstants.FACULTY_STATUS_ACTIVE
        );
        insert fac;

        Course__c course = new Course__c(
            Name = 'B.Tech Integration Systems',
            Course_Code__c = 'INT101',
            Course_Coordinator__c = fac.Id,
            Department__c = dept.Id,
            Description__c = 'Enterprise integration systems program.',
            Course_Duration__c = 4,
            Course_Fee__c = 60000,
            Total_Seats__c = 120,
            Course_Level__c = CampusConstants.COURSE_LEVEL_UG,
            Course_Type__c = CampusConstants.COURSE_LEVEL_UG,
            Eligibility_Criteria__c = '10+2 Science',
            Status__c = CampusConstants.STATUS_ACTIVE
        );
        insert course;

        Academic_Term__c term = new Academic_Term__c(
            Name = 'Fall 2026',
            Academic_Year__c = '2026-2027',
            Semester__c = 'Semester 1',
            Status__c = CampusConstants.TERM_STATUS_UPCOMING,
            Start_Date__c = Date.today().addDays(10),
            End_Date__c = Date.today().addDays(180),
            Registration_Start_Date__c = Date.today().addDays(1),
            Registration_End_Date__c = Date.today().addDays(5),
            Description__c = 'Fall 2026 term.'
        );
        insert term;

        Course_Subject__c subject = new Course_Subject__c(
            Name = 'API Design',
            Course__c = course.Id,
            Faculty__c = fac.Id,
            Subject_Name__c = 'API Design',
            Subject_Code__c = 'INT201',
            Subject_Type__c = 'Core',
            Credits__c = 4,
            Semester_Number__c = 2,
            Maximum_Marks__c = 100,
            Passing_Marks__c = 40,
            Description__c = 'REST and Event-Driven API Design.',
            Status__c = CampusConstants.STATUS_ACTIVE
        );
        insert subject;

        Class_Schedule__c schedule = new Class_Schedule__c(
            Course_Subject__c = subject.Id,
            Faculty__c = fac.Id,
            Academic_Term__c = term.Id,
            Class_Date__c = Date.today(),
            Day_of_Week__c = 'Tuesday',
            Start_Time__c = Time.newInstance(10, 0, 0, 0),
            End_Time__c = Time.newInstance(11, 0, 0, 0),
            Building__c = 'Tech Block',
            Classroom__c = 'Room 202',
            Schedule_Status__c = CampusConstants.SCHEDULE_STATUS_SCHEDULED
        );
        insert schedule;

        Student__c student = new Student__c(
            Name = 'Ada Lovelace',
            Department__c = dept.Id,
            Student_Id__c = 'INT8001',
            Email__c = 'ada.lovelace@smartcampus.edu',
            Phone_Number__c = '9876508001',
            DOB__c = Date.today().addYears(-20),
            Admission_Date__c = Date.today().addDays(-60),
            Blood_Group__c = 'A+',
            Gender__c = CampusConstants.GENDER_FEMALE,
            Guardian_Name__c = 'Lord Byron',
            Guardian_Email__c = 'guardian@smartcampus.edu',
            Guardian_Phone__c = '9876518001',
            Status__c = CampusConstants.STUDENT_STATUS_ACTIVE,
            Student_Status__c = CampusConstants.STUDENT_STATUS_ACTIVE
        );
        insert student;

        Fee_Structure__c feeStruct = new Fee_Structure__c(
            Course__c = course.Id,
            Academic_Term__c = term.Id,
            Fee_Category__c = 'Tuition Fee',
            Fee_Amount__c = 10000,
            Late_Fee__c = 0,
            Due_Date__c = Date.today().addDays(30),
            Mandatory__c = true,
            Status__c = CampusConstants.STATUS_ACTIVE
        );
        insert feeStruct;

        Student_Fee__c overdueFee = new Student_Fee__c(
            Student__c = student.Id,
            Fee_Structure__c = feeStruct.Id,
            Academic_Term__c = term.Id,
            Total_Fee__c = 10000,
            Amount_Paid__c = 0,
            Discount__c = 0,
            Late_Fee__c = 0,
            Due_Date__c = Date.today().addDays(-5),
            Payment_Status__c = CampusConstants.FEE_STATUS_PENDING
        );
        insert overdueFee;
    }

    @IsTest
    static void testRestApiGetDashboardAndStudent() {
        Student__c student = [SELECT Id FROM Student__c LIMIT 1];

        Test.startTest();
        // Dashboard GET
        RestRequest dashReq = new RestRequest();
        dashReq.requestURI = '/services/apexrest/smartcampus/v1/dashboard';
        dashReq.httpMethod = 'GET';
        RestContext.request = dashReq;
        RestContext.response = new RestResponse();
        CampusRestApi.handleGet();
        System.assertEquals(200, RestContext.response.statusCode, 'Dashboard GET should return 200');
        CampusRestApi.DashboardSummaryResponse dashResp = (CampusRestApi.DashboardSummaryResponse)
            JSON.deserialize(RestContext.response.responseBody.toString(), CampusRestApi.DashboardSummaryResponse.class);
        System.assertEquals(true, dashResp.success);
        System.assert(dashResp.activeStudents >= 1);

        // Student GET
        RestRequest stuReq = new RestRequest();
        stuReq.requestURI = '/services/apexrest/smartcampus/v1/students/' + student.Id;
        stuReq.httpMethod = 'GET';
        RestContext.request = stuReq;
        RestContext.response = new RestResponse();
        CampusRestApi.handleGet();
        System.assertEquals(200, RestContext.response.statusCode, 'Student GET should return 200');
        CampusRestApi.StudentSummaryResponse stuResp = (CampusRestApi.StudentSummaryResponse)
            JSON.deserialize(RestContext.response.responseBody.toString(), CampusRestApi.StudentSummaryResponse.class);
        System.assertEquals(true, stuResp.success);
        System.assertEquals(student.Id, stuResp.student.id);

        // Non-existent Student__c Id -> 404
        RestRequest missingStuReq = new RestRequest();
        missingStuReq.requestURI = '/services/apexrest/smartcampus/v1/students/'
            + Student__c.SObjectType.getDescribe().getKeyPrefix() + '000000000001AAA';
        RestContext.request = missingStuReq;
        RestContext.response = new RestResponse();
        CampusRestApi.handleGet();
        System.assertEquals(404, RestContext.response.statusCode);

        // Invalid student Id -> 400
        RestRequest badIdReq = new RestRequest();
        badIdReq.requestURI = '/services/apexrest/smartcampus/v1/students/not-an-id';
        RestContext.request = badIdReq;
        RestContext.response = new RestResponse();
        CampusRestApi.handleGet();
        System.assertEquals(400, RestContext.response.statusCode);

        // Unknown route -> 404
        RestRequest unknownReq = new RestRequest();
        unknownReq.requestURI = '/services/apexrest/smartcampus/v1/unknown';
        RestContext.request = unknownReq;
        RestContext.response = new RestResponse();
        CampusRestApi.handleGet();
        System.assertEquals(404, RestContext.response.statusCode);
        Test.stopTest();
    }

    @IsTest
    static void testRestApiPostAttendanceAndPayments() {
        Student__c student = [SELECT Id FROM Student__c LIMIT 1];
        Class_Schedule__c schedule = [SELECT Id FROM Class_Schedule__c LIMIT 1];
        Faculty__c fac = [SELECT Id FROM Faculty__c LIMIT 1];
        Student_Fee__c fee = [SELECT Id FROM Student_Fee__c LIMIT 1];

        CampusRestApi.AttendanceWebhookRequest attReqPayload = new CampusRestApi.AttendanceWebhookRequest();
        CampusRestApi.AttendanceWebhookItem attItem = new CampusRestApi.AttendanceWebhookItem();
        attItem.studentId = student.Id;
        attItem.classScheduleId = schedule.Id;
        attItem.facultyId = fac.Id;
        attItem.attendanceDate = Date.today();
        attItem.attendanceStatus = CampusConstants.ATTENDANCE_PRESENT;
        attItem.attendanceMethod = CampusConstants.ATTENDANCE_METHOD_BIOMETRIC;
        attItem.checkInTime = Datetime.now();
        attReqPayload.records = new List<CampusRestApi.AttendanceWebhookItem>{ attItem };

        CampusRestApi.PaymentWebhookRequest payReqPayload = new CampusRestApi.PaymentWebhookRequest();
        CampusRestApi.PaymentWebhookItem payItem = new CampusRestApi.PaymentWebhookItem();
        payItem.studentId = student.Id;
        payItem.studentFeeId = fee.Id;
        payItem.paymentAmount = 2500;
        payItem.paymentDate = Date.today();
        payItem.paymentMethod = CampusConstants.PAYMENT_METHOD_UPI;
        payItem.paymentStatus = CampusConstants.PAYMENT_STATUS_SUCCESSFUL;
        payReqPayload.payments = new List<CampusRestApi.PaymentWebhookItem>{ payItem };

        Test.startTest();
        // POST attendance
        RestRequest attReq = new RestRequest();
        attReq.requestURI = '/services/apexrest/smartcampus/v1/attendance';
        attReq.httpMethod = 'POST';
        attReq.requestBody = Blob.valueOf(JSON.serialize(attReqPayload));
        RestContext.request = attReq;
        RestContext.response = new RestResponse();
        CampusRestApi.handlePost();
        System.assertEquals(201, RestContext.response.statusCode, 'Attendance POST should return 201');

        // POST payments
        RestRequest payReq = new RestRequest();
        payReq.requestURI = '/services/apexrest/smartcampus/v1/payments';
        payReq.httpMethod = 'POST';
        payReq.requestBody = Blob.valueOf(JSON.serialize(payReqPayload));
        RestContext.request = payReq;
        RestContext.response = new RestResponse();
        CampusRestApi.handlePost();
        System.assertEquals(201, RestContext.response.statusCode, 'Payments POST should return 201');

        // Malformed JSON -> 400
        RestRequest badJsonReq = new RestRequest();
        badJsonReq.requestURI = '/services/apexrest/smartcampus/v1/attendance';
        badJsonReq.requestBody = Blob.valueOf('{invalid-json');
        RestContext.request = badJsonReq;
        RestContext.response = new RestResponse();
        CampusRestApi.handlePost();
        System.assertEquals(400, RestContext.response.statusCode);

        // Empty body -> 400
        RestRequest emptyBodyReq = new RestRequest();
        emptyBodyReq.requestURI = '/services/apexrest/smartcampus/v1/payments';
        RestContext.request = emptyBodyReq;
        RestContext.response = new RestResponse();
        CampusRestApi.handlePost();
        System.assertEquals(400, RestContext.response.statusCode);

        // Unknown POST route -> 404
        RestRequest unknownPost = new RestRequest();
        unknownPost.requestURI = '/services/apexrest/smartcampus/v1/other';
        RestContext.request = unknownPost;
        RestContext.response = new RestResponse();
        CampusRestApi.handlePost();
        System.assertEquals(404, RestContext.response.statusCode);

        // Empty POST route -> 404
        RestRequest emptyPost = new RestRequest();
        emptyPost.requestURI = '/services/apexrest/smartcampus/v1/';
        RestContext.request = emptyPost;
        RestContext.response = new RestResponse();
        CampusRestApi.handlePost();
        System.assertEquals(404, RestContext.response.statusCode);
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM Attendance__c WHERE Student__c = :student.Id]);
        System.assertEquals(1, [SELECT COUNT() FROM Payment__c WHERE Student__c = :student.Id]);
    }

    @IsTest
    static void testExternalCalloutServiceSuccessAndRetry() {
        Test.setMock(HttpCalloutMock.class, new SuccessCalloutMock());
        Test.startTest();
        CampusExternalCalloutService.CalloutResponse okResp =
            CampusExternalCalloutService.sendEventPayload(
                'STUDENT_SYNC',
                'a00000000000001AAA',
                new Map<String, Object>{ 'status' => 'Active' }
            );
        System.assertEquals(true, okResp.success);
        System.assertEquals(200, okResp.statusCode);
        System.assertEquals(1, okResp.attempts);
        System.assertEquals('ERP-9001', okResp.externalReferenceId);

        CampusExternalCalloutService.CalloutResponse getResp =
            CampusExternalCalloutService.getJson('/health');
        System.assertEquals(200, getResp.statusCode);

        RetryThenSuccessCalloutMock retryMock = new RetryThenSuccessCalloutMock();
        Test.setMock(HttpCalloutMock.class, retryMock);
        CampusExternalCalloutService.CalloutResponse retryResp =
            CampusExternalCalloutService.postJson('/events', '{"ping":true}');
        System.assertEquals(true, retryResp.success);
        System.assertEquals(3, retryResp.attempts);
        System.assertEquals(3, retryMock.callCount);
        System.assertEquals('ERP-RETRY-OK', retryResp.externalReferenceId);
        Test.stopTest();
    }

    @IsTest
    static void testExternalCalloutServiceFailures() {
        Test.startTest();
        // 4xx immediate failure (1 attempt)
        ClientErrorCalloutMock clientMock = new ClientErrorCalloutMock();
        Test.setMock(HttpCalloutMock.class, clientMock);
        try {
            CampusExternalCalloutService.postJson('/events', '{}');
            System.assert(false, 'Expected IntegrationException on 400');
        } catch (CampusException.IntegrationException ex) {
            System.assertEquals(1, clientMock.callCount, '4xx should not retry');
        }

        // 5xx exhausted retries (3 attempts)
        ServerErrorCalloutMock serverMock = new ServerErrorCalloutMock();
        Test.setMock(HttpCalloutMock.class, serverMock);
        try {
            CampusExternalCalloutService.postJson('/events', '{}');
            System.assert(false, 'Expected IntegrationException on 500');
        } catch (CampusException.IntegrationException ex) {
            System.assertEquals(3, serverMock.callCount, '5xx should retry 3 times');
        }

        // Timeout exhausted retries (3 attempts)
        TimeoutCalloutMock timeoutMock = new TimeoutCalloutMock();
        Test.setMock(HttpCalloutMock.class, timeoutMock);
        try {
            CampusExternalCalloutService.postJson('/events', '{}');
            System.assert(false, 'Expected IntegrationException on timeout');
        } catch (CampusException.IntegrationException ex) {
            System.assertEquals(3, timeoutMock.callCount, 'Timeout should retry 3 times');
        }

        // Validation exception on blank eventType / path
        try {
            CampusExternalCalloutService.sendEventPayload('', null, null);
            System.assert(false, 'Expected ValidationException');
        } catch (CampusException.ValidationException ex) {
            System.assert(ex.getMessage().contains('Event type'));
        }
        Test.stopTest();
    }

    @IsTest
    static void testNightlyBatchAndSchedulable() {
        Test.setMock(HttpCalloutMock.class, new SuccessCalloutMock());
        CampusNightlyBatch.enqueueInTest = true;
        Test.startTest();
        Id batchId = Database.executeBatch(new CampusNightlyBatch(), 200);
        System.assertNotEquals(null, batchId);

        Id cronId = CampusNightlyBatch.scheduleNightly('0 0 3 * * ?');
        System.assertNotEquals(null, cronId);
        Test.stopTest();
        CampusNightlyBatch.enqueueInTest = false;

        Student_Fee__c updatedFee = [SELECT Payment_Status__c FROM Student_Fee__c LIMIT 1];
        System.assertEquals(
            CampusConstants.FEE_STATUS_OVERDUE,
            updatedFee.Payment_Status__c,
            'Past-due Student_Fee__c should be marked Overdue by CampusNightlyBatch'
        );
        System.assert(
            [SELECT COUNT() FROM Notification__c] >= 1,
            'CampusNightlyBatch should generate overdue reminder notifications'
        );
    }

    @IsTest
    static void testIntegrationQueueableAndPlatformEvent() {
        Student_Fee__c fee = [SELECT Id FROM Student_Fee__c LIMIT 1];
        Test.setMock(HttpCalloutMock.class, new SuccessCalloutMock());

        Test.startTest();
        Id jobId = System.enqueueJob(
            new CampusIntegrationQueueable(
                'FEE_OVERDUE_SYNC',
                fee.Id,
                new Map<String, Object>{ 'source' => 'unitTest' }
            )
        );
        System.assertNotEquals(null, jobId);

        Database.SaveResult sr = EventBus.publish(new Campus_Event__e(
            Event_Type__c = 'TEST_EVENT',
            Record_Id__c = String.valueOf(fee.Id),
            Payload__c = '{"ok":true}'
        ));
        System.assertEquals(true, sr.isSuccess());
        Test.getEventBus().deliver();
        Test.stopTest();
    }

    @IsTest
    static void testIntegrationQueueableFailureHandling() {
        Student_Fee__c fee = [SELECT Id FROM Student_Fee__c LIMIT 1];
        Test.setMock(HttpCalloutMock.class, new ServerErrorCalloutMock());

        Test.startTest();
        Id jobId = System.enqueueJob(
            new CampusIntegrationQueueable(
                'FEE_OVERDUE_SYNC',
                new List<Id>{ fee.Id },
                null
            )
        );
        System.assertNotEquals(null, jobId);
        Test.stopTest();
    }

    @IsTest
    static void testRestApiValidationAndEdgeCases() {
        Student__c stu = [SELECT Id FROM Student__c LIMIT 1];
        Class_Schedule__c sched = [SELECT Id FROM Class_Schedule__c LIMIT 1];
        Student_Fee__c fee = [SELECT Id FROM Student_Fee__c LIMIT 1];

        Test.startTest();
        // Empty URI on POST -> 404 ROUTE_NOT_FOUND (covers extractPathSegments blank)
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '';
        CampusRestApi.handlePost();
        System.assertEquals(404, RestContext.response.statusCode);

        // Attendance webhook with empty records -> 400
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/smartcampus/v1/attendance';
        RestContext.request.requestBody = Blob.valueOf('{"records":[]}');
        CampusRestApi.handlePost();
        System.assertEquals(400, RestContext.response.statusCode);

        // Attendance webhook with >200 records -> 400
        List<Map<String, Object>> overLimitAtt = new List<Map<String, Object>>();
        for (Integer i = 0; i < 201; i++) {
            overLimitAtt.add(new Map<String, Object>{
                'studentId' => stu.Id,
                'classScheduleId' => sched.Id,
                'attendanceDate' => String.valueOf(Date.today()),
                'attendanceStatus' => CampusConstants.ATTENDANCE_PRESENT
            });
        }
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(new Map<String, Object>{ 'records' => overLimitAtt }));
        CampusRestApi.handlePost();
        System.assertEquals(400, RestContext.response.statusCode);

        // Attendance webhook with null checkInTime & Present status + blank studentId -> 400
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(new Map<String, Object>{
            'records' => new List<Object>{
                new Map<String, Object>{
                    'studentId' => '',
                    'classScheduleId' => sched.Id,
                    'attendanceDate' => String.valueOf(Date.today()),
                    'attendanceStatus' => CampusConstants.ATTENDANCE_PRESENT
                }
            }
        }));
        CampusRestApi.handlePost();
        System.assertEquals(400, RestContext.response.statusCode);

        // Attendance webhook valid with null checkInTime (covers checkInTime fallback)
        Faculty__c fac = [SELECT Id FROM Faculty__c LIMIT 1];
        CampusRestApi.AttendanceWebhookItem validItem = new CampusRestApi.AttendanceWebhookItem();
        validItem.studentId = stu.Id;
        validItem.classScheduleId = sched.Id;
        validItem.facultyId = fac.Id;
        validItem.attendanceDate = Date.today().addDays(-1);
        validItem.attendanceStatus = CampusConstants.ATTENDANCE_PRESENT;
        validItem.attendanceMethod = CampusConstants.ATTENDANCE_METHOD_MANUAL;
        CampusRestApi.AttendanceWebhookRequest validReq = new CampusRestApi.AttendanceWebhookRequest();
        validReq.records = new List<CampusRestApi.AttendanceWebhookItem>{ validItem };
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(validReq));
        CampusRestApi.handlePost();
        System.assertEquals(201, RestContext.response.statusCode);

        // Payment webhook with empty payments -> 400
        RestContext.request.requestURI = '/services/apexrest/smartcampus/v1/payments';
        RestContext.request.requestBody = Blob.valueOf('{"payments":[]}');
        CampusRestApi.handlePost();
        System.assertEquals(400, RestContext.response.statusCode);

        // Payment webhook with >200 payments -> 400
        List<Map<String, Object>> overLimitPay = new List<Map<String, Object>>();
        for (Integer i = 0; i < 201; i++) {
            overLimitPay.add(new Map<String, Object>{
                'studentId' => stu.Id,
                'studentFeeId' => fee.Id,
                'paymentAmount' => 100
            });
        }
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(new Map<String, Object>{ 'payments' => overLimitPay }));
        CampusRestApi.handlePost();
        System.assertEquals(400, RestContext.response.statusCode);

        // Payment webhook with <= 0 amount -> 400
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(new Map<String, Object>{
            'payments' => new List<Object>{
                new Map<String, Object>{
                    'studentId' => stu.Id,
                    'studentFeeId' => fee.Id,
                    'paymentAmount' => 0
                }
            }
        }));
        CampusRestApi.handlePost();
        System.assertEquals(400, RestContext.response.statusCode);
        Test.stopTest();
    }

    @IsTest
    static void testNightlyBatchEmptyScopeAndQueueableEmptyIds() {
        Test.setMock(HttpCalloutMock.class, new SuccessCalloutMock());
        CampusNightlyBatch batch = new CampusNightlyBatch();

        Test.startTest();
        batch.execute(null, new List<Student_Fee__c>());
        Id jobId = System.enqueueJob(new CampusIntegrationQueueable('FEE_OVERDUE_SYNC', new List<Id>(), null));
        System.assertNotEquals(null, jobId);
        Test.stopTest();
    }

    @IsTest
    static void testBatchEnqueueInTestAndRestApiErrorPaths() {
        Test.setMock(HttpCalloutMock.class, new SuccessCalloutMock());
        CampusNightlyBatch.enqueueInTest = true;

        Test.startTest();
        Id batchId = Database.executeBatch(new CampusNightlyBatch(), 200);
        System.assertNotEquals(null, batchId);

        // Rest API malformed JSON -> 400 INVALID_JSON
        RestRequest badJsonReq = new RestRequest();
        badJsonReq.requestURI = '/services/apexrest/smartcampus/v1/attendance';
        badJsonReq.httpMethod = 'POST';
        badJsonReq.requestBody = Blob.valueOf('{invalid-json');
        RestContext.request = badJsonReq;
        RestContext.response = new RestResponse();
        CampusRestApi.handlePost();
        System.assertEquals(400, RestContext.response.statusCode);

        // Rest API empty POST path -> 404
        RestRequest emptyPostReq = new RestRequest();
        emptyPostReq.requestURI = '/services/apexrest/smartcampus/v1';
        emptyPostReq.httpMethod = 'POST';
        RestContext.request = emptyPostReq;
        RestContext.response = new RestResponse();
        CampusRestApi.handlePost();
        System.assertEquals(404, RestContext.response.statusCode);

        // Rest API unknown POST path -> 404
        RestRequest unknownPostReq = new RestRequest();
        unknownPostReq.requestURI = '/services/apexrest/smartcampus/v1/unknown';
        unknownPostReq.httpMethod = 'POST';
        RestContext.request = unknownPostReq;
        RestContext.response = new RestResponse();
        CampusRestApi.handlePost();
        System.assertEquals(404, RestContext.response.statusCode);
        Test.stopTest();
        CampusNightlyBatch.enqueueInTest = false;
    }

    @IsTest
    static void testRestApiEdgeCasesAndBatchErrors() {
        Department__c dept = [SELECT Id FROM Department__c LIMIT 1];
        Student__c stu = [SELECT Id FROM Student__c LIMIT 1];
        Class_Schedule__c sched = [SELECT Id FROM Class_Schedule__c LIMIT 1];
        Student__c noAttStudent = CampusTestDataFactory.createStudent(dept.Id, true);

        Test.startTest();
        // Student summary with no attendance records -> 100.0 default
        RestRequest stuGetReq = new RestRequest();
        stuGetReq.requestURI = '/services/apexrest/smartcampus/v1/students/' + noAttStudent.Id + '/summary';
        stuGetReq.httpMethod = 'GET';
        RestContext.request = stuGetReq;
        RestContext.response = new RestResponse();
        CampusRestApi.handleGet();
        System.assertEquals(200, RestContext.response.statusCode);

        // Attendance webhook with blank body -> 400
        RestRequest attBlankReq = new RestRequest();
        attBlankReq.requestURI = '/services/apexrest/smartcampus/v1/attendance';
        attBlankReq.httpMethod = 'POST';
        attBlankReq.requestBody = Blob.valueOf('   ');
        RestContext.request = attBlankReq;
        RestContext.response = new RestResponse();
        CampusRestApi.handlePost();
        System.assertEquals(400, RestContext.response.statusCode);

        // Attendance webhook with null item -> 400
        RestContext.request.requestBody = Blob.valueOf('{"records":[null]}');
        CampusRestApi.handlePost();
        System.assertEquals(400, RestContext.response.statusCode);

        // Attendance webhook missing required date -> DML_VALIDATION_ERROR 400
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(new Map<String, Object>{
            'records' => new List<Object>{
                new Map<String, Object>{
                    'studentId' => stu.Id,
                    'classScheduleId' => sched.Id,
                    'attendanceStatus' => CampusConstants.ATTENDANCE_PRESENT
                }
            }
        }));
        CampusRestApi.handlePost();
        System.assertEquals(400, RestContext.response.statusCode);

        // Payment webhook with null item -> 400
        RestRequest payNullReq = new RestRequest();
        payNullReq.requestURI = '/services/apexrest/smartcampus/v1/payments';
        payNullReq.httpMethod = 'POST';
        payNullReq.requestBody = Blob.valueOf('{"payments":[null]}');
        RestContext.request = payNullReq;
        RestContext.response = new RestResponse();
        CampusRestApi.handlePost();
        System.assertEquals(400, RestContext.response.statusCode);

        // Batch execute with unsaved Student_Fee__c (null Id) -> logs DML error cleanly
        CampusNightlyBatch batch = new CampusNightlyBatch();
        batch.execute(null, new List<Student_Fee__c>{
            new Student_Fee__c(
                Due_Date__c = Date.today().addDays(-5),
                Payment_Status__c = CampusConstants.FEE_STATUS_PENDING
            )
        });
        Test.stopTest();
    }
}
