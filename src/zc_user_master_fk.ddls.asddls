@AbapCatalog.sqlViewName: 'ZC_USER_MAST_FK'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for User Master Data'
@Metadata.ignorePropagatedAnnotations: true
@VDM.viewType: #CONSUMPTION
@AbapCatalog.viewEnhancementCategory: [#NONE]

define view ZC_USER_MASTER_FK as select from ZI_USER_MASTER_FK
{
    key UserId,
    @UI.lineItem: [{ position: 10, importance: #HIGH }]
    @UI.selectionField: [{ position: 10 }]
    FirstName,
    
    @UI.lineItem: [{ position: 20, importance: #HIGH }]
    @UI.selectionField: [{ position: 20 }]
    LastName,
    
    @UI.lineItem: [{ position: 30 }]
    Email,
    
    @UI.lineItem: [{ position: 40 }]
    @UI.selectionField: [{ position: 30 }]
    Department,
    
    @UI.lineItem: [{ position: 50, importance: #MEDIUM }]
    CreationDate
}
