public with sharing class TA_Order_DiscountEntryClear_BD  implements TriggerAction.BeforeDelete{
    public static void beforeDelete(List<Order> ordersToDelete){
        Set<Id> orderIds = new Map<Id, Order>(ordersToDelete).keySet();
        if (orderIds.isEmpty()) {
            return;
        }
        List<Order_Discount_Entry__c> entriesToDelete = [
                SELECT Id
                FROM Order_Discount_Entry__c
                WHERE Order__c IN :orderIds
        ];
        if (!entriesToDelete.isEmpty()) {
            delete entriesToDelete;
        }
    }
}