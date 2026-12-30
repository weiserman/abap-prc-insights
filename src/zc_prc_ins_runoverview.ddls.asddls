@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'PRC Insights: Run Overview'
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true

@UI.headerInfo: { typeName: 'Run', typeNamePlural: 'Runs' }

@UI.chart: [ { qualifier: 'RunsByApplication',
               title: 'Runs by Application',
               chartType: #COLUMN_STACKED,
               dimensions: [ 'ApplicationName', 'ExecutionStatusName' ],
               measures: [ 'NumberOfRuns' ],
               dimensionAttributes: [ { dimension: 'ApplicationName', role: #CATEGORY },
                                      { dimension: 'ExecutionStatusName', role: #SERIES } ],
               measureAttributes: [ { measure: 'NumberOfRuns', role: #AXIS_1, asDataPoint: true } ] },
             { qualifier: 'FilterByApplication',
               title: 'Runs by Application',
               chartType: #BAR,
               dimensions: [ 'ApplicationName' ],
               measures: [ 'NumberOfRuns' ],
               dimensionAttributes: [ { dimension: 'ApplicationName', role: #CATEGORY } ],
               measureAttributes: [ { measure: 'NumberOfRuns', role: #AXIS_1 } ] },
             { qualifier: 'FilterByStatus',
               title: 'Runs by Status',
               chartType: #DONUT,
               dimensions: [ 'ExecutionStatusName' ],
               measures: [ 'NumberOfRuns' ],
               dimensionAttributes: [ { dimension: 'ExecutionStatusName', role: #CATEGORY } ],
               measureAttributes: [ { measure: 'NumberOfRuns', role: #AXIS_1 } ] } ]

@UI.presentationVariant: [ { qualifier: 'RunsByApplication',
                             sortOrder: [ { by: 'NumberOfRuns', direction: #DESC } ],
                             visualizations: [ { type: #AS_CHART, qualifier: 'RunsByApplication' } ] },
                           { qualifier: 'LatestRuns',
                             sortOrder: [ { by: 'RunStartedAt', direction: #DESC } ],
                             visualizations: [ { type: #AS_LINEITEM, qualifier: 'LatestRuns' } ] },
                           // Analysis page: main content and visual filters
                           { qualifier: 'Analysis',
                             sortOrder: [ { by: 'RunStartedAt', direction: #DESC } ],
                             visualizations: [ { type: #AS_LINEITEM, qualifier: 'Analysis' },
                                               { type: #AS_CHART, qualifier: 'RunsByApplication' } ] },
                           { qualifier: 'FilterByApplication',
                             sortOrder: [ { by: 'NumberOfRuns', direction: #DESC } ],
                             visualizations: [ { type: #AS_CHART, qualifier: 'FilterByApplication' } ] },
                           { qualifier: 'FilterByStatus',
                             sortOrder: [ { by: 'NumberOfRuns', direction: #DESC } ],
                             visualizations: [ { type: #AS_CHART, qualifier: 'FilterByStatus' } ] } ]

// Consumption view of the overview page and of the run analysis page (OData,
// read-only). The measures are aggregated by the service.
define view entity ZC_PRC_INS_RunOverview
  as select from ZI_PRC_INS_RunCube
{
      // Target of the navigation from the cards of the overview page
      @UI.hidden: true
      @Consumption.semanticObject: 'PRCInsights'
      @UI.identification: [ { type: #FOR_INTENT_BASED_NAVIGATION, semanticObjectAction: 'analyzeRuns', position: 10 } ]
  key RunUUID,

      @EndUserText.label: 'Application'
      @UI.selectionField: [ { position: 10 } ]
      @UI.lineItem: [ { qualifier: 'Analysis', position: 10, importance: #HIGH } ]
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZC_PRC_INS_RunOverview', element: 'ApplicationName' },
                                            presentationVariantQualifier: 'FilterByApplication' } ]
      ApplicationName,

      @EndUserText.label: 'Run'
      @UI.lineItem: [ { qualifier: 'LatestRuns', position: 10, importance: #HIGH },
                      { qualifier: 'Analysis', position: 20, importance: #HIGH } ]
      JobName,

      @EndUserText.label: 'Status Code'
      ExecutionStatus,

      @EndUserText.label: 'Status'
      @UI.selectionField: [ { position: 30 } ]
      @UI.lineItem: [ { qualifier: 'LatestRuns', position: 30, importance: #HIGH, type: #AS_DATAPOINT },
                      { qualifier: 'Analysis', position: 40, importance: #HIGH } ]
      @UI.dataPoint: { title: 'Status', criticality: 'ExecutionStatusCriticality' }
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZC_PRC_INS_RunOverview', element: 'ExecutionStatusName' },
                                            presentationVariantQualifier: 'FilterByStatus' } ]
      ExecutionStatusName,

      @UI.hidden: true
      ExecutionStatusCriticality,

      @EndUserText.label: 'Test Mode'
      Simulation,

      @EndUserText.label: 'Started By'
      CreatedBy,

      @EndUserText.label: 'Started At'
      @UI.lineItem: [ { qualifier: 'LatestRuns', position: 20, importance: #HIGH },
                      { qualifier: 'Analysis', position: 30, importance: #HIGH } ]
      RunStartedAt,

      @EndUserText.label: 'Started On'
      @UI.selectionField: [ { position: 20 } ]
      CreationDate,

      @EndUserText.label: 'Runs'
      @Aggregation.default: #SUM
      @UI.dataPoint: { title: 'Runs' }
      NumberOfRuns,

      @EndUserText.label: 'Processes'
      @Aggregation.default: #SUM
      @UI.lineItem: [ { qualifier: 'Analysis', position: 50, importance: #HIGH } ]
      @UI.dataPoint: { title: 'Processes' }
      NumberOfObjects,

      @EndUserText.label: 'Successful Processes'
      @Aggregation.default: #SUM
      NumberOfSuccessfulObjects,

      @EndUserText.label: 'Processes with Errors'
      @Aggregation.default: #SUM
      @UI.lineItem: [ { qualifier: 'Analysis', position: 60, importance: #HIGH } ]
      @UI.dataPoint: { title: 'Processes with Errors',
                       criticalityCalculation: { improvementDirection: #MINIMIZE,
                                                 toleranceRangeHighValue: 0,
                                                 deviationRangeHighValue: 10 } }
      NumberOfErrorObjects,

      @EndUserText.label: 'Avg. Duration (s)'
      @Aggregation.default: #AVG
      @UI.lineItem: [ { qualifier: 'Analysis', position: 70, importance: #MEDIUM } ]
      RunDurationInSeconds as AverageRunDurationInSeconds
}
