public class DiscountGlobalSettingsService implements Metadata.DeployCallback {

    private static final String STRATEGY_NAME = 'GLOBAL_STRATEGY';

    public class DiscountGlobalSettingsException extends Exception {}

    public static Id enqueueSettingsDeployment(String aggregationStrategy, Decimal priceFloorPercentage) {
        Map<String, Discount_Strategy_Setting__mdt> allSettings = Discount_Strategy_Setting__mdt.getAll();
        Discount_Strategy_Setting__mdt existingSetting = allSettings.get(STRATEGY_NAME);

        if (existingSetting == null) {
            throw new DiscountGlobalSettingsException('Rekord GLOBAL_STRATEGY nie został znaleziony.');
        }

        Metadata.CustomMetadata customMetadata = new Metadata.CustomMetadata();
        customMetadata.fullName = existingSetting.getSObjectType().getDescribe().getName() + '.' + existingSetting.DeveloperName;
        customMetadata.label = existingSetting.MasterLabel;
        Metadata.CustomMetadataValue aggStrategy = new Metadata.CustomMetadataValue();
        aggStrategy.field = 'Aggregation_Strategy__c';
        aggStrategy.value = aggregationStrategy;
        customMetadata.values.add(aggStrategy);
        Metadata.CustomMetadataValue priceFloor = new Metadata.CustomMetadataValue();
        priceFloor.field = 'Price_Floor_Percentage__c';
        priceFloor.value = String.valueOf(priceFloorPercentage);
        customMetadata.values.add(priceFloor);
        Metadata.DeployContainer mdContainer = new Metadata.DeployContainer();
        mdContainer.addMetadata(customMetadata);
        DiscountGlobalSettingsService callback = new DiscountGlobalSettingsService();
        Id jobId = Metadata.Operations.enqueueDeployment(mdContainer, callback);

        return jobId;
    }

    public void handleResult(Metadata.DeployResult result, Metadata.DeployCallbackContext context) {
        if (result.status == Metadata.DeployStatus.SUCCEEDED) {
            System.debug('Wdrożenie CMDT zakończone sukcesem. Job ID: ' + context.getCallbackJobId());
        } else {
            System.debug('Wdrożenie CMDT NIE POWIODŁO SIĘ. Job ID: ' + context.getCallbackJobId());

        }
    }
}