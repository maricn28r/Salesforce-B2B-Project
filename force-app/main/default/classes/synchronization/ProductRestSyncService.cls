public with sharing class ProductRestSyncService {
    public class ProductSynchronizationException extends Exception {}

    public static void handleInsert(String incomingJson) {
        if (String.isBlank(incomingJson)) {
            throw new ProductSynchronizationException(System.Label.emptyBody);
        }
        try {
            Product2 deserializedProduct = (Product2) JSON.deserialize(incomingJson, Product2.class);
            if (deserializedProduct == null) {
                throw new ProductSynchronizationException(System.Label.deserializeNull);
            }
            deserializedProduct.Id = null;
            deserializedProduct.Family = DiscountUtils.TYPE.PRODUCT_FAMILY_IT;
            ProductSyncFlag.isExternal = true;
            insert deserializedProduct;
        } catch (DmlException e) {
            throw new ProductSynchronizationException(System.Label.dbError + e.getDmlMessage(0));
        } catch (Exception e) {
            throw new ProductSynchronizationException(System.Label.error + e.getMessage());
        }
    }

    public static void handleUpdate(String incomingJson) {
        if (String.isBlank(incomingJson)) {
            throw new ProductSynchronizationException(System.Label.emptyBody);
        }
        try {
            Product2 deserializedProduct = (Product2) JSON.deserialize(incomingJson, Product2.class);
            if (deserializedProduct == null) {
                throw new ProductSynchronizationException(System.Label.deserializeNull);
            }
            Product2 productFromDB = [
                    SELECT Id, Name, ExternalId, Family, Description, ProductCode
                    FROM Product2
                    WHERE ExternalId = :deserializedProduct.ExternalId
                    LIMIT 1
            ];
            productFromDB.Name = deserializedProduct.Name;
            productFromDB.Description = deserializedProduct.Description;
            productFromDB.ProductCode = deserializedProduct.ProductCode;
            productFromDB.IsActive = deserializedProduct.IsActive;
            ProductSyncFlag.isExternal = true;
            upsert productFromDB;
        } catch (DmlException e) {
            throw new ProductSynchronizationException(System.Label.dbError + e.getDmlMessage(0));
        } catch (Exception e) {
            throw new ProductSynchronizationException(System.Label.error + e.getMessage());
        }
    }

    public static void handleDelete(String incomingJson) {
        if (String.isBlank(incomingJson)) {
            throw new ProductSynchronizationException(System.Label.emptyBody);
        }
        try {
            String deserializedExternalId = (String) JSON.deserialize(incomingJson, String.class);
            if (deserializedExternalId == null) {
                throw new ProductSynchronizationException(System.Label.deserializeNull);
            }
            Product2 product = [
                    SELECT Name, ExternalId, Family, ProductCode, Description, IsActive
                    FROM Product2
                    WHERE ExternalId = :deserializedExternalId
                    LIMIT 1
            ];

            ProductSyncFlag.isExternal = true;
            delete product;
        } catch (DmlException e) {
            throw new ProductSynchronizationException(System.Label.dbError + e.getDmlMessage(0));
        } catch (Exception e) {
            throw new ProductSynchronizationException(System.Label.error + e.getMessage());
        }
    }

    public static void saveSyncLog(SyncLog syncLog){
        Synchronization_Log__c log = new Synchronization_Log__c();
        log.Request_Body__c = syncLog.responseBody;
        log.Request_Endpoint__c = syncLog.requestEndpoint;
        log.Request_Method__c = syncLog.requestMethod;
        log.Response_Body__c = syncLog.responseBody;
        log.Response_Status__c = syncLog.responseStatus;
        log.Response_StatusCode__c = syncLog.responseStatusCode;
        log.Logged_Time__c = Datetime.now();
        String name = syncLog.requestEndpoint.substringBetween('callout:', '/') + ' ' + syncLog.requestMethod + ' ' + syncLog.responseStatusCode;
        if(name != null){
            name = 'B2BConnect' + ' ' + syncLog.requestMethod + ' ' + syncLog.responseStatusCode;
        }
        log.Name = name;

        System.debug(log);
        insert log;
    }

    public class SyncLog{
        @AuraEnabled public String requestBody;
        @AuraEnabled public String requestEndpoint;
        @AuraEnabled public String requestMethod;
        @AuraEnabled public String responseBody;
        @AuraEnabled public String responseStatus;
        @AuraEnabled public Integer responseStatusCode;

        public SyncLog(HttpRequest request, HttpResponse response){
            this.requestBody = request.getBody();
            this.requestEndpoint = request.getEndpoint();
            this.requestMethod = request.getMethod();
            this.responseBody = response.getBody();
            this.responseStatus = response.getStatus();
            this.responseStatusCode = response.getStatusCode();
        }

        public SyncLog(RestRequest request, RestResponse response){
            this.requestBody = request.requestBody.toString();
            this.requestEndpoint = request.resourcePath;
            this.requestMethod = request.httpMethod;
            this.responseBody = response.responseBody.toString();
            Map<String, Object> jsonMap = (Map<String, Object>) JSON.deserializeUntyped(this.responseBody);
            this.responseStatus = (String) jsonMap.get('status');
            this.responseStatusCode = response.statusCode;
        }
    }
}