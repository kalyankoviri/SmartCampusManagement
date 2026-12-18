# Smart Campus Management — Deployment Guide

## 1. Prerequisites

- **Salesforce CLI (`sf`)**: v2.x or later (`sf --version`)
- **Target Org**: Developer Edition, Sandbox, or Scratch Org on API version **68.0**
- **Node.js & npm**: Required for LWC Jest unit tests, ESLint, and Prettier (`package.json`)
- **Git**: Source control for tracking metadata

---

## 2. Environment Setup & Authentication

1. Clone the repository and install Node dev dependencies:
   ```bash
   git clone <repository-url>
   cd SmartCampusManagement
   npm install
   ```
2. Authenticate to your target Salesforce org (e.g., `SmartCampusOrg`):
   ```bash
   sf org login web --alias SmartCampusOrg --set-default
   ```
3. Verify org connectivity:
   ```bash
   sf org display --target-org SmartCampusOrg
   ```

---

## 3. Deploying via Manifest (`manifest/package.xml`)

The complete Smart Campus metadata inventory (Custom Objects, Fields, Validation Rules, Record Types, Compact Layouts, Layouts, Tabs, App, FlexiPage, Permission Sets, Roles, Groups, Queues, Email Templates, Approval Process, Workflows, Flows, Apex Classes, Triggers, LWCs, Named Credential, Report Types, Reports, and Dashboard) is defined in `manifest/package.xml`.

### Full Deployment
```bash
sf project deploy start --manifest manifest/package.xml --target-org SmartCampusOrg
```

### Validate Deployment (Check-Only with Local Tests)
```bash
sf project deploy start \
  --manifest manifest/package.xml \
  --target-org SmartCampusOrg \
  --dry-run \
  --test-level RunLocalTests
```

---

## 4. Phased Deployment Order (Clean Org Bootstrap)

When bootstrapping a brand-new org where dependencies matter, deploy in the following sequence:

1. **Data Model & Foundation**:
   ```bash
   sf project deploy start --source-dir force-app/main/default/objects --target-org SmartCampusOrg
   ```
2. **Security, Roles, Groups, Queues & Layouts**:
   ```bash
   sf project deploy start \
     --source-dir force-app/main/default/roles \
     --source-dir force-app/main/default/groups \
     --source-dir force-app/main/default/queues \
     --source-dir force-app/main/default/permissionsets \
     --source-dir force-app/main/default/layouts \
     --source-dir force-app/main/default/tabs \
     --target-org SmartCampusOrg
   ```
3. **Apex Classes & Triggers** (includes `CampusConstants`, `CampusException`, `CampusLogger`, `CampusSecurityUtil`, `CampusSelector`, `CampusWrappers`, `TriggerHandler`, 14 triggers/handlers, 5 services, `CampusPortalController`, integration classes, and 19 test classes):
   ```bash
   sf project deploy start \
     --source-dir force-app/main/default/classes \
     --source-dir force-app/main/default/triggers \
     --target-org SmartCampusOrg
   ```
4. **Automation & Email Templates**:
   ```bash
   sf project deploy start \
     --source-dir force-app/main/default/email \
     --source-dir force-app/main/default/workflows \
     --source-dir force-app/main/default/approvalProcesses \
     --source-dir force-app/main/default/flows \
     --target-org SmartCampusOrg
   ```
5. **UI, Integration & Analytics**:
   ```bash
   sf project deploy start \
     --source-dir force-app/main/default/namedCredentials \
     --source-dir force-app/main/default/lwc \
     --source-dir force-app/main/default/flexipages \
     --source-dir force-app/main/default/applications \
     --source-dir force-app/main/default/reportTypes \
     --source-dir force-app/main/default/reports \
     --source-dir force-app/main/default/dashboards \
     --target-org SmartCampusOrg
   ```

---

## 5. Post-Deployment Configuration

1. **Assign Permission Sets**:
   Assign the appropriate Smart Campus permission sets to users:
   - `Smart_Campus_Admin`
   - `Smart_Campus_Faculty`
   - `Smart_Campus_Finance`
   - `Smart_Campus_Placement`
   - `Smart_Campus_Student`
   - `SmartCampusScheduleAccess`
   ```bash
   sf org assign permset --name Smart_Campus_Admin --target-org SmartCampusOrg
   ```
2. **Configure Named Credential (`Campus_External_API`)**:
   Update the endpoint URL (`https://api.smartcampus.example.com/v1`) and authentication protocol in Setup → Named Credentials for your target ERP environment.
3. **Activate Flows & Approval Process**:
   Verify that all 5 Flows (`Attendance_Notification_Automation`, `Enrollment_Confirmation_Automation`, `Student_Fee_Overdue_Notification`, `Student_Status_Notification_Automation`, `Student_Welcome_Automation`) and `Job_Posting__c.Job_Posting_Approval` are active.
4. **Schedule Nightly Fee Batch**:
   Execute in Anonymous Apex to schedule `CampusNightlyBatch` at 2:00 AM daily (`0 0 2 * * ?`):
   ```apex
   CampusNightlyBatch.scheduleNightly(null);
   ```

---

## 6. Verification & Smoke Testing

Run the full Apex test suite:
```bash
sf apex run test --test-level RunLocalTests --code-coverage --result-format human --target-org SmartCampusOrg
```
Expected baseline: **132/132 tests passing** across 19 test classes.
