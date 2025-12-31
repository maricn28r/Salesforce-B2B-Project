@isTest
private class DiscountListControllerTest {
    private static final Integer TEST_COUNT = 5;

    @TestSetup
    static void makeData() {
        List<Discount__c> discounts = new List<Discount__c>();
        for (Integer i = 1; i <= TEST_COUNT; i++) {
            discounts.add(new Discount__c(
                    Name = 'Discount ' + (TEST_COUNT - i + 1),
                    Active__c = Math.mod(i, 2) == 0 ? true : false,
                    Start_Date__c = Date.today(),
                    End_Date__c = Date.today().addDays(i)
            ));
        }
        insert discounts;
    }

    @isTest
    static void getAllDiscountsWrapper_DelegatesCorrectly() {
        Test.startTest();
        List<DiscountListController.DiscountWrapper> result = DiscountListController.getAllDiscountsWrapper();
        Test.stopTest();
        System.assertEquals(TEST_COUNT, result.size(), 'Kontroler powinien zwrócić wszystkie ' + TEST_COUNT + ' rabatów.');
        System.assertEquals('Discount 1', result[0].name, 'Pierwszy element powinien być poprawnie posortowany (Discount 1).');
        System.assertEquals(false, result[0].isActive, 'Status aktywacji pierwszego rabatu powinien być poprawny (false).');
    }

    @isTest
    static void toggleDiscountActive_DelegatesAndTogglesStatus() {
        Discount__c discToToggle = [SELECT Id, Active__c FROM Discount__c WHERE Name = 'Discount 1'];
        Boolean initialStatus = discToToggle.Active__c;
        System.assertEquals(false, initialStatus, 'Początkowy status powinien być FAŁSZ.');
        Test.startTest();
        Discount__c toggledDisc = DiscountListController.toggleDiscountActive(discToToggle.Id, initialStatus);
        Test.stopTest();
        System.assertEquals(true, toggledDisc.Active__c, 'Status po przełączeniu powinien być PRAWDA.');
        Discount__c dbCheck = [SELECT Active__c FROM Discount__c WHERE Id = :discToToggle.Id];
        System.assertEquals(true, dbCheck.Active__c, 'Zmiana statusu powinna zostać zapisana w bazie danych.');
    }

    @isTest
    static void getTotalDiscountCount_DelegatesCorrectly() {
        Test.startTest();
        Integer count = DiscountListController.getTotalDiscountCount();
        Test.stopTest();
        System.assertEquals(TEST_COUNT, count, 'Kontroler powinien zwrócić poprawną liczbę rabatów.');
    }

}