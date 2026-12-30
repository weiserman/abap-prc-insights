@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PRC Insights: Start Time of a Step'
@ObjectModel.usageType: { serviceQuality: #D, sizeCategory: #L, dataClass: #TRANSACTIONAL }

// Helper of ZI_PRC_INS_Step. The core records only when a step was written, not
// when it started. The start is taken as the time the previous step of the same
// processed object was written, or the creation of the object for the first step.
// Returns technical keys and timestamps only, therefore no access control.
define view entity ZI_PRC_INS_StepStart
  as select from    ZR_PRC_ProcessedStep   as Step
    inner join      ZR_PRC_ProcessedObject as Instance on Instance.UUID = Step.ProcessedObjectUUID
    left outer join ZR_PRC_ProcessedStep   as Previous on  Previous.ProcessedObjectUUID = Step.ProcessedObjectUUID
                                                       and Previous.CreatedAt           < Step.CreatedAt
{
  key Step.StepUUID             as StepUUID,

      Instance.CreatedAt        as InstanceCreatedAt,
      max( Previous.CreatedAt ) as PreviousStepCreatedAt
}
group by
  Step.StepUUID,
  Instance.CreatedAt
