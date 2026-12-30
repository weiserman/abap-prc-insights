@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'PRC Insights: Process Step Cube'
@Analytics.dataCategory: #CUBE
@ObjectModel.usageType: { serviceQuality: #D, sizeCategory: #L, dataClass: #TRANSACTIONAL }

// Analytical cube of the PRC Insights dashboard: one row per executed step.
// Dimensions: process, step (start state), end state, result, message, date.
// Measures: counters and the lead time of the step.
define view entity ZI_PRC_INS_StepCube
  as select from ZI_PRC_INS_Step
{
  key StepUUID,

      ProcessedObjectUUID,
      ProcessName,
      StartState,
      EndState,
      MessageSeverity,

      // Spike: English only. Target design: dimension view with a text view.
      cast( case MessageSeverity
              when 'E' then 'Error'
              when 'W' then 'Warning'
              when 'I' then 'Information'
              when 'S' then 'Success'
              else 'No Message'
            end as abap.char(20) )                                           as MessageSeverityName,

      MessageClass,
      MessageNumber,
      MessageShortText,
      CreatedBy,
      CreationDate,

      @Aggregation.default: #SUM
      cast( 1 as abap.int4 )                                                 as NumberOfSteps,

      @Aggregation.default: #SUM
      cast( case when MessageSeverity = 'E' then 1 else 0 end as abap.int4 ) as NumberOfFailedSteps,

      // Whole seconds between the two timestamps plus the difference of their fractions
      @Aggregation.default: #SUM
      cast( tstmp_seconds_between( cast( StepStartedAt as abap.dec(15,0) ),
                                   cast( CreatedAt as abap.dec(15,0) ),
                                   'NULL' ) as abap.dec(15,3) )
      + cast( CreatedAt - cast( CreatedAt as abap.dec(15,0) ) as abap.dec(15,3) )
      - cast( StepStartedAt - cast( StepStartedAt as abap.dec(15,0) ) as abap.dec(15,3) ) as StepLeadTimeInSeconds
}
