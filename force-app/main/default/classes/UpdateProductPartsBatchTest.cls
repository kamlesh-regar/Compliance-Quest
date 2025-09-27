@isTest
public class UpdateProductPartsBatchTest {
    @TestSetup
    static void makeData(){
        Product2 product = new Product2();
        product.Name = 'Test Product';
        product.ProductCode = 'ProductCode';
        product.IsActive = false;
        insert product;

        SQX_Part__c part = new SQX_Part__c();
        part.Name = 'Test Product';
        part.Part_Number__c = 'ProductCode';
        part.Active__c = true;
        insert part;

        part = new SQX_Part__c();
        part.Name = 'Test Part';
        part.Part_Number__c = 'Test Part Number';
        part.Active__c = true;
        insert part;
    }
    public static testMethod void testUpdateProductPartsBatch(){
        Test.startTest();
        UpdateProductPartsBatch.scheduleThisBatch();
        Test.stopTest();
        
    }
}