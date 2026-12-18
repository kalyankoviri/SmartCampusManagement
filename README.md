# Smart Campus Management

An enterprise **Salesforce DX** application (API v**68.0**) for managing end-to-end university and campus operations—spanning academic departments, student enrollments, faculty schedules, attendance tracking, examinations, fee billing & payments, campus placements, executive analytics, and external ERP integrations.

---

## Key Capabilities

- **20 Custom Objects + 1 Platform Event** (`Campus_Event__e`) with 254 custom fields, 299 validation rules, 2 record types, 20 compact layouts, and 20 page layouts.
- **Enterprise Apex Architecture**: `TriggerHandler` framework, 14 object triggers/handlers, 5 domain service classes, centralized `CampusSelector`, `CampusSecurityUtil` (CRUD/FLS & `WITH USER_MODE`), `CampusLogger`, and `CampusWrappers`.
- **Lightning Experience Portal**: `Smart_Campus` App, `Smart_Campus_Home` FlexiPage, `CampusPortalController`, and 7 Lightning Web Components (`campusAppContainer`, `campusDashboard`, `studentPortal`, `facultyPortal`, `attendanceScreen`, `financePortal`, `placementPortal`).
- **Declarative Automation**: 5 Record-Triggered Flows, 1 Approval Process (`Job_Posting__c.Job_Posting_Approval`), 1 Workflow, and 4 Email Templates.
- **Integrations & Async Apex**: `CampusRestApi` (`/smartcampus/v1/*`), `CampusExternalCalloutService` (`Campus_External_API` Named Credential), `CampusIntegrationQueueable`, and `CampusNightlyBatch`.
- **Analytics**: 5 Custom Report Types, 6 Reports, and `Smart_Campus_Executive_Dashboard`.

---

## 12-Phase Delivery Summary

| Phase | Scope | Key Deliverables |
| :--- | :--- | :--- |
| **Phase 1** | Data Model & Schema | 20 Custom Objects, 254 Custom Fields, 299 Validation Rules, 2 Record Types, 20 Compact Layouts |
| **Phase 2** | UI Layouts, Tabs & App | 20 Page Layouts, 20 Custom Tabs, `Smart_Campus` Lightning Application |
| **Phase 3** | Security & Governance | 5 Roles, 6 Permission Sets, 2 Public Groups, 2 Queues |
| **Phase 4** | Apex Foundation | `CampusConstants`, `CampusException`, `CampusLogger`, `CampusSecurityUtil`, `CampusSelector`, `CampusWrappers`, `TriggerHandler` |
| **Phase 5** | Triggers & Business Services | 14 Triggers & Handlers, 5 Domain Services (`StudentEnrollmentService`, `AttendanceService`, `ExaminationResultService`, `FeePaymentService`, `PlacementService`) |
| **Phase 6** | Declarative Automation | 5 Flows, 4 Email Templates, `Job_Posting_Approval` Approval Process, `Job_Posting__c` Workflow |
| **Phase 7** | LWC Portals & Controller | `CampusPortalController`, 7 LWCs, `Smart_Campus_Home` FlexiPage |
| **Phase 8** | Integrations & Async Apex | `CampusRestApi`, `CampusExternalCalloutService`, `CampusIntegrationQueueable`, `CampusNightlyBatch`, `Campus_Event__e`, `Campus_External_API` |
| **Phase 9** | Reports & Dashboards | 5 Report Types, 6 Reports (`Smart_Campus_Reports`), `Smart_Campus_Executive_Dashboard` |
| **Phase 10** | Enterprise Security Review | Sharing, CRUD/FLS (`WITH USER_MODE`), SOQL injection & input validation audit |
| **Phase 11** | Full Deployment & Testing | Deployed to `SmartCampusOrg`; **132/132** Apex tests passing across 19 test classes (**91%** test run coverage) |
| **Phase 12** | Documentation & Manifest | Regenerated `manifest/package.xml` and enterprise `docs/` suite |

---

## Documentation

- [Architecture Guide](docs/ARCHITECTURE.md) — System architecture, ER diagram, sequence diagram, LWC component diagram, and folder structure
- [API & Integration Documentation](docs/API_DOCUMENTATION.md) — `CampusRestApi` (`/smartcampus/v1/*`), `CampusExternalCalloutService`, `Campus_Event__e`, and `CampusPortalController`
- [Deployment Guide](docs/DEPLOYMENT_GUIDE.md) — Manifest deployment, phased bootstrap, post-deploy setup, and verification
- [Developer Guide](docs/DEVELOPER_GUIDE.md) — Coding standards, testing, validation rules, and extension patterns
- [User Guide](docs/USER_GUIDE.md) — Personas, permission sets, portal walkthroughs, and analytics
- [Release Notes](docs/RELEASE_NOTES.md) — v1.0.0 release summary

---

## Quick Start

```bash
# Deploy all metadata using the regenerated manifest
sf project deploy start --manifest manifest/package.xml --target-org SmartCampusOrg

# Run all Apex tests with code coverage
sf apex run test --test-level RunLocalTests --code-coverage --result-format human --target-org SmartCampusOrg
```
