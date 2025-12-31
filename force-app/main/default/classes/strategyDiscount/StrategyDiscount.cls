public interface StrategyDiscount {
    List<DiscountController.ProductForDiscount> choseDiscount(
            Discount_Strategy_Setting__mdt strategy,
            Map<Id, Product2> productDetailsMap,
            Map<Id, Decimal> basePricesMap,
            Set<Id> productIds,
            Map<Id, ProductSearchController.ProductSelectionWrapper> inputWrapperMap,
            Map<Id, List<Id>> allOrdesIdProductsList,
            List<Discount__c> discounts
    );
}