/**
 * @description Asynchronous Queueable job with callout support for dispatching Smart Campus
 *              integration events to external ERP/webhook endpoints via CampusExternalCalloutService.
 * @author Smart Campus Engineering
 * @group Integration
 */
public with sharing class CampusIntegrationQueueable implements Queueable, Database.AllowsCallouts {

    private final String eventType;
    private final List<Id> recordIds;
    private final Map<String, Object> payload;

    /**
     * @description Constructs a Queueable job for a single record event.
     * @param eventType Event category identifier (e.g., FEE_OVERDUE_SYNC).
     * @param recordId Target Salesforce record Id.
     * @param payload Optional key-value payload map.
     */
    public CampusIntegrationQueueable(String eventType, Id recordId, Map<String, Object> payload) {
        this(
            eventType,
            recordId != null ? new List<Id>{ recordId } : new List<Id>(),
            payload
        );
    }

    /**
     * @description Constructs a Queueable job for a batch of record Ids.
     * @param eventType Event category identifier.
     * @param recordIds List of Salesforce record Ids included in the sync.
     * @param payload Optional key-value payload map.
     */
    public CampusIntegrationQueueable(
        String eventType,
        List<Id> recordIds,
        Map<String, Object> payload
    ) {
        this.eventType = eventType;
        this.recordIds = recordIds != null ? recordIds : new List<Id>();
        this.payload = payload != null ? payload : new Map<String, Object>();
    }

    /**
     * @description Executes the outbound HTTP callout and publishes a Campus_Event__e telemetry
     *              event recording the sync outcome.
     * @param context Queueable execution context.
     */
    public void execute(QueueableContext context) {
        String primaryRecordId = recordIds.isEmpty() ? null : String.valueOf(recordIds[0]);
        Map<String, Object> enrichedPayload = new Map<String, Object>(payload);
        enrichedPayload.put('recordIds', recordIds);
        enrichedPayload.put('recordCount', recordIds.size());
        if (context != null) {
            enrichedPayload.put('jobId', context.getJobId());
        }

        try {
            CampusExternalCalloutService.CalloutResponse response =
                CampusExternalCalloutService.sendEventPayload(eventType, primaryRecordId, enrichedPayload);

            publishOutcomeEvent(
                'EXTERNAL_SYNC_COMPLETED',
                primaryRecordId,
                new Map<String, Object>{
                    'sourceEventType' => eventType,
                    'statusCode' => response.statusCode,
                    'attempts' => response.attempts,
                    'externalReferenceId' => response.externalReferenceId
                }
            );
        } catch (Exception ex) {
            CampusLogger.logException('CampusIntegrationQueueable.execute', ex);
            publishOutcomeEvent(
                'EXTERNAL_SYNC_FAILED',
                primaryRecordId,
                new Map<String, Object>{
                    'sourceEventType' => eventType,
                    'error' => ex.getMessage()
                }
            );
        }
    }

    private void publishOutcomeEvent(String outcomeType, String recordId, Map<String, Object> details) {
        Campus_Event__e evt = new Campus_Event__e(
            Event_Type__c = outcomeType,
            Record_Id__c = recordId,
            Payload__c = JSON.serialize(details)
        );
        Database.SaveResult sr = EventBus.publish(evt);
        if (!sr.isSuccess()) {
            CampusLogger.warn(
                'CampusIntegrationQueueable.publishOutcomeEvent',
                'Failed to publish outcome event: ' + sr.getErrors()[0].getMessage()
            );
        }
    }
}
