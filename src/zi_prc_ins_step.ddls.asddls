@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'PRC Insights: Process Step - Basic'
@ObjectModel.usageType: { serviceQuality: #D, sizeCategory: #L, dataClass: #TRANSACTIONAL }

// Add-on view of the PRC Insights dashboard: one row per executed step, with the
// process of its processed object, the header message and the lead time.
// Reads only the released views ZR_PRC_ProcessedStep and ZR_PRC_ProcessedObject.
// Lead time = time since the previous step was written. It includes the waiting
// time before the step, because the core records no start time of a step.
define view entity ZI_PRC_INS_Step
  as select from    ZR_PRC_ProcessedStep   as Step
    inner join      ZR_PRC_ProcessedObject as Instance  on Instance.UUID = Step.ProcessedObjectUUID
    inner join      ZI_PRC_INS_StepStart   as StepStart on StepStart.StepUUID = Step.StepUUID
    left outer join t100                   as ShortText on  ShortText.sprsl = $session.system_language
                                                        and ShortText.arbgb = Step.MessageClass
                                                        and ShortText.msgnr = Step.MessageNumber
{
  key Step.StepUUID            as StepUUID,

      Step.ProcessedObjectUUID as ProcessedObjectUUID,
      Instance.ProcessName     as ProcessName,
      Step.StartState          as StartState,
      Step.EndState            as EndState,
      Step.MessageSeverity     as MessageSeverity,
      Step.MessageClass        as MessageClass,
      Step.MessageNumber       as MessageNumber,

      // Short text of the message with its placeholders, so that equal messages group
      ShortText.text           as MessageShortText,

      Step.CreatedBy           as CreatedBy,
      Step.CreatedAt           as CreatedAt,

      tstmp_to_dats( cast( Step.CreatedAt as abap.dec(15,0) ),
                     abap_system_timezone( $session.client, 'NULL' ),
                     $session.client,
                     'NULL' )  as CreationDate,

      coalesce( StepStart.PreviousStepCreatedAt, StepStart.InstanceCreatedAt ) as StepStartedAt
}
