public with sharing class StrategyDiscountCumulative implements StrategyDiscount {
    public List<DiscountController.ProductForDiscount> choseDiscount(
            Discount_Strategy_Setting__mdt strategy,
            Map<Id, Product2> productDetailsMap,
            Map<Id, Decimal> basePricesMap,
            Set<Id> productIds, Map<Id,
            ProductSearchController.ProductSelectionWrapper> inputWrapperMap,
            Map<Id, List<Id>> allOrdesIdProductsList,
            List<Discount__c> discounts
    ) {
        DiscountService.DiscountCart cumulativeCart = new DiscountService.DiscountCart();
        cumulativeCart.discounts = discounts;
        DiscountService.calculateCart(cumulativeCart, strategy, productDetailsMap, basePricesMap, productIds, inputWrapperMap, allOrdesIdProductsList);

        return cumulativeCart.discountedProducts;
    }
}