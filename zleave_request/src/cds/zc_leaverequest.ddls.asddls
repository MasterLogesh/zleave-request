@EndUserText.label: 'Leave Request - Projection View (UI)'
@AccessControl.authorizationCheck: #NOT_REQUIRED

@Metadata.allowExtensions: true

@UI.headerInfo: {
  typeName:       'Leave Request',
  typeNamePlural: 'Leave Requests',
  title:          { type: #STANDARD, value: 'EmployeeID' },
  description:    { type: #STANDARD, value: 'LeaveType' }
}

define root view entity ZC_LeaveRequest
  provider contract transactional_query
  as projection on ZI_LeaveRequest

{
      ///////////////////////////////////////////////////////////////
      // Key
      ///////////////////////////////////////////////////////////////
      @UI.facet: [
        {
          id:       'LeaveRequestFacet',
          purpose:  #STANDARD,
          type:     #IDENTIFICATION_REFERENCE,
          label:    'Leave Request Details',
          position: 10
        }
      ]
  key RequestUUID,

      ///////////////////////////////////////////////////////////////
      // Employee & Leave Info
      ///////////////////////////////////////////////////////////////
      @UI: {
        lineItem:       [{ position: 10, label: 'Employee ID' }],
        identification: [{ position: 10 }],
        selectionField: [{ position: 10 }]
      }
      EmployeeID,

      @UI: {
        lineItem:       [{ position: 20, label: 'Leave Type' }],
        identification: [{ position: 20 }],
        selectionField: [{ position: 20 }]
      }
      LeaveType,

      @UI: {
        lineItem:       [{ position: 30, label: 'Start Date' }],
        identification: [{ position: 30 }]
      }
      StartDate,

      @UI: {
        lineItem:       [{ position: 40, label: 'End Date' }],
        identification: [{ position: 40 }]
      }
      EndDate,

      @UI: {
        lineItem:       [
          { position: 50, label: 'Status' },
          { type: #FOR_ACTION, dataAction: 'approveRequest', label: 'Approve', position: 10 }
        ],
        identification: [{ position: 50 }],
        selectionField: [{ position: 30 }]
      }
      Status,

      @UI: {
        lineItem:       [{ position: 60, label: 'Reason' }],
        identification: [{ position: 60 }]
      }
      Reason,

      ///////////////////////////////////////////////////////////////
      // Admin fields (hidden from UI, used by RAP framework)
      ///////////////////////////////////////////////////////////////
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt
}
