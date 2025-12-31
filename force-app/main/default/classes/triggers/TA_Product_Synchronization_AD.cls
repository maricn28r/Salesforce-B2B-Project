public with sharing class TA_Product_Synchronization_AD implements TriggerAction.AfterDelete {
    public void afterDelete(List<SObject> triggerOld) {
        if(ProductSyncFlag.isExternal) return;
        ProductBufferHandler.handleTrigger(triggerOld, RestUtils.TYPE.DELETE_METHOD);
    }

}