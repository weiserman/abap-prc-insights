@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'PRC Insights: Process Instance Overview'
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true

// Wording on the screen: a processed object is called a "process", the process
// name a "process type". The technical names keep the terms of the framework.
@UI.headerInfo: { typeName: 'Process', typeNamePlural: 'Processes' }

@UI.chart: [ { qualifier: 'OpenByStatus',
               title: 'Open Processes by Status',
               chartType: #DONUT,
               dimensions: [ 'InstanceStatusName' ],
               measures: [ 'NumberOfOpenInstances' ],
               dimensionAttributes: [ { dimension: 'InstanceStatusName', role: #CATEGORY } ],
               measureAttributes: [ { measure: 'NumberOfOpenInstances', role: #AXIS_1, asDataPoint: true } ] },
             { qualifier: 'ByProcess',
               title: 'Processes by Type',
               chartType: #COLUMN_STACKED,
               dimensions: [ 'ProcessName', 'InstanceStatusName' ],
               measures: [ 'NumberOfInstances' ],
               dimensionAttributes: [ { dimension: 'ProcessName', role: #CATEGORY },
                                      { dimension: 'InstanceStatusName', role: #SERIES } ],
               measureAttributes: [ { measure: 'NumberOfInstances', role: #AXIS_1, asDataPoint: true } ] },
             { qualifier: 'CreatedByDay',
               title: 'Processes by Start Date',
               chartType: #COLUMN_STACKED,
               dimensions: [ 'CreationDate', 'InstanceStatusName' ],
               measures: [ 'NumberOfInstances' ],
               dimensionAttributes: [ { dimension: 'CreationDate', role: #CATEGORY },
                                      { dimension: 'InstanceStatusName', role: #SERIES } ],
               measureAttributes: [ { measure: 'NumberOfInstances', role: #AXIS_1, asDataPoint: true } ] },
             { qualifier: 'OpenByAge',
               title: 'Open Processes by Age',
               chartType: #COLUMN,
               dimensions: [ 'InstanceAgeGroupName' ],
               measures: [ 'NumberOfOpenInstances' ],
               dimensionAttributes: [ { dimension: 'InstanceAgeGroupName', role: #CATEGORY } ],
               measureAttributes: [ { measure: 'NumberOfOpenInstances', role: #AXIS_1, asDataPoint: true } ] },
             { qualifier: 'CycleTimeByProcess',
               title: 'Average Processing Time by Type (min)',
               chartType: #BAR,
               dimensions: [ 'ProcessName' ],
               measures: [ 'AverageCycleTimeInMinutes' ],
               dimensionAttributes: [ { dimension: 'ProcessName', role: #CATEGORY } ],
               measureAttributes: [ { measure: 'AverageCycleTimeInMinutes', role: #AXIS_1, asDataPoint: true } ] },
             { qualifier: 'FailedByProcess',
               title: 'Failed Processes by Type',
               chartType: #BAR,
               dimensions: [ 'ProcessName' ],
               measures: [ 'NumberOfFailedInstances' ],
               dimensionAttributes: [ { dimension: 'ProcessName', role: #CATEGORY } ],
               measureAttributes: [ { measure: 'NumberOfFailedInstances', role: #AXIS_1 } ] },
             { qualifier: 'FilterByProcess',
               title: 'Processes by Type',
               chartType: #BAR,
               dimensions: [ 'ProcessName' ],
               measures: [ 'NumberOfInstances' ],
               dimensionAttributes: [ { dimension: 'ProcessName', role: #CATEGORY } ],
               measureAttributes: [ { measure: 'NumberOfInstances', role: #AXIS_1 } ] },
             { qualifier: 'FilterByStatus',
               title: 'Processes by Status',
               chartType: #DONUT,
               dimensions: [ 'InstanceStatusName' ],
               measures: [ 'NumberOfInstances' ],
               dimensionAttributes: [ { dimension: 'InstanceStatusName', role: #CATEGORY } ],
               measureAttributes: [ { measure: 'NumberOfInstances', role: #AXIS_1 } ] } ]

@UI.presentationVariant: [ { qualifier: 'OpenByStatus',
                             sortOrder: [ { by: 'NumberOfOpenInstances', direction: #DESC } ],
                             visualizations: [ { type: #AS_CHART, qualifier: 'OpenByStatus' } ] },
                           { qualifier: 'ByProcess',
                             sortOrder: [ { by: 'NumberOfInstances', direction: #DESC } ],
                             visualizations: [ { type: #AS_CHART, qualifier: 'ByProcess' } ] },
                           { qualifier: 'CreatedByDay',
                             sortOrder: [ { by: 'CreationDate', direction: #ASC } ],
                             visualizations: [ { type: #AS_CHART, qualifier: 'CreatedByDay' } ] },
                           { qualifier: 'OpenByAge',
                             sortOrder: [ { by: 'InstanceAgeGroupName', direction: #ASC } ],
                             visualizations: [ { type: #AS_CHART, qualifier: 'OpenByAge' } ] },
                           { qualifier: 'CycleTimeByProcess',
                             sortOrder: [ { by: 'AverageCycleTimeInMinutes', direction: #DESC } ],
                             visualizations: [ { type: #AS_CHART, qualifier: 'CycleTimeByProcess' } ] },
                           // Analysis page: main content, visual filters, KPI tags
                           { qualifier: 'Analysis',
                             sortOrder: [ { by: 'NumberOfInstances', direction: #DESC } ],
                             visualizations: [ { type: #AS_LINEITEM, qualifier: 'Analysis' },
                                               { type: #AS_CHART, qualifier: 'ByProcess' } ] },
                           { qualifier: 'FilterByProcess',
                             sortOrder: [ { by: 'NumberOfInstances', direction: #DESC } ],
                             visualizations: [ { type: #AS_CHART, qualifier: 'FilterByProcess' } ] },
                           { qualifier: 'FilterByStatus',
                             sortOrder: [ { by: 'NumberOfInstances', direction: #DESC } ],
                             visualizations: [ { type: #AS_CHART, qualifier: 'FilterByStatus' } ] },
                           { qualifier: 'KPIOpen',
                             sortOrder: [ { by: 'NumberOfOpenInstances', direction: #DESC } ],
                             visualizations: [ { type: #AS_DATAPOINT, qualifier: 'NumberOfOpenInstances' },
                                               { type: #AS_CHART, qualifier: 'OpenByStatus' } ] },
                           { qualifier: 'KPIFailed',
                             sortOrder: [ { by: 'NumberOfFailedInstances', direction: #DESC } ],
                             visualizations: [ { type: #AS_DATAPOINT, qualifier: 'NumberOfFailedInstances' },
                                               { type: #AS_CHART, qualifier: 'FailedByProcess' } ] } ]

@UI.selectionVariant: [ { qualifier: 'Open', text: 'Open', filter: 'InstanceStatus NE C' },
                        { qualifier: 'Finished', text: 'Completed', filter: 'InstanceStatus EQ C' },
                        { qualifier: 'Failed', text: 'Failed', filter: 'InstanceStatus EQ F' } ]

@UI.selectionPresentationVariant: [ { qualifier: 'KPIOpen',
                                      text: 'Open Processes',
                                      selectionVariantQualifier: 'Open',
                                      presentationVariantQualifier: 'KPIOpen' },
                                    { qualifier: 'KPIFailed',
                                      text: 'Failed Processes',
                                      selectionVariantQualifier: 'Failed',
                                      presentationVariantQualifier: 'KPIFailed' } ]

// Consumption view of the overview page and of the process analysis page (OData,
// read-only). The measures are aggregated by the service; cards, charts, table,
// visual filters and KPI tags are generated from these annotations.
define view entity ZC_PRC_INS_InstanceOverview
  as select from ZI_PRC_INS_InstanceCube
{
      // Target of the navigation from the cards of the overview page
      @UI.hidden: true
      @Consumption.semanticObject: 'PRCInsights'
      @UI.identification: [ { type: #FOR_INTENT_BASED_NAVIGATION, semanticObjectAction: 'analyzeInstances', position: 10 } ]
  key ProcessedObjectUUID,

      @EndUserText.label: 'Process Type'
      @UI.selectionField: [ { position: 10 } ]
      @UI.lineItem: [ { qualifier: 'Analysis', position: 10, importance: #HIGH } ]
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZC_PRC_INS_InstanceOverview', element: 'ProcessName' },
                                            presentationVariantQualifier: 'FilterByProcess' } ]
      ProcessName,

      @EndUserText.label: 'Business Object'
      ExternalProcessedObjectID,

      @EndUserText.label: 'Current Step'
      State,

      @EndUserText.label: 'Started On'
      @UI.selectionField: [ { position: 20 } ]
      CreationDate,

      @EndUserText.label: 'Started By'
      CreatedBy,

      @EndUserText.label: 'Test Mode'
      Simulation,

      @EndUserText.label: 'Status Code'
      InstanceStatus,

      @EndUserText.label: 'Status'
      @UI.selectionField: [ { position: 30 } ]
      @UI.lineItem: [ { qualifier: 'Analysis', position: 20, importance: #HIGH } ]
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZC_PRC_INS_InstanceOverview', element: 'InstanceStatusName' },
                                            presentationVariantQualifier: 'FilterByStatus' } ]
      InstanceStatusName,

      @EndUserText.label: 'Age'
      InstanceAgeGroupName,

      @EndUserText.label: 'Latest Message'
      LatestMessageText,

      @EndUserText.label: 'Processes'
      @Aggregation.default: #SUM
      @UI.lineItem: [ { qualifier: 'Analysis', position: 30, importance: #HIGH } ]
      @UI.dataPoint: { title: 'Processes' }
      NumberOfInstances,

      @EndUserText.label: 'Open Processes'
      @Aggregation.default: #SUM
      @UI.lineItem: [ { qualifier: 'Analysis', position: 40, importance: #HIGH } ]
      @UI.dataPoint: { title: 'Open Processes' }
      NumberOfOpenInstances,

      @EndUserText.label: 'Failed Processes'
      @Aggregation.default: #SUM
      @UI.lineItem: [ { qualifier: 'Analysis', position: 50, importance: #HIGH } ]
      @UI.dataPoint: { title: 'Failed Processes',
                       criticalityCalculation: { improvementDirection: #MINIMIZE,
                                                 toleranceRangeHighValue: 0,
                                                 deviationRangeHighValue: 10 } }
      NumberOfFailedInstances,

      @EndUserText.label: 'Completed Processes'
      @Aggregation.default: #SUM
      NumberOfFinishedInstances,

      @EndUserText.label: 'Avg. Processing Time (h)'
      @Aggregation.default: #AVG
      CycleTimeInHours   as AverageCycleTimeInHours,

      @EndUserText.label: 'Avg. Processing Time (min)'
      @Aggregation.default: #AVG
      @UI.lineItem: [ { qualifier: 'Analysis', position: 60, importance: #MEDIUM } ]
      @UI.dataPoint: { title: 'Avg. Processing Time (min)', valueFormat.numberOfFractionalDigits: 2 }
      CycleTimeInMinutes as AverageCycleTimeInMinutes
}
