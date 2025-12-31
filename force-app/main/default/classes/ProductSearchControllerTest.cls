@IsTest
private class ProductSearchControllerTest {
    private static Id standardPbId = Test.getStandardPricebookId();

    @TestSetup
    static void makeData() {
        Account acc = new Account(Name = 'Test Account for Order');
        insert acc;

        Opportunity opp = new Opportunity(
            Name = 'Test Opp for Search',
            AccountId = acc.Id,
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            Pricebook2Id = standardPbId
        );
        insert opp;

        List<Product2> products = new List<Product2>();
        products.add(new Product2(Name = 'Product A (Electronics)', Family = 'Electronics', IsActive = true));
        products.add(new Product2(Name = 'Product B (Electronics)', Family = 'Electronics', IsActive = true));
        products.add(new Product2(Name = 'Product C (Software)', Family = 'Software', IsActive = true));
        insert products;

        List<PricebookEntry> pbEntries = new List<PricebookEntry>();
        pbEntries.add(new PricebookEntry(Pricebook2Id = standardPbId, Product2Id = products[0].Id, UnitPrice = 100.00, IsActive = true));
        pbEntries.add(new PricebookEntry(Pricebook2Id = standardPbId, Product2Id = products[1].Id, UnitPrice = 50.00, IsActive = true));
        pbEntries.add(new PricebookEntry(Pricebook2Id = standardPbId, Product2Id = products[2].Id, UnitPrice = 200.00, IsActive = true));
        insert pbEntries;
    }

    private static Opportunity getTestOpp() {
        return [SELECT Id FROM Opportunity LIMIT 1];
    }

    private static Product2 getTestProduct(String name) {
        return [SELECT Id FROM Product2 WHERE Name = :name LIMIT 1];
    }

    @IsTest
    static void testSearchAndCountProducts() {
        Opportunity opp = getTestOpp();
        Test.startTest();
        List<ProductSearchController.ProductWrapper> searchResults = ProductSearchController.searchProducts('Product A', '', 0, opp.Id);
        Integer totalCount = ProductSearchController.countProducts('', '', opp.Id);
        List<String> categories = ProductSearchController.getProductCategories(opp.Id);
        Test.stopTest();
        System.assertEquals(1, searchResults.size(), 'Search should find 1 product matching filter.');
        System.assertEquals(3, totalCount, 'Total count should match the number of active products.');
        System.assertEquals(2, categories.size(), 'Should return 2 unique categories.');
        System.assertEquals('Electronics', categories[0], 'Categories should be returned.');
    }
}