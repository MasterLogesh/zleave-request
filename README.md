# 🗓️ ZLEAVE_REQUEST — SAP ABAP Cloud Leave Request App

A beginner-friendly SAP ABAP Cloud project built using the **ABAP RESTful Application Programming Model (RAP)** and **Clean Core principles**.

Built as a portfolio project for freshers who have completed:
> **SAP Certified - Back-End Developer - ABAP Cloud**

---

## 📌 What This App Does

A simple **Employee Leave Request Management** application that allows:
- Employees to **create, edit, and delete** leave requests
- Draft-enabled editing (save without submitting)
- A custom **Approve** action to approve requests
- Validations on date ranges and mandatory fields
- Auto-generated **SAP Fiori Elements** List Report + Object Page UI

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────┐
│         SAP Fiori Elements UI               │
│     (List Report + Object Page)             │
└────────────────┬────────────────────────────┘
                 │ OData V4
┌────────────────▼────────────────────────────┐
│   Service Binding: ZLEAVE_REQUEST_UI_O4     │
│   Service Definition: ZSD_LEAVE_REQUEST     │
└────────────────┬────────────────────────────┘
                 │
┌────────────────▼────────────────────────────┐
│  Behavior Definition: ZI_LEAVEREQUEST       │
│  Behavior Implementation: ZBP_LEAVEREQUEST  │
└────────────────┬────────────────────────────┘
                 │
┌────────────────▼────────────────────────────┐
│   CDS Root View: ZI_LeaveRequest            │
│   CDS Projection: ZC_LeaveRequest           │
└────────────────┬────────────────────────────┘
                 │
┌────────────────▼────────────────────────────┐
│   Database Table: ZLEAVE_REQUEST            │
└─────────────────────────────────────────────┘
```

---

## 📁 Project Structure

```
zleave_request/
├── src/
│   ├── db/
│   │   └── zleave_request.tabl.xml          # Database Table
│   ├── cds/
│   │   ├── zi_leaverequest.ddls.asddls      # Interface CDS View (Root)
│   │   └── zc_leaverequest.ddls.asddls      # Projection CDS View (UI)
│   ├── bdef/
│   │   ├── zi_leaverequest.bdef.asbdef      # Behavior Definition (Interface)
│   │   └── zc_leaverequest.bdef.asbdef      # Behavior Definition (Projection)
│   ├── bimpl/
│   │   └── zbp_leaverequest.clas.abap       # Behavior Implementation Class
│   └── service/
│       ├── zsd_leaverequest.srvd.asdsrvd    # Service Definition
│       └── zleave_request_ui_o4.srvb.asdsrvb # Service Binding
├── docs/
│   ├── SETUP.md                             # Setup & deployment guide
│   └── ARCHITECTURE.md                      # Detailed architecture notes
├── .abapgit.xml                             # abapGit project config
└── README.md
```

---

## 🚀 Getting Started

### Prerequisites
- Eclipse with **ABAP Development Tools (ADT)** installed
- Access to **SAP BTP ABAP Environment** (Trial is fine) or **SAP S/4HANA Cloud**
- **abapGit** plugin installed in Eclipse

### Installation Steps

1. **Clone this repo** to your local machine
2. **Open Eclipse ADT** and connect to your ABAP system
3. Open the **abapGit** view: `Window → Show View → abapGit Repositories`
4. Click **+** (New Repository), choose **Link to existing repo**, paste the GitHub URL
5. Select package `ZLEAVE_REQUEST` (create it if it doesn't exist)
6. Click **Pull** — abapGit will import all objects
7. **Activate** all objects (Ctrl+Shift+F3 → Activate All)
8. Open the Service Binding `ZLEAVE_REQUEST_UI_O4` → Click **Publish**
9. Click **Preview** to launch the Fiori app

---

## 🧱 Objects Created

| Object Name | Type | Description |
|---|---|---|
| `ZLEAVE_REQUEST` | Database Table | Stores leave request data |
| `ZI_LEAVEREQUEST` | CDS View | Interface/BO root view |
| `ZC_LEAVEREQUEST` | CDS View | Projection view for UI |
| `ZI_LEAVEREQUEST` | Behavior Definition | BO behavior (interface) |
| `ZC_LEAVEREQUEST` | Behavior Definition | Projection behavior |
| `ZBP_LEAVEREQUEST` | ABAP Class | Behavior implementation |
| `ZSD_LEAVEREQUEST` | Service Definition | Exposes the BO as a service |
| `ZLEAVE_REQUEST_UI_O4` | Service Binding | OData V4 UI binding |

---

## ✅ RAP Features Demonstrated

- [x] Draft-enabled Business Object
- [x] EML (Entity Manipulation Language) usage
- [x] Custom action (`ApproveRequest`)
- [x] Field validations (date range, mandatory fields)
- [x] Feature control (disable Approve if already approved)
- [x] `@UI` annotations for Fiori Elements
- [x] OData V4 Service

---

## 🧹 Clean Core Principles Applied

- ✅ No modification of SAP standard objects
- ✅ Z-namespace only
- ✅ Only released SAP APIs used
- ✅ No direct DB writes — EML used exclusively
- ✅ No classic transactions (SE80, SM30, etc.)
- ✅ Developed entirely in Eclipse ADT

---

## 📖 Learning References

- [RAP100 Workshop (SAP Official)](https://github.com/SAP-samples/abap-platform-rap100)
- [RAP Developer Guide – SAP Help Portal](https://help.sap.com/docs/abap-cloud/abap-rap/abap-restful-application-programming-model)
- [ABAP Cloud Community](https://community.sap.com/topics/abap)
- [SAP BTP Trial Signup](https://www.sap.com/products/technology-platform/trial.html)

---

## 👤 Author

**LOGESHWARAN P**
SAP Certified – Back-End Developer – ABAP Cloud
[[LinkedIn Profile](https://www.linkedin.com/in/logeswaran-dev/)] | [[GitHub Profile](https://github.com/MasterLogesh)]

---

## 📄 License

This project is licensed under the MIT License.
