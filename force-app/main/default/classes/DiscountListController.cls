public with sharing class DiscountListController {
    public class DiscountWrapper {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public Date startDate { get; set; }
        @AuraEnabled public Date endDate { get; set; }
        @AuraEnabled public Boolean isActive { get; set; }

        public DiscountWrapper(Discount__c disc) {
            this.id = disc.Id;
            this.name = disc.Name;
            this.startDate = disc.Start_Date__c;
            this.endDate = disc.End_Date__c;
            this.isActive = disc.Active__c;
        }
    }

    @AuraEnabled
    public static List<DiscountWrapper> getAllDiscountsWrapper() {
        return DiscountListService.getDiscountWrappers();
    }

    @AuraEnabled
    public static Discount__c toggleDiscountActive(String discountId, Boolean currentStatus) {
        return DiscountListService.toggleActive(discountId, currentStatus);
    }

    @AuraEnabled
    public static Integer getTotalDiscountCount() {
        return DiscountListService.getTotalDiscountCount();
    }

    @AuraEnabled
    public static List<DiscountWrapper> getPagedDiscountsWrapper(Integer pageSize, Integer offset) {
        return DiscountListService.getPagedDiscountsWrapper(pageSize, offset);
    }
}