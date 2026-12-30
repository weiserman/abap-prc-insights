@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'PRC Insights: Run Cube'
@Analytics.dataCategory: #CUBE
@ObjectModel.usageType: { serviceQuality: #D, sizeCategory: #M, dataClass: #TRANSACTIONAL }

// Analytical cube of the PRC Insights dashboard: one row per run.
// Reads only the released view ZR_PRC_RunTP of ABAP-PRC; no core object is changed.
// Dimensions: application, job, status, start date. Measures: counters of runs
// and of their processed objects, duration.
define view entity ZI_PRC_INS_RunCube
  as select from ZR_PRC_RunTP as Run
{
  key Run.UUID            as RunUUID,

      Run.ApplicationName as ApplicationName,
      Run.JobName         as JobName,
      Run.ExecutionStatus as ExecutionStatus,

      // Spike: English only. Target design: dimension view with a text view.
      // A finished run with objects in error is shown as its own status.
      cast( case
              when Run.ExecutionStatus = 'PL' then 'Planned'
              when Run.ExecutionStatus = 'ST' then 'Started'
              when Run.ExecutionStatus = 'AB' then 'Aborted'
              when Run.ExecutionStatus = 'FI' and coalesce( Run.NumberOfErrors, 0 ) > 0 then 'Finished with Errors'
              when Run.ExecutionStatus = 'FI' then 'Finished'
              else Run.ExecutionStatus
            end as abap.char(20) )                                    as ExecutionStatusName,

      // 1 negative, 2 critical, 3 positive, 0 neutral
      cast( case
              when Run.ExecutionStatus = 'AB' then 1
              when Run.ExecutionStatus = 'FI' and coalesce( Run.NumberOfErrors, 0 ) > 0 then 2
              when Run.ExecutionStatus = 'FI' then 3
              else 0
            end as abap.int1 )                                        as ExecutionStatusCriticality,

      Run.Simulation      as Simulation,
      Run.CreatedBy       as CreatedBy,
      Run.JobStart        as RunStartedAt,

      // Start date of the run; named like the date of the instances, so that the
      // date filter of the overview page also applies to the runs
      tstmp_to_dats( cast( Run.JobStart as abap.dec(15,0) ),
                     abap_system_timezone( $session.client, 'NULL' ),
                     $session.client,
                     'NULL' )                                         as CreationDate,

      @Aggregation.default: #SUM
      cast( 1 as abap.int4 )                                          as NumberOfRuns,

      @Aggregation.default: #SUM
      Run.TotalNumber                                                 as NumberOfObjects,

      @Aggregation.default: #SUM
      coalesce( Run.NumberOfSuccess, 0 )                              as NumberOfSuccessfulObjects,

      @Aggregation.default: #SUM
      coalesce( Run.NumberOfErrors, 0 )                               as NumberOfErrorObjects,

      // Initial while the run has not ended
      @Aggregation.default: #SUM
      tstmp_seconds_between( cast( Run.JobStart as abap.dec(15,0) ),
                             cast( Run.JobEnd as abap.dec(15,0) ),
                             'NULL' )                                 as RunDurationInSeconds
}
