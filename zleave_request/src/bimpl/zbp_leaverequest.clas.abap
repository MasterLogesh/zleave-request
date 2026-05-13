CLASS zbp_leaverequest DEFINITION
  PUBLIC
  ABSTRACT
  FINAL
  FOR BEHAVIOR OF zi_leaverequest.

ENDCLASS.

CLASS zbp_leaverequest IMPLEMENTATION.
ENDCLASS.

"=======================================================================
" LOCAL CLASSES — Behavior Handler & Saver
"=======================================================================

"-----------------------------------------------------------------------
" CLASS lhc_LeaveRequest — Behavior Handler (Actions, Validations, Det.)
"-----------------------------------------------------------------------
CLASS lhc_leaverequest DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    " ── Custom Action ────────────────────────────────────────────────
    METHODS approve_request FOR MODIFY
      IMPORTING keys FOR ACTION leaverequest~approverequest RESULT result.

    " ── Validations ──────────────────────────────────────────────────
    METHODS validate_dates FOR VALIDATE ON SAVE
      IMPORTING keys FOR leaverequest~validatedates.

    METHODS validate_mandatory FOR VALIDATE ON SAVE
      IMPORTING keys FOR leaverequest~validatemandatory.

    METHODS validate_status FOR VALIDATE ON SAVE
      IMPORTING keys FOR leaverequest~validatestatus.

    " ── Determinations ───────────────────────────────────────────────
    METHODS set_initial_status FOR DETERMINE ON MODIFY
      IMPORTING keys FOR leaverequest~setinitialstatus.

    METHODS set_admin_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR leaverequest~setadmindata.

ENDCLASS.


CLASS lhc_leaverequest IMPLEMENTATION.

  "=====================================================================
  " ACTION: approveRequest
  " Sets Status = 'APPROVED' if currently 'PENDING'
  "=====================================================================
  METHOD approve_request.

    " Read current instance data
    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY leaverequest
        FIELDS ( status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_leaverequests)
      FAILED DATA(lt_failed).

    " Filter only PENDING requests
    DATA(lt_to_approve) = lt_leaverequests->filter( status = 'PENDING' ).

    IF lt_to_approve IS INITIAL.
      RETURN.
    ENDIF.

    " Modify status to APPROVED via EML
    MODIFY ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY leaverequest
        UPDATE FIELDS ( status )
        WITH VALUE #( FOR ls_req IN lt_to_approve
                      ( %tky    = ls_req-%tky
                        status  = 'APPROVED' ) )
      FAILED DATA(lt_mod_failed)
      REPORTED DATA(lt_mod_reported).

    " Re-read for result
    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY leaverequest
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_result).

    result = VALUE #( FOR ls_res IN lt_result
                      ( %tky   = ls_res-%tky
                        %param = ls_res ) ).

  ENDMETHOD.


  "=====================================================================
  " VALIDATION: validateDates
  " End date must be >= Start date; both must be filled
  "=====================================================================
  METHOD validate_dates.

    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY leaverequest
        FIELDS ( start_date end_date )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_leave)
      FAILED DATA(lt_failed).

    LOOP AT lt_leave INTO DATA(ls_leave).

      " Start Date is empty
      IF ls_leave-start_date IS INITIAL.
        APPEND VALUE #( %tky = ls_leave-%tky ) TO failed-leaverequest.
        APPEND VALUE #( %tky     = ls_leave-%tky
                        %msg     = new_message_with_text(
                                     severity = if_abap_behv_message=>severity-error
                                     text     = 'Start Date must be filled' )
                        %element-start_date = if_abap_behv=>mk-on )
               TO reported-leaverequest.
        CONTINUE.
      ENDIF.

      " End Date is empty
      IF ls_leave-end_date IS INITIAL.
        APPEND VALUE #( %tky = ls_leave-%tky ) TO failed-leaverequest.
        APPEND VALUE #( %tky     = ls_leave-%tky
                        %msg     = new_message_with_text(
                                     severity = if_abap_behv_message=>severity-error
                                     text     = 'End Date must be filled' )
                        %element-end_date = if_abap_behv=>mk-on )
               TO reported-leaverequest.
        CONTINUE.
      ENDIF.

      " End Date before Start Date
      IF ls_leave-end_date < ls_leave-start_date.
        APPEND VALUE #( %tky = ls_leave-%tky ) TO failed-leaverequest.
        APPEND VALUE #( %tky     = ls_leave-%tky
                        %msg     = new_message_with_text(
                                     severity = if_abap_behv_message=>severity-error
                                     text     = 'End Date must be on or after Start Date' )
                        %element-end_date = if_abap_behv=>mk-on )
               TO reported-leaverequest.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.


  "=====================================================================
  " VALIDATION: validateMandatory
  " Employee ID and Leave Type must not be blank
  "=====================================================================
  METHOD validate_mandatory.

    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY leaverequest
        FIELDS ( employee_id leave_type )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_leave)
      FAILED DATA(lt_failed).

    LOOP AT lt_leave INTO DATA(ls_leave).

      IF ls_leave-employee_id IS INITIAL.
        APPEND VALUE #( %tky = ls_leave-%tky ) TO failed-leaverequest.
        APPEND VALUE #( %tky       = ls_leave-%tky
                        %msg       = new_message_with_text(
                                       severity = if_abap_behv_message=>severity-error
                                       text     = 'Employee ID is mandatory' )
                        %element-employee_id = if_abap_behv=>mk-on )
               TO reported-leaverequest.
      ENDIF.

      IF ls_leave-leave_type IS INITIAL.
        APPEND VALUE #( %tky = ls_leave-%tky ) TO failed-leaverequest.
        APPEND VALUE #( %tky       = ls_leave-%tky
                        %msg       = new_message_with_text(
                                       severity = if_abap_behv_message=>severity-error
                                       text     = 'Leave Type is mandatory' )
                        %element-leave_type = if_abap_behv=>mk-on )
               TO reported-leaverequest.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.


  "=====================================================================
  " VALIDATION: validateStatus
  " Prevent editing if already APPROVED
  "=====================================================================
  METHOD validate_status.

    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY leaverequest
        FIELDS ( status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_leave)
      FAILED DATA(lt_failed).

    LOOP AT lt_leave INTO DATA(ls_leave).
      IF ls_leave-status = 'APPROVED'.
        APPEND VALUE #( %tky = ls_leave-%tky ) TO failed-leaverequest.
        APPEND VALUE #( %tky = ls_leave-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = 'Approved requests cannot be modified' ) )
               TO reported-leaverequest.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.


  "=====================================================================
  " DETERMINATION: setInitialStatus
  " On CREATE — set Status to 'PENDING'
  "=====================================================================
  METHOD set_initial_status.

    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY leaverequest
        FIELDS ( status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_leave)
      FAILED DATA(lt_failed).

    " Only set status for new records that have no status yet
    DATA(lt_new) = lt_leave->filter( status IS INITIAL ).

    IF lt_new IS INITIAL.
      RETURN.
    ENDIF.

    MODIFY ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY leaverequest
        UPDATE FIELDS ( status )
        WITH VALUE #( FOR ls_req IN lt_new
                      ( %tky   = ls_req-%tky
                        status = 'PENDING' ) )
      FAILED DATA(lt_mod_failed)
      REPORTED DATA(lt_mod_reported).

  ENDMETHOD.


  "=====================================================================
  " DETERMINATION: setAdminData
  " Automatically fill created_by, created_at, last_changed_by, etc.
  "=====================================================================
  METHOD set_admin_data.

    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY leaverequest
        FIELDS ( created_by created_at )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_leave)
      FAILED DATA(lt_failed).

    DATA(lv_now) = cl_abap_context_info=>get_system_date( ).
    DATA(lv_ts)  = cl_abap_context_info=>get_system_time( ).
    DATA(lv_user) = cl_abap_context_info=>get_user_alias( ).

    " Set created_at/by only once (on create)
    DATA(lt_new_records) = lt_leave->filter( created_by IS INITIAL ).

    IF lt_new_records IS NOT INITIAL.
      MODIFY ENTITIES OF zi_leaverequest IN LOCAL MODE
        ENTITY leaverequest
          UPDATE FIELDS ( created_by created_at last_changed_by last_changed_at local_last_changed_at )
          WITH VALUE #( FOR ls_req IN lt_new_records
                        ( %tky                  = ls_req-%tky
                          created_by            = lv_user
                          created_at            = cl_abap_utc_time=>get_utc_timestamp( )
                          last_changed_by       = lv_user
                          last_changed_at       = cl_abap_utc_time=>get_utc_timestamp( )
                          local_last_changed_at = cl_abap_utc_time=>get_utc_timestamp( ) ) )
        FAILED DATA(lt_failed_new)
        REPORTED DATA(lt_rep_new).
    ENDIF.

    " Always update last_changed fields
    DATA(lt_existing) = lt_leave->filter( created_by IS NOT INITIAL ).

    IF lt_existing IS NOT INITIAL.
      MODIFY ENTITIES OF zi_leaverequest IN LOCAL MODE
        ENTITY leaverequest
          UPDATE FIELDS ( last_changed_by last_changed_at local_last_changed_at )
          WITH VALUE #( FOR ls_req IN lt_existing
                        ( %tky                  = ls_req-%tky
                          last_changed_by       = lv_user
                          last_changed_at       = cl_abap_utc_time=>get_utc_timestamp( )
                          local_last_changed_at = cl_abap_utc_time=>get_utc_timestamp( ) ) )
        FAILED DATA(lt_failed_ex)
        REPORTED DATA(lt_rep_ex).
    ENDIF.

  ENDMETHOD.

ENDCLASS.


"-----------------------------------------------------------------------
" CLASS lsc_LeaveRequest — Save Handler (numbering on CREATE)
"-----------------------------------------------------------------------
CLASS lsc_zi_leaverequest DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS finalize          REDEFINITION.
    METHODS check_before_save REDEFINITION.
    METHODS save              REDEFINITION.
    METHODS cleanup           REDEFINITION.
    METHODS adjust_numbers    REDEFINITION.

ENDCLASS.


CLASS lsc_zi_leaverequest IMPLEMENTATION.

  "=====================================================================
  " ADJUST NUMBERS
  " Generate UUID for new leave requests
  "=====================================================================
  METHOD adjust_numbers.

    LOOP AT mapped-leaverequest ASSIGNING FIELD-SYMBOL(<ls_mapped>)
      WHERE %tmp IS NOT INITIAL.

      <ls_mapped>-%pid = cl_system_uuid=>create_uuid_x16_static( ).

    ENDLOOP.

  ENDMETHOD.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

ENDCLASS.
