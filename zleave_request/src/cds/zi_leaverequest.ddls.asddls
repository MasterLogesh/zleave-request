@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Leave Request - Interface View'

@AbapCatalog.sqlViewAppendName: 'ZI_LEAVEREQ'

define root view entity ZI_LeaveRequest
  as select from zleave_request

{
      ///////////////////////////////////////////////////////////////
      // Key Field
      ///////////////////////////////////////////////////////////////
  key request_uuid         as RequestUUID,

      ///////////////////////////////////////////////////////////////
      // Business Fields
      ///////////////////////////////////////////////////////////////
      employee_id          as EmployeeID,
      leave_type           as LeaveType,
      start_date           as StartDate,
      end_date             as EndDate,
      status               as Status,
      reason               as Reason,

      ///////////////////////////////////////////////////////////////
      // Administrative Fields (required for RAP draft/ETags)
      ///////////////////////////////////////////////////////////////
      created_by           as CreatedBy,
      created_at           as CreatedAt,
      last_changed_by      as LastChangedBy,
      last_changed_at      as LastChangedAt,
      local_last_changed_at as LocalLastChangedAt
}
