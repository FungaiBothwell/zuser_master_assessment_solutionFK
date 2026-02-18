CLASS zcl_user_master_fk DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    "Create structure for fields in Consumption view

TYPES:
      BEGIN OF ty_user,
        userid        TYPE zc_user_master_fk-UserId,
        firstname     TYPE zc_user_master_fk-FirstName,
        lastname      TYPE zc_user_master_fk-LastName,
        email         TYPE zc_user_master_fk-Email,
        department    TYPE zc_user_master_fk-Department,
        creationdate  TYPE zc_user_master_fk-CreationDate,
      END OF ty_user.

    TYPES tt_users TYPE STANDARD TABLE OF ty_user WITH EMPTY KEY.

    METHODS create_user
      IMPORTING is_user TYPE ty_user
      RAISING   zcx_user_master_fk.

    METHODS read_user
      IMPORTING iv_userid TYPE zc_user_master_fk-UserId
      EXPORTING es_user   TYPE ty_user
      RAISING   cx_static_check.

    METHODS read_all_users
      RETURNING VALUE(rt_users) TYPE tt_users.

    METHODS update_user
      IMPORTING is_user TYPE ty_user
      RAISING   cx_static_check.

    METHODS delete_user
      IMPORTING iv_userid TYPE zc_user_master_fk-UserId
      RAISING   cx_static_check.




  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_user_master_fk IMPLEMENTATION.

METHOD create_user. " CDS Views are Read Only they can not do write
    DATA ls_table TYPE zuser_master_fk.

    " 1. Check if user already exists (using consumption view – good practice)
    SELECT SINGLE @abap_true
      FROM zc_user_master_fk
      WHERE UserId = @is_user-userid
      INTO @DATA(lv_exists).



    IF lv_exists = abap_true.
      RAISE EXCEPTION new zcx_user_master_fk(  textid = zcx_user_master_fk=>user_already_exist ).
    ENDIF.

    " 2. Map input structure to table fields
    ls_table = VALUE #(
      mandt         = sy-mandt
      user_id       = is_user-userid
      first_name    = is_user-firstname
      last_name     = is_user-lastname
      email         = is_user-email
      department    = is_user-department
      creation_date = COND #( WHEN is_user-creationdate IS INITIAL
                              THEN sy-datum
                              ELSE is_user-creationdate )
    ).

    " Optional: Simple BMW-specific validation
*    IF ls_table-department NOT IN ('Manufacturing_BMW_SA', 'Sales_BMW_SA', 'Logistics_BMW_SA', 'Other_BMW_SA').
*         RAISE EXCEPTION new zcx_user_master_fk(  textid = zcx_user_master_fk=>user_already_exist ).
*    ENDIF.

    INSERT zuser_master_fk FROM @ls_table.
    IF sy-subrc <> 0.
       RAISE EXCEPTION new zcx_user_master_fk(  textid = zcx_user_master_fk=>create_failed ).
    ENDIF.
  ENDMETHOD.


  METHOD read_user.
    CLEAR es_user.

    SELECT SINGLE
      UserId,
      FirstName,
      LastName,
      Email,
      Department,
      CreationDate
    FROM zc_user_master_fk
    WHERE UserId = @iv_userid
    INTO CORRESPONDING FIELDS OF @es_user.

    IF sy-subrc <> 0.
 RAISE EXCEPTION new zcx_user_master_fk(  textid = zcx_user_master_fk=>user_not_found  ).
    ENDIF.



  ENDMETHOD.



  METHOD read_all_users.
    SELECT
      UserId,
      FirstName,
      LastName,
      Email,
      Department,
      CreationDate
    FROM zc_user_master_fk
    INTO CORRESPONDING FIELDS OF TABLE @rt_users.

  ENDMETHOD.


  METHOD update_user.
    DATA ls_table TYPE zuser_master_fk.

    " 1. Check existence via consumption view
    SELECT SINGLE @abap_true
      FROM zc_user_master_fk
      WHERE UserId = @is_user-userid
      INTO @DATA(lv_exists).

    IF lv_exists <> abap_true.
   RAISE EXCEPTION new zcx_user_master_fk(  textid = zcx_user_master_fk=>user_not_found ).
    ENDIF.

    " 2. Map to table
    ls_table = VALUE #(
      mandt         = sy-mandt
      user_id       = is_user-userid
      first_name    = is_user-firstname
      last_name     = is_user-lastname
      email         = is_user-email
      department    = is_user-department
      creation_date = is_user-creationdate   " Usually don't change creation date
    ).

    UPDATE zuser_master_fk FROM @ls_table.
    IF sy-subrc <> 0.
      RAISE EXCEPTION new zcx_user_master_fk(  textid = zcx_user_master_fk=>update_failed ).
    ENDIF.
  ENDMETHOD.


  METHOD delete_user.
    DELETE FROM zuser_master_fk WHERE user_id = @iv_userid.
    IF sy-subrc <> 0.
     RAISE EXCEPTION new zcx_user_master_fk(  textid = zcx_user_master_fk=>delete_failed ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.
