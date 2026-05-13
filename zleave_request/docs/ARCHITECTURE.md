# 🏗️ Architecture Deep-Dive

## RAP Layer Overview

This project implements a **managed RAP Business Object** with draft capability.

### What "Managed" Means
In managed RAP, the RAP framework handles all CRUD operations on the database automatically. You only write code for:
- Custom actions (e.g., Approve)
- Validations
- Determinations
- Feature control

You do **NOT** write `INSERT`, `UPDATE`, or `DELETE` statements. This is Clean Core.

---

## Object Dependency Chain

```
ZLEAVE_REQUEST (Table)
    │
    └──► ZI_LeaveRequest (Interface CDS View — BO Root)
              │
              ├──► ZI_LeaveRequest (BDEF — Interface Behavior)
              │         │
              │         └──► ZBP_LeaveRequest (ABAP Class — Implementation)
              │
              └──► ZC_LeaveRequest (Projection CDS View — UI)
                        │
                        └──► ZC_LeaveRequest (BDEF — Projection Behavior)
                                  │
                                  └──► ZSD_LeaveRequest (Service Definition)
                                            │
                                            └──► ZLEAVE_REQUEST_UI_O4 (Service Binding)
                                                      │
                                                      └──► Fiori Elements App (Browser)
```

---

## Key RAP Concepts Used

### 1. Draft-Enabled BO
Draft allows users to save incomplete records without triggering validations.
- `ZLEAVE_REQ_D` (auto-generated draft table) stores drafts
- Users can `Save Draft` → edit later → `Activate` to persist

### 2. EML (Entity Manipulation Language)
Used throughout the behavior implementation instead of classic SQL:

```abap
" EML Read — instead of SELECT
READ ENTITIES OF zi_leaverequest IN LOCAL MODE
  ENTITY leaverequest
    FIELDS ( status )
    WITH CORRESPONDING #( keys )
  RESULT DATA(lt_leave).

" EML Modify — instead of UPDATE
MODIFY ENTITIES OF zi_leaverequest IN LOCAL MODE
  ENTITY leaverequest
    UPDATE FIELDS ( status )
    WITH VALUE #( ... ).
```

### 3. Feature Control (instance-based)
The `approveRequest` action uses `features: instance`, meaning:
- The framework calls a method to determine if the button should be enabled
- Can be extended to hide the button for already-approved records

### 4. Determinations
Run automatically on certain triggers:
- `setInitialStatus` → fires on CREATE, sets Status = 'PENDING'
- `setAdminData` → fires on CREATE + UPDATE, fills audit fields

### 5. Validations
Run on SAVE (before commit):
- `validateDates` — checks date logic
- `validateMandatory` — checks required fields
- `validateStatus` — blocks edits to approved records

---

## Data Model

```
ZLEAVE_REQUEST
┌──────────────────────┬────────────┬────────────────────────────────┐
│ Field                │ Type       │ Description                    │
├──────────────────────┼────────────┼────────────────────────────────┤
│ CLIENT               │ CLNT(3)    │ SAP Client (auto-managed)      │
│ REQUEST_UUID (KEY)   │ RAW(16)    │ UUID - Primary Key             │
│ EMPLOYEE_ID          │ CHAR(10)   │ Employee identifier            │
│ LEAVE_TYPE           │ CHAR(10)   │ ANNUAL / SICK / UNPAID         │
│ START_DATE           │ DATS       │ Leave start                    │
│ END_DATE             │ DATS       │ Leave end                      │
│ STATUS               │ CHAR(10)   │ PENDING / APPROVED / REJECTED  │
│ REASON               │ CHAR(250)  │ Reason text                    │
│ CREATED_BY           │ CHAR(12)   │ User who created               │
│ CREATED_AT           │ UTCLONG    │ Creation timestamp             │
│ LAST_CHANGED_BY      │ CHAR(12)   │ User who last modified         │
│ LAST_CHANGED_AT      │ UTCLONG    │ Last modification timestamp    │
│ LOCAL_LAST_CHANGED_AT│ UTCLONG    │ Used for ETag (optimistic lock)│
└──────────────────────┴────────────┴────────────────────────────────┘
```

---

## Clean Core Compliance

| Rule | Compliant? | Evidence |
|---|---|---|
| Z-namespace only | ✅ | All objects prefixed with Z |
| No SAP standard modification | ✅ | No includes or exits modified |
| Only released APIs | ✅ | `cl_system_uuid`, `cl_abap_context_info` |
| No direct DB access in BL | ✅ | EML used everywhere |
| ADT only (no SE80) | ✅ | All source in Eclipse format |
| OData V4 (not V2) | ✅ | Service Binding set to V4 |
| RAP as programming model | ✅ | Managed implementation |

---

## Possible Enhancements (Next Steps)

1. **Value Helps** — Add `@Consumption.valueHelpDefinition` for LeaveType field
2. **Business Events** — Publish a RAP business event when a request is approved
3. **Email Notification** — Trigger via side-effect after approval
4. **Second BO Node** — Add `LeaveBalance` as a composition child
5. **Unit Tests** — Write `CL_ABAP_BEHV_TEST_ENVIRONMENT` based unit tests
6. **Authorization Objects** — Add proper auth check in BDEF
