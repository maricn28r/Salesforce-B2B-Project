public with sharing class ProductSynchronizationBatch implements Database.Batchable<SObject>, Database.AllowsCallouts, Schedulable {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
                SELECT Id, External_Product_Id__c, Action__c, Status__c
                FROM Integration_Buffer__c
                WHERE Status__c =: IntegrationUtils.TYPE.STATUS_NEW
                ORDER BY CreatedDate ASC
        ]);
    }

    public void execute(SchedulableContext sc) {
        Database.executeBatch(new ProductSynchronizationBatch(), 50);
    }

    public void execute(Database.BatchableContext bc, List<Integration_Buffer__c> scope) {
        Set<String> productExternalIds = new Set<String>();
        for (Integration_Buffer__c buffer : scope) {
            if (buffer.Action__c != RestUtils.TYPE.DELETE_METHOD && buffer.External_Product_Id__c != null) {
                productExternalIds.add(buffer.External_Product_Id__c);
            }
        }

        Map<String, Product2> productsMap = new Map<String, Product2>();
        if (!productExternalIds.isEmpty()) {
            List<Product2> prods = [
                    SELECT Id, Name, ProductCode, ExternalId, Family, Description, IsActive
                    FROM Product2
                    WHERE ExternalId IN :productExternalIds
            ];
            for (Product2 p : prods) {
                productsMap.put(p.ExternalId, p);
            }
        }

        List<Integration_Buffer__c> resultsToUpdate = new List<Integration_Buffer__c>();

        for (Integration_Buffer__c task : scope) {
            try {
                String payload;
                String httpMethod = task.Action__c;

                if (task.Action__c == RestUtils.TYPE.DELETE_METHOD) {
                    payload = JSON.serialize((String) task.External_Product_Id__c);
                } else {
                    Product2 prod = productsMap.get(task.External_Product_Id__c);
                    payload = JSON.serialize(prod);
                }
                HttpResponse res = sendHttpRequest(httpMethod, payload);
                task.Status_Code__c = res.getStatusCode();
                task.Request_Body__c = payload;
                task.Message__c = res.getBody().toString();

                if (res.getStatusCode() >= 200 && res.getStatusCode() < 300) {
                    task.Status__c = IntegrationUtils.TYPE.STATUS_INTEGRATED;
                } else {
                    task.Status__c = IntegrationUtils.TYPE.STATUS_ERROR;
                }
            } catch (Exception e) {
                task.Status__c = IntegrationUtils.TYPE.STATUS_ERROR;
                task.Message__c = e.getMessage();

            }
            resultsToUpdate.add(task);
        }

        if (!resultsToUpdate.isEmpty()) {
            update resultsToUpdate;
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.scheduleBatch(new ProductSynchronizationBatch(), IntegrationUtils.TYPE.SYNCHRONIZATION_BATCH_NAME, 5);
    }

    private HttpResponse sendHttpRequest(String method, String body) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:TechServ/services/apexrest/syncProducts');
        req.setMethod(method);
        req.setHeader('Content-Type', 'application/json');
        req.setBody(body);

        Http http = new Http();
        return http.send(req);
    }
}