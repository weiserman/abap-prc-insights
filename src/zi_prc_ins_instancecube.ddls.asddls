@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'PRC Insights: Process Instance Cube'
@Analytics.dataCategory: #CUBE
@ObjectModel.usageType: { serviceQuality: #C, sizeCategory: #L, dataClass: #TRANSACTIONAL }

// Analytical cube of the PRC Insights dashboard: one row per processed object.
// Dimensions: process, state, status, age group, creation date, user.
// Measures: counters and the cycle time of finished instances.
define view entity ZI_PRC_INS_InstanceCube
  as select from ZI_PRC_INS_Instance
{
  key ProcessedObjectUUID,

      ProcessName,
      State,
      RunUUID,
      ExternalProcessedObjectID,
      Simulation,
      CreatedBy,
      CreationDate,
      InstanceStatus,

      // Spike: English only. Target design: dimension view with a text view.
      cast( case InstanceStatus
              when 'C' then 'Completed'
              when 'F' then 'Failed'
              when 'R' then 'Retrying'
              when 'W' then 'Waiting'
              else 'In Progress'
            end as abap.char(20) )                                      as InstanceStatusName,

      // 1 negative, 2 critical, 3 positive, 0 neutral
      cast( case InstanceStatus
              when 'F' then 1
              when 'R' then 2
              when 'C' then 3
              else 0
            end as abap.int1 )                                          as InstanceStatusCriticality,

      // Age of instances that are not finished. The names sort in the order of the age.
      cast( case
              when InstanceStatus = 'C'  then ''
              when AgeInSeconds < 3600   then '0-1 Hours'
              when AgeInSeconds < 86400  then '1-24 Hours'
              when AgeInSeconds < 604800 then '1-7 Days'
              else '7+ Days'
            end as abap.char(20) )                                      as InstanceAgeGroupName,

      LatestMessageClass,
      LatestMessageNumber,
      LatestMessageText,

      @Aggregation.default: #SUM
      cast( 1 as abap.int4 )                                            as NumberOfInstances,

      @Aggregation.default: #SUM
      cast( case when InstanceStatus = 'C' then 0 else 1 end as abap.int4 ) as NumberOfOpenInstances,

      @Aggregation.default: #SUM
      cast( case when InstanceStatus = 'F' then 1 else 0 end as abap.int4 ) as NumberOfFailedInstances,

      @Aggregation.default: #SUM
      cast( case when InstanceStatus = 'C' then 1 else 0 end as abap.int4 ) as NumberOfFinishedInstances,

      // Initial for instances that are not finished
      @Aggregation.default: #SUM
      cast( division( CycleTimeInSeconds, 3600, 2 ) as abap.dec(15,2) )  as CycleTimeInHours,

      @Aggregation.default: #SUM
      cast( division( CycleTimeInSeconds, 60, 2 ) as abap.dec(15,2) )    as CycleTimeInMinutes
}
