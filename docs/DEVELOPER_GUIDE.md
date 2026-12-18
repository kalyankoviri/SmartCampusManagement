# Smart Campus Management — Developer Guide

## 1. Coding Standards & Patterns

### 1.1 Apex Architecture Rules
- **Sharing Enforcement**: Every Apex class must declare `with sharing` (or `inherited sharing` where appropriate) unless explicitly justified.
- **CRUD & FLS Security**:
  - Use `WITH USER_MODE` in SOQL/SOSL queries (e.g., `CampusSelector`, `CampusPortalController`, `CampusRestApi`).
  - Use `CampusSecurityUtil` (`enforceReadable`, `enforceCreatable`, `enforceUpdatable`, `enforceDeletable`) before DML or query operations.
- **Trigger Framework**:
  - All 14 triggers are logic-less and delegate to a `*TriggerHandler` extending `TriggerHandler`.
  - Override `beforeInsert()`, `afterInsert()`, `beforeUpdate()`, `afterUpdate()`, `beforeDelete()`, `afterDelete()`, `afterUndelete()`.
  - Use `TriggerHandler.bypass('HandlerName')` / `clearBypass('HandlerName')` for controlled recursion prevention.
- **Selector & Service Separation**:
  - Centralize reusable SOQL in `CampusSelector`.
  - Encapsulate domain business logic in the 5 service classes (`StudentEnrollmentService`, `AttendanceService`, `ExaminationResultService`, `FeePaymentService`, `PlacementService`).
  - Use `CampusConstants` for picklist/status constants and `CampusException` (`ValidationException`, `IntegrationException`, etc.) for structured error handling.
- **Logging & Telemetry**:
  - Use `CampusLogger` (`info`, `warn`, `error`, `logException`, `addPendingNotification`) for diagnostics and governor limit tracking (`CampusLogger.getGovernorLimitSummary()`).

### 1.2 LWC Conventions
- All 7 LWCs (`campusAppContainer`, `campusDashboard`, `studentPortal`, `facultyPortal`, `attendanceScreen`, `financePortal`, `placementPortal`) communicate with `CampusPortalController`.
- Follow ESLint (`eslint.config.js`) and Prettier (`.prettierrc`) rules.

---

## 2. Local Quality Checks & Testing

### Linting & Formatting
```bash
npm run lint
npm run prettier:verify
```

### LWC Jest Unit Tests
```bash
npm run test:unit
npm run test:unit:coverage
```

### Apex Testing in Target Org
```bash
# Run a single test class
sf apex run test --class-names CampusPortalControllerTest --code-coverage --result-format human --target-org SmartCampusOrg

# Run all local tests
sf apex run test --test-level RunLocalTests --code-coverage --result-format human --target-org SmartCampusOrg
```

---

## 3. Test Classes Inventory (19 Classes)

| Category | Test Classes |
| :--- | :--- |
| **Foundation & Framework** | `CampusFoundationTest`, `TriggerHandlerTest` |
| **Services** | `CampusServiceTest` |
| **Portal Controller** | `CampusPortalControllerTest` |
| **Integration & Async** | `CampusIntegrationTest` |
| **Trigger Handlers (14)** | `AttendanceTriggerHandlerTest`, `ClassScheduleTriggerHandlerTest`, `CompanyTriggerHandlerTest`, `CourseSubjectTriggerHandlerTest`, `CourseTriggerHandlerTest`, `ExamResultTriggerHandlerTest`, `ExaminationTriggerHandlerTest`, `FacultyTriggerHandlerTest`, `FeeStructureTriggerHandlerTest`, `JobApplicationTriggerHandlerTest`, `JobPostingTriggerHandlerTest`, `PaymentTriggerHandlerTest`, `StudentFeeTriggerHandlerTest`, `StudentTriggerHandlerTest` |

---

## 4. Validation Rules & Test Data Notes

When writing Apex tests, ensure test data satisfies object validation rules:
- **`Academic_Term__c`**: `Start_Date__c >= Date.today()` for new terms, `Registration_Start_Date__c <= Registration_End_Date__c < Start_Date__c < End_Date__c`.
- **`Student_Enrollment__c`**: `Registration_Number__c` is required, and `Enrollment_Date__c >= Academic_Term__c.Start_Date__c`.
- **`Attendance__c`**: `Check_In_Time__c` is required when `Attendance_Status__c` is `Present`.
- **`Job_Application__c`**: `Applied_Through__c` is a restricted picklist (e.g., `'Campus Placement'`).

---

## 5. Extending the Platform

1. **Adding a New Service Method**: Implement in the relevant `*Service.cls`, enforce `CampusSecurityUtil` / `WITH USER_MODE`, expose via `CampusPortalController` if needed by LWC, and add unit tests in `CampusServiceTest` / `CampusPortalControllerTest`.
2. **Adding a New Webhook Route**: Add route handling in `CampusRestApi`, define request/response DTOs, publish a `Campus_Event__e` event, and cover with `CampusIntegrationTest`.
3. **Updating the Manifest**: Whenever adding new metadata, add its member entry to `manifest/package.xml` and verify with a dry-run deploy.
