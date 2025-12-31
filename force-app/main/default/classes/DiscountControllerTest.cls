@isTest
private class DiscountControllerTest {
    private static final Integer TEST_PRODUCT_COUNT = 5;
    private static Id opportunityId;

    @TestSetup
    static void setupTestData() {
        Id standardPricebookId = Test.getStandardPricebookId();
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        Opportunity opp = new Opportunity(
                Name = 'Test Opp',
                StageName = 'Prospecting',
                CloseDate = Date.today().addDays(30),
                AccountId = acc.Id,
                Pricebook2Id = standardPricebookId
        );
        insert opp;
        opportunityId = opp.Id;
        List<Product2> products = new List<Product2>();
        List<PricebookEntry> pbes = new List<PricebookEntry>();
        for (Integer i = 1; i <= TEST_PRODUCT_COUNT; i++) {
            products.add(new Product2(
                    Name = 'Prod' + i,
                    IsActive = true,
                    Family = 'CatA'
            ));
        }
        insert products;

        for (Product2 prod : products) {
            pbes.add(new PricebookEntry(
                    Pricebook2Id = standardPricebookId,
                    Product2Id = prod.Id,
                    UnitPrice = 100.00,
                    IsActive = true
            ));
        }
        insert pbes;

        Discount__c disc = new Discount__c(
                Name = 'Test Discount',
                Active__c = true,
                Type__c = 'Percentage',
                Percentage_Value__c = 10.0
        );
        insert disc;
    }

    @isTest
    static void createDiscount_Success() {
        List<Product2> products = [SELECT Id, Name FROM Product2 LIMIT 2];
        List<DiscountController.ProductForDiscount> selectedProducts = new List<DiscountController.ProductForDiscount>();
        for(Product2 p : products) {
            DiscountController.ProductForDiscount w = new DiscountController.ProductForDiscount();
            w.productId = p.Id;
            selectedProducts.add(w);
        }

        Discount__c newDiscount = new Discount__c(
                Name = 'New Test Discount',
                Active__c = true
        );

        Test.startTest();
        Discount__c createdDiscount = DiscountController.createDiscount(newDiscount, selectedProducts);
        Test.stopTest();

        System.assertNotEquals(null, createdDiscount.Id, 'Rabat powinien zostać utworzony.');
        Integer entriesCount = [SELECT COUNT() FROM Discount_Entry__c WHERE Discount__c = :createdDiscount.Id];
        System.assertEquals(2, entriesCount, 'Powinny zostać utworzone 2 wpisy rabatowe.');
    }


    @isTest
    static void getPicklistValues_Success() {
        Test.startTest();
        List<DiscountController.PicklistOption> options = DiscountController.getPicklistValues('Discount__c', 'Type__c');
        Test.stopTest();

        System.assertNotEquals(null, options, 'Powinna zwrócić listę opcji PicklistOption.');
        System.assert(options.size() > 0, 'Lista opcji powinna być niepusta.');
        System.assertEquals('Percentage', options[0].value, 'Pierwsza wartość powinna być poprawna (jeśli znana kolejność).');
    }
}