public with sharing class DiscountGlobalSettingsController {
    private static final String STRATEGY_NAME = 'GLOBAL_STRATEGY';

    @AuraEnabled
    public static Discount_Strategy_Setting__mdt getGlobalSettings() {
        return DiscountService.getStrategy(STRATEGY_NAME);
    }

    @AuraEnabled
    public static Id saveGlobalSettings(String aggregationStrategy, Decimal priceFloorPercentage) {
        try {
            return DiscountGlobalSettingsService.enqueueSettingsDeployment(aggregationStrategy, priceFloorPercentage);
        } catch (DiscountGlobalSettingsService.DiscountGlobalSettingsException e) {
            throw new AuraHandledException(e.getMessage());
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}