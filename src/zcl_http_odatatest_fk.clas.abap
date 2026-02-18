CLASS zcl_http_odatatest_fk DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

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

    METHODS get_all_users
      RETURNING VALUE(rt_users) TYPE tt_users
      RAISING   ZCX_USER_MASTER_FK.  " ← or your custom exception later

    INTERFACES if_oo_adt_classrun.  " ← for easy testing in console

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_http_odatatest_fk IMPLEMENTATION.
  METHOD get_all_users.
    DATA lo_client   TYPE REF TO if_web_http_client.
    DATA lo_request  TYPE REF TO if_web_http_request.
    DATA lo_response TYPE REF TO if_web_http_response.
    DATA lv_json     TYPE string.
    DATA lv_url      TYPE string.

    " Adjust this URL – get from your Service Binding Preview / metadata

    lv_url = 'http://localhost:52519/testclient/sap/opu/odata/sap/ZSB_USER_MASTER_FK/'.

    TRY.
        " Create destination from URL (works well for local/self calls in trial)
        DATA(lo_destination) = cl_http_destination_provider=>create_by_url( lv_url ).

        " Create HTTP client
        lo_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).

        " Optional: Set headers if needed (e.g., Accept: application/json)
        lo_request = lo_client->get_http_request( ).
        lo_request->set_header_field( i_name  = 'Accept'
                                      i_value = 'application/json' ).

        " Execute GET
        lo_response = lo_client->execute( if_web_http_client=>get ).

        " Check response
        IF lo_response->get_status( )-code <> 200.
          RAISE EXCEPTION NEW zcx_user_master_fk( textid = zcx_user_master_fk=>btp_trial_restrictions ).

        ENDIF.

        " Get JSON response
        lv_json = lo_response->get_text( ).

        /ui2/cl_json=>deserialize( EXPORTING json = lv_json
                                   CHANGING  data = rt_users ).

      CATCH cx_root INTO DATA(lx_error).
        " For demo: just raise generic (add better handling later)
        RAISE EXCEPTION NEW zcx_user_master_fk( textid = zcx_user_master_fk=>btp_trial_restrictions ).
    ENDTRY.
  ENDMETHOD.

*
  METHOD if_oo_adt_classrun~main. " used to test my Class
    DATA lt_users TYPE tt_users.

    TRY.
*        INSERT zuser_master_fk FROM TABLE @( VALUE #( ( user_id       = 'BMW001'
*                                                first_name    = 'Fungai'
*                                                 last_name     = 'B'
*                                                email         = 'fungai.b@bmwsa.co.za'
*                                                department    = 'Manufacturing_BMW_SA'
*                                                creation_date = cl_abap_context_info=>get_system_date( ) )
*
*                                                ( user_id       = 'BMW002'
*                                                first_name    = 'Fungai'
*                                                 last_name     = 'B'
*                                                email         = 'fungai.b@bmwsa.co.za'
*                                                department    = 'Manufacturing_BMW_SA'
*                                                creation_date = cl_abap_context_info=>get_system_date( )  )  ) ).

        lt_users = get_all_users( ).
        out->write( |Found { lines( lt_users ) } USER MASTER| ).
        out->write( lt_users ).  " Displays table in console
      CATCH cx_static_check INTO DATA(lx).
        out->write( |Error: { lx->get_text( ) }| ).
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
