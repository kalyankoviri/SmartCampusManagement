# Smart Campus Management — Enterprise Architecture

## 1. Overview

Smart Campus Management is an enterprise Salesforce DX application built on API version **68.0** that unifies academic administration, student & faculty portals, attendance tracking, examinations, fee management, campus placements, analytics, and external ERP integrations.

The architecture follows a layered enterprise pattern:
- **Presentation Layer**: Lightning Web Components (`lwc/`), `Smart_Campus` Lightning App, and `Smart_Campus_Home` FlexiPage.
- **Controller Layer**: `CampusPortalController` (`with sharing`, `@AuraEnabled` endpoints with DTO wrappers).
- **Service Layer**: Domain-focused Apex services (`StudentEnrollmentService`, `AttendanceService`, `ExaminationResultService`, `FeePaymentService`, `PlacementService`).
- **Domain / Trigger Layer**: `TriggerHandler` base framework with recursion guards and 14 object-specific triggers/handlers.
- **Selector & Shared Utilities**: `CampusSelector`, `CampusSecurityUtil` (CRUD/FLS enforcement), `CampusLogger`, `CampusConstants`, `CampusException`, and `CampusWrappers`.
- **Integration & Async Layer**: `CampusRestApi` (`/smartcampus/v1/*`), `CampusExternalCalloutService` (via `Campus_External_API` Named Credential), `CampusIntegrationQueueable`, `CampusNightlyBatch`, and `Campus_Event__e` Platform Event.
- **Declarative Automation & Analytics**: 5 Record-Triggered Flows, 1 Approval Process, 1 Workflow Rule, 5 Custom Report Types, 6 Reports, and `Smart_Campus_Executive_Dashboard`.

---

## 2. System Architecture Diagram

```mermaid
flowchart TB
    subgraph External["External Systems & ERP"]
        ERP["External ERP / Biometric / Payment Gateway"]
    end

    subgraph Presentation["Presentation Layer (Lightning Experience)"]
        APP["Smart_Campus App & Smart_Campus_Home FlexiPage"]
        LWC_CONTAINER["campusAppContainer"]
        LWC_DASH["campusDashboard"]
        LWC_STU["studentPortal"]
        LWC_FAC["facultyPortal"]
        LWC_ATT["attendanceScreen"]
        LWC_FIN["financePortal"]
        LWC_PLC["placementPortal"]
        APP --> LWC_CONTAINER
        LWC_CONTAINER --> LWC_DASH
        LWC_CONTAINER --> LWC_STU
        LWC_CONTAINER --> LWC_FAC
        LWC_CONTAINER --> LWC_ATT
        LWC_CONTAINER --> LWC_FIN
        LWC_CONTAINER --> LWC_PLC
    end

    subgraph Controller["Controller Layer"]
        CTRL["CampusPortalController (with sharing)"]
    end

    subgraph Services["Service & Integration Layer"]
        SVC_ENR["StudentEnrollmentService"]
        SVC_ATT["AttendanceService"]
        SVC_EXM["ExaminationResultService"]
        SVC_FEE["FeePaymentService"]
        SVC_PLC["PlacementService"]
        REST["CampusRestApi (/smartcampus/v1/*)"]
        CALLOUT["CampusExternalCalloutService"]
        QUEUE["CampusIntegrationQueueable"]
        BATCH["CampusNightlyBatch (Schedulable/Batchable)"]
    end

    subgraph Domain["Domain & Security Foundation"]
        TH["TriggerHandler + 14 Object Trigger Handlers"]
        SEL["CampusSelector (WITH USER_MODE)"]
        SEC["CampusSecurityUtil (CRUD/FLS)"]
        LOG["CampusLogger & CampusWrappers"]
    end

    subgraph Platform["Salesforce Platform Data & Automation"]
        OBJS[("20 Custom Objects")]
        EVT(["Campus_Event__e Platform Event"])
        FLOWS["5 Flows, 1 Approval Process, 1 Workflow"]
        ANALYTICS["5 ReportTypes, 6 Reports, 1 Dashboard"]
        NC["Named Credential: Campus_External_API"]
    end

    LWC_DASH & LWC_STU & LWC_FAC & LWC_ATT & LWC_FIN & LWC_PLC --> CTRL
    CTRL --> SVC_ENR & SVC_ATT & SVC_EXM & SVC_FEE & SVC_PLC
    CTRL --> SEL & SEC
    REST --> SVC_ATT & SVC_FEE & SEL
    REST --> EVT
    BATCH --> SEC & LOG & EVT & QUEUE
    QUEUE --> CALLOUT --> NC --> ERP
    ERP -->|HTTP GET/POST| REST
    SVC_ENR & SVC_ATT & SVC_EXM & SVC_FEE & SVC_PLC --> OBJS
    OBJS --> TH --> LOG
    OBJS --> FLOWS
    OBJS --> ANALYTICS
```

---

## 3. Entity-Relationship (ER) Diagram

```mermaid
erDiagram
    Department__c ||--o{ Course__c : "offers"
    Department__c ||--o{ Faculty__c : "employs"
    Department__c ||--o{ Student__c : "enrolls"

    Course__c ||--o{ Course_Subject__c : "contains"
    Course__c ||--o{ Student_Enrollment__c : "has"
    Course__c ||--o{ Fee_Structure__c : "defines"

    Academic_Term__c ||--o{ Student_Enrollment__c : "scopes"
    Academic_Term__c ||--o{ Class_Schedule__c : "schedules"
    Academic_Term__c ||--o{ Examination__c : "hosts"
    Academic_Term__c ||--o{ Fee_Structure__c : "applies_to"

    Student__c ||--o{ Student_Enrollment__c : "registers"
    Student__c ||--o{ Attendance__c : "marks"
    Student__c ||--o{ Exam_Result__c : "achieves"
    Student__c ||--o{ Student_Fee__c : "owes"
    Student__c ||--o{ Payment__c : "submits"
    Student__c ||--o{ Job_Application__c : "applies"
    Student__c ||--o{ Interview__c : "attends"
    Student__c ||--o{ Notification__c : "receives"

    Course_Subject__c ||--o{ Class_Schedule__c : "scheduled_in"
    Course_Subject__c ||--o{ Examination__c : "assessed_by"
    Faculty__c ||--o{ Class_Schedule__c : "teaches"
    Faculty__c ||--o{ Attendance__c : "records"
    Faculty__c ||--o{ Notification__c : "receives"

    Class_Schedule__c ||--o{ Attendance__c : "tracks"
    Examination__c ||--o{ Exam_Result__c : "produces"

    Fee_Structure__c ||--o{ Student_Fee__c : "generates"
    Student_Fee__c ||--o{ Payment__c : "settled_by"

    Company__c ||--o{ Job_Posting__c : "publishes"
    Job_Posting__c ||--o{ Job_Application__c : "receives"
    Job_Application__c ||--o{ Interview__c : "leads_to"
```

> **Note:** `Campus_Announcement__c` is a standalone campus-wide communication object, and `Campus_Event__e` is a Platform Event used for decoupled telemetry and ERP synchronization.

---

## 4. End-to-End Sequence Diagram

The following sequence illustrates inbound attendance/payment webhook ingestion via `CampusRestApi`, service processing, Platform Event emission, and asynchronous outbound ERP synchronization.

```mermaid
sequenceDiagram
    autonumber
    participant Ext as External Biometric / ERP
    participant API as CampusRestApi (/smartcampus/v1/*)
    participant Svc as AttendanceService / FeePaymentService
    participant DB as Salesforce DB & Triggers
    participant Bus as Campus_Event__e
    participant Q as CampusIntegrationQueueable
    participant Out as CampusExternalCalloutService

    Ext->>API: POST /services/apexrest/smartcampus/v1/attendance
    API->>API: Parse & validate JSON + Salesforce Ids
    API->>Svc: recordBulkAttendance(records)
    Svc->>DB: Enforce FLS & insert Attendance__c
    DB-->>Svc: Inserted Attendance__c Ids
    Svc-->>API: List<Attendance__c>
    API->>Bus: EventBus.publish(ATTENDANCE_SYNCED)
    API-->>Ext: HTTP 201 WebhookResponse (recordIds)

    Note over Q,Out: Async Outbound Sync (from CampusNightlyBatch or Queueable)
    Q->>Out: sendEventPayload(eventType, recordId, payload)
    Out->>Ext: POST callout:Campus_External_API/events (with 3x retry on 5xx/timeout)
    Ext-->>Out: HTTP 200 { externalReferenceId }
    Out-->>Q: CalloutResponse
    Q->>Bus: EventBus.publish(EXTERNAL_SYNC_COMPLETED)
```

---

## 5. LWC Component Diagram

```mermaid
flowchart LR
    PAGE["Smart_Campus_Home.flexipage"] --> APP["campusAppContainer"]
    APP --> DASH["campusDashboard<br/>(KPIs, Dept Stats, Announcements)"]
    APP --> STU["studentPortal<br/>(Enrollments, Attendance, Results, Fees, Notifications)"]
    APP --> FAC["facultyPortal<br/>(Assigned Subjects & Class Schedules)"]
    APP --> ATT["attendanceScreen<br/>(Bulk Attendance Marking)"]
    APP --> FIN["financePortal<br/>(Fee Ledger & Payment Recording)"]
    APP --> PLC["placementPortal<br/>(Open Jobs, Eligibility Check, Applications, Interviews)"]

    DASH & STU & FAC & ATT & FIN & PLC --> CTRL["CampusPortalController"]
```

---

## 6. Repository Folder Structure

```text
SmartCampusManagement/
├── config/                         # Scratch org definition files
├── docs/                           # Enterprise documentation (Phase 12)
│   ├── API_DOCUMENTATION.md
│   ├── ARCHITECTURE.md
│   ├── DEPLOYMENT_GUIDE.md
│   ├── DEVELOPER_GUIDE.md
│   ├── RELEASE_NOTES.md
│   └── USER_GUIDE.md
├── force-app/main/default/
│   ├── applications/               # Smart_Campus.app-meta.xml
│   ├── approvalProcesses/          # Job_Posting__c.Job_Posting_Approval
│   ├── classes/                    # 50 Apex classes (services, handlers, tests, REST, batch)
│   ├── dashboards/                 # Smart_Campus_Dashboards + Executive Dashboard
│   ├── email/                      # Smart_Campus_Templates (4 HTML/text templates)
│   ├── flexipages/                 # Smart_Campus_Home.flexipage-meta.xml
│   ├── flows/                      # 5 record-triggered automation flows
│   ├── groups/                     # Campus_Faculty_Group, Placement_Team_Group
│   ├── layouts/                    # 20 page layouts
│   ├── lwc/                        # 7 Lightning Web Components
│   ├── namedCredentials/           # Campus_External_API
│   ├── objects/                    # 20 custom objects + Campus_Event__e (fields, VRs, RTs, CLs)
│   ├── permissionsets/             # 6 permission sets (Admin, Faculty, Finance, Placement, Student, ScheduleAccess)
│   ├── queues/                     # Fee_Approval_Queue, Placement_Review_Queue
│   ├── reportTypes/                # 5 custom report types
│   ├── reports/                    # Smart_Campus_Reports + 6 reports
│   ├── roles/                      # 5 role hierarchy definitions
│   ├── tabs/                       # 20 custom object tabs
│   ├── triggers/                   # 14 Apex triggers
│   └── workflows/                  # Job_Posting__c workflow rules
├── manifest/
│   └── package.xml                 # Complete Phase 1–12 deployment manifest (API v68.0)
├── scripts/                        # Apex/SOQL utility scripts
├── README.md                       # Project overview & documentation index
└── sfdx-project.json               # SFDX project configuration (sourceApiVersion 68.0)
```
