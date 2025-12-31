public with sharing class ProductBufferHandler {

    public static void handleTrigger(List<Product2> products, String action) {
        Set<String> extIds = new Set<String>();
        for(Product2 p : products) {
            if(String.isNotBlank(p.ExternalId) && p.Family == DiscountUtils.TYPE.PRODUCT_FAMILY_IT) {
                extIds.add(p.ExternalId);
            }
        }
        if(extIds.isEmpty()) return;
        Map<String, Integration_Buffer__c> existingTasks = new Map<String, Integration_Buffer__c>();
        for(Integration_Buffer__c task : [
                SELECT Id, External_Product_Id__c, Action__c
                FROM Integration_Buffer__c
                WHERE External_Product_Id__c IN :extIds AND Status__c =: IntegrationUtils.TYPE.STATUS_NEW
        ]) {
            existingTasks.put(task.External_Product_Id__c, task);
        }

        List<Integration_Buffer__c> bufferToUpsert = new List<Integration_Buffer__c>();
        for(Product2 p : products) {
            if(String.isBlank(p.ExternalId)) continue;
            Integration_Buffer__c task;
            if(existingTasks.containsKey(p.ExternalId)) {
                task = existingTasks.get(p.ExternalId);
                if(action == RestUtils.TYPE.DELETE_METHOD) {
                    task.Action__c = RestUtils.TYPE.DELETE_METHOD;
                } else {
                    if(task.Action__c != RestUtils.TYPE.POST_METHOD) {
                        task.Action__c = RestUtils.TYPE.PATCH_METHOD;
                    }
                }
            } else {
                task = new Integration_Buffer__c(
                        External_Product_Id__c = p.ExternalId,
                        Action__c = action,
                        Status__c = IntegrationUtils.TYPE.STATUS_NEW,
                        Product__c = (action == RestUtils.TYPE.DELETE_METHOD) ? null : p.Id
                );
            }
            bufferToUpsert.add(task);
        }
        if(!bufferToUpsert.isEmpty()) {
            upsert bufferToUpsert;
        }
    }
}