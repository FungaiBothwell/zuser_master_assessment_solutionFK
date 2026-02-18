@AbapCatalog.sqlViewName: 'ZV_USERMAST_FK'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'User Master Interface View'
@Metadata.ignorePropagatedAnnotations: true
define view ZI_USER_MASTER_FK as select from zuser_master_fk
{
    key user_id as UserId,
    first_name as FirstName,
    last_name as LastName,
    email as Email,
    department as Department,
    creation_date as CreationDate
}
