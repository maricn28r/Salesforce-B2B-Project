@isTest
private class DiscountGlobalSettingsServiceTest {
    private static final String GLOBAL_STRATEGY = 'GLOBAL_STRATEGY';
    private static final String AGGREGATION_STRATEGY_TEST = 'TEST_AGGREGATION';
    private static final Decimal PRICE_FLOOR_PERCENTAGE_TEST = 15.0;

    @isTest
    static void handleResult_Success() {
        Metadata.DeployResult successResult = new Metadata.DeployResult();
        successResult.status = Metadata.DeployStatus.SUCCEEDED;
        Metadata.DeployCallbackContext context = new Metadata.DeployCallbackContext();
        DiscountGlobalSettingsService service = new DiscountGlobalSettingsService();
        Test.startTest();
        service.handleResult(successResult, context);
        Test.stopTest();
    }
}