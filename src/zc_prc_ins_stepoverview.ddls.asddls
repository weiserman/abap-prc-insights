@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'PRC Insights: Process Step Overview'
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true

@UI.headerInfo: { typeName: 'Step', typeNamePlural: 'Steps' }

@UI.chart: [ { qualifier: 'LeadTimeByStep',
               title: 'Average Duration by Step (s)',
               chartType: #BAR,
               dimensions: [ 'StartState' ],
               measures: [ 'AverageStepLeadTimeInSeconds' ],
               dimensionAttributes: [ { dimension: 'StartState', role: #CATEGORY } ],
               measureAttributes: [ { measure: 'AverageStepLeadTimeInSeconds', role: #AXIS_1, asDataPoint: true } ] },
             { qualifier: 'ResultByStep',
               title: 'Steps Performed by Result',
               chartType: #COLUMN_STACKED,
               dimensions: [ 'StartState', 'MessageSeverityName' ],
               measures: [ 'NumberOfSteps' ],
               dimensionAttributes: [ { dimension: 'StartState', role: #CATEGORY },
                                      { dimension: 'MessageSeverityName', role: #SERIES } ],
               measureAttributes: [ { measure: 'NumberOfSteps', role: #AXIS_1, asDataPoint: true } ] },
             { qualifier: 'ErrorsByStep',
               title: 'Errors by Step',
               chartType: #BAR,
               dimensions: [ 'StartState' ],
               measures: [ 'NumberOfFailedSteps' ],
               dimensionAttributes: [ { dimension: 'StartState', role: #CATEGORY } ],
               measureAttributes: [ { measure: 'NumberOfFailedSteps', role: #AXIS_1 } ] },
             { qualifier: 'FilterByProcess',
               title: 'Steps Performed by Process Type',
               chartType: #BAR,
               dimensions: [ 'ProcessName' ],
               measures: [ 'NumberOfSteps' ],
               dimensionAttributes: [ { dimension: 'ProcessName', role: #CATEGORY } ],
               measureAttributes: [ { measure: 'NumberOfSteps', role: #AXIS_1 } ] },
             { qualifier: 'FilterByStep',
               title: 'Steps Performed by Step',
               chartType: #BAR,
               dimensions: [ 'StartState' ],
               measures: [ 'NumberOfSteps' ],
               dimensionAttributes: [ { dimension: 'StartState', role: #CATEGORY } ],
               measureAttributes: [ { measure: 'NumberOfSteps', role: #AXIS_1 } ] },
             { qualifier: 'FilterByResult',
               title: 'Steps Performed by Result',
               chartType: #DONUT,
               dimensions: [ 'MessageSeverityName' ],
               measures: [ 'NumberOfSteps' ],
               dimensionAttributes: [ { dimension: 'MessageSeverityName', role: #CATEGORY } ],
               measureAttributes: [ { measure: 'NumberOfSteps', role: #AXIS_1 } ] } ]

@UI.presentationVariant: [ { qualifier: 'LeadTimeByStep',
                             sortOrder: [ { by: 'AverageStepLeadTimeInSeconds', direction: #DESC } ],
                             visualizations: [ { type: #AS_CHART, qualifier: 'LeadTimeByStep' } ] },
                           { qualifier: 'ResultByStep',
                             sortOrder: [ { by: 'NumberOfSteps', direction: #DESC } ],
                             visualizations: [ { type: #AS_CHART, qualifier: 'ResultByStep' } ] },
                           { qualifier: 'TopErrors',
                             sortOrder: [ { by: 'NumberOfFailedSteps', direction: #DESC } ],
                             visualizations: [ { type: #AS_LINEITEM, qualifier: 'TopErrors' } ] },
                           // Analysis page: main content, visual filters, KPI tag
                           { qualifier: 'Analysis',
                             sortOrder: [ { by: 'NumberOfSteps', direction: #DESC } ],
                             visualizations: [ { type: #AS_LINEITEM, qualifier: 'Analysis' },
                                               { type: #AS_CHART, qualifier: 'ResultByStep' } ] },
                           { qualifier: 'FilterByProcess',
                             sortOrder: [ { by: 'NumberOfSteps', direction: #DESC } ],
                             visualizations: [ { type: #AS_CHART, qualifier: 'FilterByProcess' } ] },
                           { qualifier: 'FilterByStep',
                             sortOrder: [ { by: 'NumberOfSteps', direction: #DESC } ],
                             visualizations: [ { type: #AS_CHART, qualifier: 'FilterByStep' } ] },
                           { qualifier: 'FilterByResult',
                             sortOrder: [ { by: 'NumberOfSteps', direction: #DESC } ],
                             visualizations: [ { type: #AS_CHART, qualifier: 'FilterByResult' } ] },
                           { qualifier: 'KPIErrors',
                             sortOrder: [ { by: 'NumberOfFailedSteps', direction: #DESC } ],
                             visualizations: [ { type: #AS_DATAPOINT, qualifier: 'NumberOfFailedSteps' },
                                               { type: #AS_CHART, qualifier: 'ErrorsByStep' } ] } ]

@UI.selectionVariant: [ { qualifier: 'Errors', text: 'Errors', filter: 'MessageSeverity EQ E' } ]

@UI.selectionPresentationVariant: [ { qualifier: 'KPIErrors',
                                      text: 'Step Errors',
                                      selectionVariantQualifier: 'Errors',
                                      presentationVariantQualifier: 'KPIErrors' } ]

// Consumption view of the overview page and of the step analysis page, for steps
// and their messages (OData, read-only). The measures are aggregated by the service.
define view entity ZC_PRC_INS_StepOverview
  as select from ZI_PRC_INS_StepCube
{
      // Target of the navigation from the cards of the overview page
      @UI.hidden: true
      @Consumption.semanticObject: 'PRCInsights'
      @UI.identification: [ { type: #FOR_INTENT_BASED_NAVIGATION, semanticObjectAction: 'analyzeSteps', position: 10 } ]
  key StepUUID,

      @EndUserText.label: 'Process Type'
      @UI.selectionField: [ { position: 10 } ]
      @UI.lineItem: [ { qualifier: 'TopErrors', position: 20, importance: #HIGH },
                      { qualifier: 'Analysis', position: 10, importance: #HIGH } ]
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZC_PRC_INS_StepOverview', element: 'ProcessName' },
                                            presentationVariantQualifier: 'FilterByProcess' } ]
      ProcessName,

      @EndUserText.label: 'Step'
      @UI.selectionField: [ { position: 30 } ]
      @UI.lineItem: [ { qualifier: 'Analysis', position: 20, importance: #HIGH } ]
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZC_PRC_INS_StepOverview', element: 'StartState' },
                                            presentationVariantQualifier: 'FilterByStep' } ]
      StartState,

      @EndUserText.label: 'State After Step'
      EndState,

      @EndUserText.label: 'Result Code'
      MessageSeverity,

      @EndUserText.label: 'Result'
      @UI.selectionField: [ { position: 40 } ]
      @UI.lineItem: [ { qualifier: 'Analysis', position: 30, importance: #HIGH } ]
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZC_PRC_INS_StepOverview', element: 'MessageSeverityName' },
                                            presentationVariantQualifier: 'FilterByResult' } ]
      MessageSeverityName,

      @EndUserText.label: 'Message Class'
      MessageClass,

      @EndUserText.label: 'Message Number'
      MessageNumber,

      @EndUserText.label: 'Message'
      @UI.lineItem: [ { qualifier: 'TopErrors', position: 10, importance: #HIGH } ]
      MessageShortText,

      @EndUserText.label: 'Performed On'
      @UI.selectionField: [ { position: 20 } ]
      CreationDate,

      @EndUserText.label: 'Steps Performed'
      @Aggregation.default: #SUM
      @UI.lineItem: [ { qualifier: 'Analysis', position: 40, importance: #HIGH } ]
      @UI.dataPoint: { title: 'Steps Performed' }
      NumberOfSteps,

      @EndUserText.label: 'Errors'
      @Aggregation.default: #SUM
      @UI.lineItem: [ { qualifier: 'TopErrors', position: 30, importance: #HIGH },
                      { qualifier: 'Analysis', position: 50, importance: #HIGH } ]
      @UI.dataPoint: { title: 'Step Errors',
                       criticalityCalculation: { improvementDirection: #MINIMIZE,
                                                 toleranceRangeHighValue: 0,
                                                 deviationRangeHighValue: 10 } }
      NumberOfFailedSteps,

      @EndUserText.label: 'Avg. Duration (s)'
      @Aggregation.default: #AVG
      @UI.lineItem: [ { qualifier: 'Analysis', position: 60, importance: #MEDIUM } ]
      @UI.dataPoint: { title: 'Avg. Duration (s)', valueFormat.numberOfFractionalDigits: 1 }
      StepLeadTimeInSeconds as AverageStepLeadTimeInSeconds
}
