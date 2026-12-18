# Smart Campus Management — API & Integration Documentation

## 1. Inbound REST API (`CampusRestApi`)

`CampusRestApi` is exposed as a global `with sharing` Salesforce Apex REST resource at:

```text
/services/apexrest/smartcampus/v1/*
```

All responses return `Content-Type: application/json`. Errors return a standardized `WebhookResponse` payload with `success: false`, `errorCode`, and `message`.

### 1.1 Endpoints Overview

| Method | Endpoint | Description | Success Status |
| :--- | :--- | :--- | :--- |
| `GET` | `/smartcampus/v1/dashboard` | Returns campus-wide KPI summary | `200 OK` |
| `GET` | `/smartcampus/v1/students/{studentId}` | Returns student profile, attendance %, fees, and exam result count | `200 OK` |
| `POST` | `/smartcampus/v1/attendance` | Bulk-ingests attendance records and publishes `ATTENDANCE_SYNCED` event | `201 Created` |
| `POST` | `/smartcampus/v1/payments` | Bulk-ingests fee payments and publishes `PAYMENT_RECEIVED` event | `201 Created` |

---

### 1.2 `GET /smartcampus/v1/dashboard`

Returns real-time counts of active students, active faculty, open job postings, and overdue fees (`WITH USER_MODE` + `CampusSecurityUtil.enforceReadable`).

**Response (`DashboardSummaryResponse`):**
```json
{
  "success": true,
  "activeStudents": 420,
  "activeFaculty": 38,
  "openJobPostings": 12,
  "overdueFeeCount": 19,
  "totalOverdueBalance": 145000.00,
  "generatedAt": "2026-12-18T02:00:00.000Z"
}
```

---

### 1.3 `GET /smartcampus/v1/students/{studentId}`

Returns a consolidated summary for a single `Student__c` Salesforce Id.

**Path Parameters:**
- `studentId` *(required)* — 15- or 18-character Salesforce `Student__c` Id.

**Response (`StudentSummaryResponse`):**
```json
{
  "success": true,
  "student": { "id": "a01...", "name": "Aarav Sharma" },
  "attendancePercentage": 92.5,
  "feeRecordCount": 2,
  "totalBalanceAmount": 12000.00,
  "examResultCount": 6
}
```

**Error Responses:**
- `400 VALIDATION_ERROR` — Invalid `studentId` format.
- `404 NOT_FOUND` — Student record does not exist or is inaccessible.

---

### 1.4 `POST /smartcampus/v1/attendance`

Ingests bulk attendance records via `AttendanceService.recordBulkAttendance` and publishes a `Campus_Event__e` (`Event_Type__c = 'ATTENDANCE_SYNCED'`).

**Request Body (`AttendanceWebhookRequest`):**
```json
{
  "records": [
    {
      "studentId": "a01XXXXXXXXXXXXXXX",
      "classScheduleId": "a07XXXXXXXXXXXXXXX",
      "facultyId": "a02XXXXXXXXXXXXXXX",
      "attendanceDate": "2026-12-18",
      "attendanceStatus": "Present",
      "attendanceMethod": "Biometric",
      "checkInTime": "2026-12-18T09:00:00.000Z",
      "remarks": "On time"
    }
  ]
}
```
> If `checkInTime` is omitted and `attendanceStatus` is `"Present"`, `CampusRestApi` defaults `Check_In_Time__c` to `Datetime.now()`.

**Response (`201 Created` — `WebhookResponse`):**
```json
{
  "success": true,
  "eventType": "ATTENDANCE_SYNCED",
  "processedCount": 1,
  "recordIds": ["a08XXXXXXXXXXXXXXX"],
  "message": "Recorded 1 attendance record(s)."
}
```

---

### 1.5 `POST /smartcampus/v1/payments`

Ingests bulk payment records via `FeePaymentService.recordPayments` and publishes a `Campus_Event__e` (`Event_Type__c = 'PAYMENT_RECEIVED'`).

**Request Body (`PaymentWebhookRequest`):**
```json
{
  "payments": [
    {
      "studentId": "a01XXXXXXXXXXXXXXX",
      "studentFeeId": "a0CXXXXXXXXXXXXXXX",
      "paymentAmount": 25000.00,
      "paymentDate": "2026-12-18",
      "paymentMethod": "UPI",
      "paymentStatus": "Completed",
      "transactionId": "TXN-2026-99881",
      "paymentReference": "REF-99881"
    }
  ]
}
```

**Response (`201 Created` — `WebhookResponse`):**
```json
{
  "success": true,
  "eventType": "PAYMENT_RECEIVED",
  "processedCount": 1,
  "recordIds": ["a0DXXXXXXXXXXXXXXX"],
  "message": "Recorded 1 payment record(s)."
}
```

**Error Codes (`CampusRestApi`):**
- `400 INVALID_JSON` — Malformed JSON payload.
- `400 VALIDATION_ERROR` — Missing required fields or invalid Salesforce Id.
- `400 DML_VALIDATION_ERROR` — Salesforce validation rule or DML failure.
- `404 ROUTE_NOT_FOUND` — Unsupported route path.
- `500 INTERNAL_ERROR` — Unexpected server exception (logged via `CampusLogger`).

---

## 2. Outbound Integration (`CampusExternalCalloutService`)

`CampusExternalCalloutService` (`public with sharing`) dispatches outbound REST calls using the Named Credential `callout:Campus_External_API` (`https://api.smartcampus.example.com/v1`).

### Key Configuration
- **Named Credential**: `Campus_External_API`
- **Timeout**: `10000` ms (`DEFAULT_TIMEOUT_MS`)
- **Retry Policy**: Up to `3` attempts (`MAX_ATTEMPTS`) on HTTP `5xx` responses or `System.CalloutException` timeouts.
- **4xx Handling**: Fails fast and throws `CampusException.IntegrationException` without retrying.

### Public Methods
- `sendEventPayload(String eventType, String recordId, Map<String, Object> payload)` — Wraps the payload in a standard JSON envelope (`eventType`, `recordId`, `timestamp`, `payload`) and POSTs to `/events`.
- `postJson(String relativePath, String jsonBody)` — Executes HTTP `POST` with retry.
- `getJson(String relativePath)` — Executes HTTP `GET` with retry.
- `executeWithRetry(String method, String relativePath, String body)` — Core retry/telemetry engine returning `CalloutResponse` (`success`, `statusCode`, `attempts`, `externalReferenceId`, `message`, `rawBody`).

### Asynchronous Dispatch (`CampusIntegrationQueueable` & `CampusNightlyBatch`)
- **`CampusIntegrationQueueable`**: Implements `Queueable, Database.AllowsCallouts` to invoke `CampusExternalCalloutService.sendEventPayload(...)` asynchronously and publish `EXTERNAL_SYNC_COMPLETED` or `EXTERNAL_SYNC_FAILED` events to `Campus_Event__e`.
- **`CampusNightlyBatch`**: Implements `Database.Batchable<SObject>, Database.Stateful, Schedulable` (default cron `0 0 2 * * ?`, batch size `200`). Marks past-due `Pending`/`Partially Paid` `Student_Fee__c` records as `Overdue`, creates student reminder `Notification__c` records, publishes `FEE_OVERDUE_DETECTED` events, and enqueues `CampusIntegrationQueueable`.

---

## 3. Platform Event (`Campus_Event__e`)

| Field API Name | Type | Length | Description |
| :--- | :--- | :--- | :--- |
| `Event_Type__c` | Text | 80 | Event category (e.g., `ATTENDANCE_SYNCED`, `PAYMENT_RECEIVED`, `FEE_OVERDUE_DETECTED`, `EXTERNAL_SYNC_COMPLETED`, `EXTERNAL_SYNC_FAILED`) |
| `Record_Id__c` | Text | 18 | Primary Salesforce record Id associated with the event |
| `Payload__c` | LongTextArea | 32,768 | JSON-serialized event payload for downstream subscribers |

---

## 4. LWC Controller API (`CampusPortalController`)

`CampusPortalController` (`with sharing`) provides `@AuraEnabled` endpoints consumed by the 7 Smart Campus Lightning Web Components.

### Cacheable Read Methods (`@AuraEnabled(cacheable=true)`)

| Method | Parameters | Return Type | Purpose |
| :--- | :--- | :--- | :--- |
| `getDashboardKPIs()` | None | `CampusWrappers.DashboardKPIs` | Executive dashboard KPI metrics |
| `getDepartmentStats()` | None | `List<DepartmentStatWrapper>` | Active department student & course counts |
| `getPublishedAnnouncements(limitCount)` | `Integer limitCount` | `List<Campus_Announcement__c>` | Active published campus announcements |
| `globalSearch(searchTerm)` | `String searchTerm` | `List<SearchResultWrapper>` | SOSL search across students, faculty, courses, companies |
| `getStudents(departmentId, limitCount)` | `Id departmentId, Integer limitCount` | `List<CampusWrappers.StudentWrapper>` | Student directory filtered optionally by department |
| `getStudentPortalData(studentId)` | `Id studentId` | `StudentPortalData` | Composite student profile, enrollments, attendance, results, fees, notifications |
| `getFacultyList()` | None | `List<CampusWrappers.FacultyWrapper>` | Active faculty directory |
| `getFacultyPortalData(facultyId)` | `Id facultyId` | `FacultyPortalData` | Composite faculty profile, subjects, and schedules |
| `getClassSchedules()` | None | `List<ScheduleWrapper>` | Scheduled class sessions |
| `getStudentsForSchedule(classScheduleId)` | `Id classScheduleId` | `List<CampusWrappers.StudentWrapper>` | Enrolled students for a given class schedule |
| `getAllStudentFees(statusFilter)` | `String statusFilter` | `List<CampusWrappers.StudentFeeWrapper>` | Student fee records filtered by payment status |
| `getPlacementPortalData(studentId)` | `Id studentId` | `PlacementPortalData` | Open jobs, student applications, and interviews |

### Imperative Write / Action Methods (`@AuraEnabled`)

| Method | Parameters | Return Type | Purpose |
| :--- | :--- | :--- | :--- |
| `markNotificationRead(notificationId)` | `Id notificationId` | `void` | Marks a `Notification__c` record as `Read` |
| `recordBulkAttendance(entries, classScheduleId, attendanceDate, facultyId)` | `List<AttendanceInput>, Id, Date, Id` | `Integer` | Inserts bulk `Attendance__c` records (auto-sets `Check_In_Time__c` for Present/Late) |
| `recordFeePayment(studentFeeId, studentId, amount, paymentMethod, transactionId)` | `Id, Id, Decimal, String, String` | `CampusWrappers.StudentFeeWrapper` | Records a `Payment__c` and returns updated fee status |
| `checkJobEligibility(jobPostingId, cgpa, graduationYear)` | `Id, Decimal, Decimal` | `Boolean` | Evaluates student eligibility against `Job_Posting__c` criteria |
| `submitJobApplication(studentId, jobPostingId, cgpa, resumeUrl, coverLetter)` | `Id, Id, Decimal, String, String` | `Id` | Creates a `Job_Application__c` (`Applied_Through__c = 'Campus Placement'`) |
