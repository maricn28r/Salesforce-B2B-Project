@isTest
private class DiscountListServiceTest {
    private static final Integer TEST_COUNT = 5;

    @TestSetup
    static void makeData() {
        List<Discount__c> discounts = new List<Discount__c>();
        for (Integer i = 1; i <= TEST_COUNT; i++) {
            Discount__c testDiscount = new Discount__c();
            testDiscount.Name = 'Discount ' + (TEST_COUNT - i + 1);
            testDiscount.Active__c = Math.mod(i, 2) == 0 ? true : false;
            testDiscount.Start_Date__c = Date.today();
            testDiscount.End_Date__c = Date.today().addDays(i);
            discounts.add(testDiscount);
        }
        insert discounts;
    }
    @isTest
    static void getDiscountWrappers_ReturnsAllDiscountsSorted() {
        Test.startTest();
        List<DiscountListController.DiscountWrapper> result = DiscountListService.getDiscountWrappers();
        Test.stopTest();
        System.assertEquals(TEST_COUNT, result.size(), 'Powinno zostać zwróconych ' + TEST_COUNT + ' rabatów.');
        System.assertEquals('Discount 1', result[0].name, 'Pierwszy rabat powinien być "Discount 1" (sortowanie ASC).');
        System.assertEquals('Discount 5', result[4].name, 'Ostatni rabat powinien być "Discount 5".');
    }
    @isTest
    static void toggleActive_TogglesStatus() {
        Discount__c activeDiscount = [SELECT Id, Active__c FROM Discount__c WHERE Name = 'Discount 1'];
        System.assertEquals(false, activeDiscount.Active__c);
        Test.startTest();
        Discount__c toggledActive = DiscountListService.toggleActive(activeDiscount.Id, activeDiscount.Active__c);
        Test.stopTest();
        System.assertEquals(true, toggledActive.Active__c, 'Status powinien zostać zmieniony na PRAWDA.');
        Discount__c dbCheckActive = [SELECT Active__c FROM Discount__c WHERE Id = :activeDiscount.Id];
        System.assertEquals(true, dbCheckActive.Active__c, 'Status w bazie danych powinien być PRAWDA.');
    }
    @isTest
    static void getPagedDiscountsWrapper_ReturnsCorrectPage() {
        Integer pageSize = 2;
        Integer offset = 2;
        Test.startTest();
        List<DiscountListController.DiscountWrapper> pageResult = DiscountListService.getPagedDiscountsWrapper(pageSize, offset);
        Test.stopTest();
        System.assertEquals(2, pageResult.size(), 'Powinny zostać zwrócone 2 elementy (rozmiar strony).');
        System.assertEquals('Discount 3', pageResult[0].name, 'Powinien to być trzeci element po offset.');
        System.assertEquals('Discount 4', pageResult[1].name, 'Powinien to być czwarty element po offset.');
    }
    @isTest
    static void getTotalDiscountCount_ReturnsCorrectCount() {
        Test.startTest();
        Integer count = DiscountListService.getTotalDiscountCount();
        Test.stopTest();
        System.assertEquals(TEST_COUNT, count, 'Liczba rabatów powinna wynosić ' + TEST_COUNT + '.');
    }
}