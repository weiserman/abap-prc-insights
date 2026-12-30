@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'PRC Insights: Inst. Needing Attention'
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true

@UI.headerInfo: { typeName: 'Process', typeNamePlural: 'Processes' }

// Worklist of the overview page: processes whose latest step ended with an error
// (failed or retrying). Not aggregated: one row per processed object.
// A click on a row opens the process analysis page for that object. Which fields
// are handed over is restricted in the app (local annotation file of the overview
// page), because CDS has no annotation for it on this release.
define view entity ZC_PRC_INS_AttentionInstance
  as select from ZI_PRC_INS_InstanceCube
{
      // Target of the navigation from the card (header and rows)
      @UI.hidden: true
      @Consumption.semanticObject: 'PRCInsights'
      @UI.identification: [ { type: #FOR_INTENT_BASED_NAVIGATION, semanticObjectAction: 'analyzeInstances', position: 10 } ]
      @UI.lineItem: [ { type: #FOR_INTENT_BASED_NAVIGATION, semanticObjectAction: 'analyzeInstances', position: 5 } ]
  key ProcessedObjectUUID,

      @EndUserText.label: 'Business Object'
      @UI.lineItem: [ { position: 10, importance: #HIGH } ]
      ExternalProcessedObjectID,

      @EndUserText.label: 'Process Type'
      ProcessName,

      @EndUserText.label: 'Current Step'
      State,

      @EndUserText.label: 'Started On'
      CreationDate,

      @EndUserText.label: 'Started By'
      CreatedBy,

      @EndUserText.label: 'Status Code'
      InstanceStatus,

      @EndUserText.label: 'Status'
      @UI.lineItem: [ { position: 30, importance: #HIGH, type: #AS_DATAPOINT } ]
      @UI.dataPoint: { title: 'Status', criticality: 'InstanceStatusCriticality' }
      InstanceStatusName,

      @UI.hidden: true
      InstanceStatusCriticality,

      @EndUserText.label: 'Message'
      @UI.lineItem: [ { position: 20, importance: #HIGH } ]
      LatestMessageText
}
where
     InstanceStatus = 'F'
  or InstanceStatus = 'R'
