@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'PRC Insights: Process Instance - Basic'
@ObjectModel.usageType: { serviceQuality: #C, sizeCategory: #L, dataClass: #TRANSACTIONAL }

// Add-on view of the PRC Insights dashboard. Reads only the released view
// ZR_PRC_ProcessedObject of ABAP-PRC; no core object is changed.
// The core has no status field: the status is derived here.
//   C Completed    state FINISHED
//   F Failed       latest step is an error, automatic retries used up (99999)
//   R Retrying     latest step is an error, retries left
//   W Waiting      DoNotProcessBefore is in the future
//   P In progress  everything else
define view entity ZI_PRC_INS_Instance
  as select from ZR_PRC_ProcessedObject as Instance
{
  key Instance.UUID                      as ProcessedObjectUUID,

      Instance.ProcessName               as ProcessName,
      Instance.State                     as State,
      Instance.RunUUID                   as RunUUID,
      Instance.ExternalProcessedObjectID as ExternalProcessedObjectID,
      Instance.Simulation                as Simulation,
      Instance.RetryCount                as RetryCount,
      Instance.CreatedBy                 as CreatedBy,
      Instance.CreatedAt                 as CreatedAt,
      Instance.LastChangedAt             as LastChangedAt,

      tstmp_to_dats( cast( Instance.CreatedAt as abap.dec(15,0) ),
                     abap_system_timezone( $session.client, 'NULL' ),
                     $session.client,
                     'NULL' )            as CreationDate,

      cast( case
              when Instance.State = 'FINISHED'
                then 'C'
              when Instance._LatestStep.MessageSeverity = 'E' and Instance.RetryCount >= 99999
                then 'F'
              when Instance._LatestStep.MessageSeverity = 'E'
                then 'R'
              when Instance.DoNotProcessBefore > tstmp_current_utctimestamp()
                then 'W'
              else 'P'
            end as abap.char(1) )        as InstanceStatus,

      // Message of the latest step (header message of the step)
      Instance._LatestStep.MessageClass  as LatestMessageClass,
      Instance._LatestStep.MessageNumber as LatestMessageNumber,
      Instance._LatestStep.MessageText   as LatestMessageText,

      // Created to last change, for finished instances only
      case
        when Instance.State = 'FINISHED'
          then tstmp_seconds_between( cast( Instance.CreatedAt as abap.dec(15,0) ),
                                      cast( Instance.LastChangedAt as abap.dec(15,0) ),
                                      'NULL' )
      end                                as CycleTimeInSeconds,

      // Created to now, for instances that are not finished
      case
        when Instance.State <> 'FINISHED'
          then tstmp_seconds_between( cast( Instance.CreatedAt as abap.dec(15,0) ),
                                      tstmp_current_utctimestamp(),
                                      'NULL' )
      end                                as AgeInSeconds
}
