/**
 * @description Outbound HTTP callout service for external campus/ERP integration using the
 *              Campus_External_API Named Credential, with JSON parsing, retry logic for 5xx/timeouts,
 *              and CampusLogger telemetry.
 * @author Smart Campus Engineering
 * @group Integration
 */
public with sharing class CampusExternalCalloutService {

    @TestVisible
    private static final String NAMED_CREDENTIAL_PREFIX = 'callout:Campus_External_API';
    @TestVisible
    private static final Integer MAX_ATTEMPTS = 3;
    @TestVisible
    private static final Integer DEFAULT_TIMEOUT_MS = 10000;

    /**
     * @description Structured response DTO returned by outbound callout methods.
     */
    public class CalloutResponse {
        public Boolean success { get; set; }
        public Integer statusCode { get; set; }
        public Integer attempts { get; set; }
        public String externalReferenceId { get; set; }
        public String message { get; set; }
        public String rawBody { get; set; }
    }

    /**
     * @description Sends a structured Campus Event payload to the external ERP /webhook endpoint.
     * @param eventType Event category identifier (e.g., FEE_OVERDUE_DETECTED).
     * @param recordId Primary Salesforce record Id associated with the event.
     * @param payload Arbitrary key-value payload map to serialize as JSON.
     * @return Parsed CalloutResponse from the external endpoint.
     */
    public static CalloutResponse sendEventPayload(
        String eventType,
        String recordId,
        Map<String, Object> payload
    ) {
        if (String.isBlank(eventType)) {
            throw new CampusException.ValidationException('Event type is required for external callout.');
        }

        Map<String, Object> envelope = new Map<String, Object>{
            'eventType' => eventType,
            'recordId' => recordId,
            'timestamp' => Datetime.now().formatGmt('yyyy-MM-dd\'T\'HH:mm:ss\'Z\''),
            'payload' => payload != null ? payload : new Map<String, Object>()
        };
        return postJson('/events', JSON.serialize(envelope));
    }

    /**
     * @description Executes an HTTP POST request with a JSON body against the Named Credential.
     * @param relativePath Relative endpoint path (e.g., /events).
     * @param jsonBody Serialized JSON request body.
     * @return Parsed CalloutResponse.
     */
    public static CalloutResponse postJson(String relativePath, String jsonBody) {
        return executeWithRetry('POST', relativePath, jsonBody);
    }

    /**
     * @description Executes an HTTP GET request against the Named Credential.
     * @param relativePath Relative endpoint path (e.g., /health).
     * @return Parsed CalloutResponse.
     */
    public static CalloutResponse getJson(String relativePath) {
        return executeWithRetry('GET', relativePath, null);
    }

    /**
     * @description Executes an HTTP callout with up to MAX_ATTEMPTS retries on 5xx responses
     *              or CalloutException timeouts. Throws CampusException.IntegrationException on
     *              4xx client errors or exhausted retries.
     * @param method HTTP method (GET, POST, PUT, PATCH).
     * @param relativePath Relative path appended to the Named Credential endpoint.
     * @param body Optional JSON request body.
     * @return Parsed CalloutResponse.
     */
    public static CalloutResponse executeWithRetry(String method, String relativePath, String body) {
        if (String.isBlank(method) || String.isBlank(relativePath)) {
            throw new CampusException.ValidationException('HTTP method and relative path are required.');
        }

        String normalizedPath = relativePath.startsWith('/') ? relativePath : '/' + relativePath;
        String endpoint = NAMED_CREDENTIAL_PREFIX + normalizedPath;
        Http httpClient = new Http();
        Exception lastException;
        HttpResponse lastResponse;

        for (Integer attempt = 1; attempt <= MAX_ATTEMPTS; attempt++) {
            HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);
            req.setMethod(method.toUpperCase());
            req.setTimeout(DEFAULT_TIMEOUT_MS);
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('Accept', 'application/json');
            if (body != null && method.toUpperCase() != 'GET') {
                req.setBody(body);
            }

            try {
                HttpResponse res = httpClient.send(req);
                lastResponse = res;
                Integer code = res.getStatusCode();

                if (code >= 200 && code < 300) {
                    CalloutResponse parsed = parseResponse(res, attempt);
                    CampusLogger.info(
                        'CampusExternalCalloutService.executeWithRetry',
                        method + ' ' + normalizedPath + ' succeeded on attempt ' + attempt
                            + ' (HTTP ' + code + '). ' + CampusLogger.getGovernorLimitSummary()
                    );
                    return parsed;
                }

                if (code >= 400 && code < 500) {
                    CampusLogger.error(
                        'CampusExternalCalloutService.executeWithRetry',
                        method + ' ' + normalizedPath + ' failed with client error HTTP ' + code
                            + ': ' + res.getBody()
                    );
                    throw new CampusException.IntegrationException(
                        'External API rejected request with HTTP ' + code + ': ' + res.getBody()
                    );
                }

                CampusLogger.warn(
                    'CampusExternalCalloutService.executeWithRetry',
                    method + ' ' + normalizedPath + ' received HTTP ' + code
                        + ' on attempt ' + attempt + ' of ' + MAX_ATTEMPTS
                );
            } catch (System.CalloutException cex) {
                lastException = cex;
                CampusLogger.warn(
                    'CampusExternalCalloutService.executeWithRetry',
                    method + ' ' + normalizedPath + ' callout exception on attempt '
                        + attempt + ' of ' + MAX_ATTEMPTS + ': ' + cex.getMessage()
                );
            }
        }

        String failureDetail = lastResponse != null
            ? 'HTTP ' + lastResponse.getStatusCode() + ' - ' + lastResponse.getBody()
            : (lastException != null ? lastException.getMessage() : 'Unknown callout failure');
        CampusLogger.error(
            'CampusExternalCalloutService.executeWithRetry',
            'Exhausted ' + MAX_ATTEMPTS + ' attempts for ' + method + ' ' + normalizedPath + ': ' + failureDetail
        );
        throw new CampusException.IntegrationException(
            'External API callout failed after ' + MAX_ATTEMPTS + ' attempts: ' + failureDetail
        );
    }

    private static CalloutResponse parseResponse(HttpResponse res, Integer attempt) {
        CalloutResponse parsed = new CalloutResponse();
        parsed.success = true;
        parsed.statusCode = res.getStatusCode();
        parsed.attempts = attempt;
        parsed.rawBody = res.getBody();

        if (String.isNotBlank(parsed.rawBody)) {
            try {
                Map<String, Object> bodyMap = (Map<String, Object>) JSON.deserializeUntyped(parsed.rawBody);
                if (bodyMap.containsKey('externalReferenceId')) {
                    parsed.externalReferenceId = String.valueOf(bodyMap.get('externalReferenceId'));
                } else if (bodyMap.containsKey('id')) {
                    parsed.externalReferenceId = String.valueOf(bodyMap.get('id'));
                }
                if (bodyMap.containsKey('message')) {
                    parsed.message = String.valueOf(bodyMap.get('message'));
                }
            } catch (JSONException jex) {
                parsed.message = parsed.rawBody;
            }
        }
        return parsed;
    }
}
