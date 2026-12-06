# Hospital Management System (Salesforce)

A Salesforce-based Hospital Management System designed to manage patients, doctors, appointments, billing, medical records, and hospital operations using Salesforce platform capabilities.

## Project Overview

This project demonstrates how Salesforce can be used to streamline hospital workflows through custom objects, automation, Apex programming, Lightning Web Components, reports, dashboards, and integrations.

## Features

### Patient Management
- Patient registration using a Screen Flow.
- Patient information and medical record management.
- Patient appointment and billing tracking.

### Doctor and Department Management
- Doctor profiles and specializations.
- Department management.
- Doctor availability and workload tracking.

### Appointment Management
- Appointment creation and scheduling.
- Appointment status tracking.
- Appointment validation and conflict checks.
- Patient and doctor appointment views.

### Billing and Approvals
- Automated billing record creation.
- Billing status management.
- Emergency billing approval process.
- Approval notifications and rejection follow-up tasks.

### Automation
- Scheduled appointment reminders.
- Doctor workload automation.
- Patient appointment count updates.
- Billing-related automation.

### Lightning Web Components
- Hospital Dashboard
- Patient Search Bar
- Appointment Form
- Doctor Schedule Card

### Reports and Dashboards
- Appointment status distribution.
- Monthly revenue by department.
- Doctor performance.
- Doctor workload.
- Bed occupancy by department.
- Hospital administration dashboard.

### Integrations
- Apex REST API for patient-related operations.
- Named Credentials for secure endpoint configuration.
- SOAP service implementation.
- Asynchronous insurance claim processing.
- Mock lab-system integration endpoint.

## Project Screenshots

### Hospital Management Dashboard

![Hospital Dashboard](screenshots/hospital-dashboard.png)

### Appointment Management

![Appointment Management](screenshots/appointment-management.png)

## System Architecture

The Hospital Management System follows a Salesforce-based architecture.

```mermaid
flowchart TD
    A[Hospital Users] --> B[Salesforce Lightning UI]

    B --> C[Lightning Web Components]
    B --> D[Screen Flows and Automation]

    C --> E[Apex Controllers and Services]
    D --> F[Apex Triggers and Scheduled Jobs]

    E --> G[Salesforce Custom Objects]
    F --> G

    G --> H[Reports and Dashboards]

    E --> I[REST and SOAP Integrations]
    I --> J[External Lab and Insurance Systems]
```

### Architecture Components

- **User Interface:** Salesforce Lightning pages and Lightning Web Components.
- **Automation:** Salesforce Flows, approval processes, and scheduled jobs.
- **Business Logic:** Apex classes, triggers, and asynchronous processing.
- **Data Layer:** Custom objects for patients, doctors, appointments, billing, and medical records.
- **Integrations:** REST and SOAP services for external system communication.
- **Analytics:** Salesforce reports and dashboards for hospital operations.

## Technologies Used

- Salesforce Platform
- Apex
- SOQL and SOSL
- Lightning Web Components (LWC)
- Lightning Data Service
- Salesforce Flows
- Approval Processes
- REST API and SOAP
- Named Credentials
- Salesforce Reports and Dashboards
- Salesforce CLI
- Visual Studio Code
- Git and GitHub

## Salesforce Objects

The project uses custom objects including:

- Patient
- Doctor
- Department
- Appointment
- Billing
- Medical Record
- Patient Procedure
- Lab
- Procedure

## Security

The implementation includes:

- Custom profiles
- Permission sets and permission set groups
- Organization-Wide Defaults
- Role hierarchy
- Field-level security
- Sharing rules

## Project Structure

```text
HospitalManagementSystem/
├── config/
├── force-app/
│   └── main/
│       └── default/
│           ├── classes/
│           ├── triggers/
│           ├── lwc/
│           ├── objects/
│           ├── flows/
│           ├── layouts/
│           └── permissionsets/
├── .forceignore
├── .gitignore
├── sfdx-project.json
└── README.md
```

## Setup Instructions

1. Install Salesforce CLI.
2. Install Visual Studio Code and the Salesforce Extension Pack.
3. Clone this repository:

```bash
git clone https://github.com/Vaishnaviyarikala/HospitalManagementSystem.git
```

4. Open the project folder in Visual Studio Code.
5. Authorize your Salesforce Developer Edition org:

```bash
sf org login web
```

6. Deploy the project source:

```bash
sf project deploy start --source-dir force-app
```

7. Run Apex tests in your Salesforce org.

**Note:** Configure org-specific credentials, endpoints, users, and other environment settings securely before enabling integrations or scheduled automation. The external client app configuration is intentionally excluded from this repository.

## Author

Developed as a Salesforce Hospital Management System project.

## License

This project is available for learning and demonstration purposes.