public with sharing class DiscountListService {
    public static List<DiscountListController.DiscountWrapper> getDiscountWrappers() {
        List<Discount__c> discounts = [
                SELECT Id, Name, Active__c, Start_Date__c, End_Date__c
                FROM Discount__c
                ORDER BY Name ASC
        ];
        List<DiscountListController.DiscountWrapper> wrappers = new List<DiscountListController.DiscountWrapper>();
        for (Discount__c disc : discounts) {
            wrappers.add(new DiscountListController.DiscountWrapper(disc));
        }
        return wrappers;
    }

    public static Discount__c toggleActive(String discountId, Boolean currentStatus) {
        Discount__c disc = new Discount__c(
                Id = discountId,
                Active__c = !currentStatus
        );
        update disc;
        return disc;
    }

    public static List<DiscountListController.DiscountWrapper> getPagedDiscountsWrapper(Integer pageSize, Integer offset) {
        List<Discount__c> discounts = [
                SELECT Id, Name, Active__c, Start_Date__c, End_Date__c
                FROM Discount__c
                ORDER BY Name ASC
                LIMIT :pageSize
                OFFSET :offset
        ];

        List<DiscountListController.DiscountWrapper> wrappers = new List<DiscountListController.DiscountWrapper>();
        for (Discount__c disc : discounts) {
            wrappers.add(new DiscountListController.DiscountWrapper(disc));
        }
        return wrappers;
    }

    public static Integer getTotalDiscountCount() {
        return [SELECT COUNT() FROM Discount__c];
    }
}