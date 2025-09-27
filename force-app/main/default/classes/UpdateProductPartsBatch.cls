public with sharing class UpdateProductPartsBatch implements Database.Batchable<sObject>, Schedulable{
    public Database.QueryLocator start(Database.BatchableContext BC){
        return Database.getQueryLocator('SELECT Id, Name, Part_Number__c, Active__c, Product__c FROM SQX_Part__c WHERE Product__c = NULL AND Active__c = TRUE');
    }
    public void execute(Database.BatchableContext BC, List<SQX_Part__c> partList){
        List<SQX_Part__c> partToUpdate = new List<SQX_Part__c>();
        List<Product2> productList = new List<Product2>();
        Set<String> setOfPartNumber = new Set<String>();
        Set<String> setOfProductName = new Set<String>();
        for(SQX_Part__c part : partList){
            setOfPartNumber.add(part.Part_Number__c);
            setOfProductName.add(part.Name);
        }
        Map<String, Product2> mapOfProduct = new Map<String, Product2>();
        for(Product2 pro : [SELECT Id, Name, ProductCode, IsActive FROM Product2 WHERE Name IN :setOfProductName AND ProductCode IN :setOfPartNumber]){
            mapOfProduct.put(pro.Name+pro.ProductCode, pro);
        }
        for(SQX_Part__c part : partList){
            if(mapOfProduct.containsKey(part.Name+part.Part_Number__c) && mapOfProduct.get(part.Name+part.Part_Number__c).IsActive == false){
                mapOfProduct.get(part.Name+part.Part_Number__c).IsActive = true;
                productList.add(mapOfProduct.get(part.Name+part.Part_Number__c));
            } else if(!mapOfProduct.containsKey(part.Name+part.Part_Number__c)){
                Product2 newProduct = new Product2();
                newProduct.Name = part.Name;
                newProduct.ProductCode = part.Part_Number__c;
                newProduct.IsActive = true;
                productList.add(newProduct);
                mapOfProduct.put(part.Name+part.Part_Number__c, newProduct);
            }
        }
        if(!productList.isEmpty()){
            upsert productList;
        }
        for(SQX_Part__c part : partList){
            if(mapOfProduct.containsKey(part.Name+part.Part_Number__c)){
                part.Product__c = mapOfProduct.get(part.Name+part.Part_Number__c).Id;
                partToUpdate.add(part);
            }
        }
        if(!partToUpdate.isEmpty()){
            update partToUpdate;
        }
    }
    public void finish(Database.BatchableContext BC){
        AsyncApexJob job = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email FROM AsyncApexJob WHERE Id = :BC.getJobId()];
    }
    public void execute(SchedulableContext SC){
        Database.executeBatch(new UpdateProductPartsBatch(), 200);
    }
    public static void scheduleThisBatch(){
        String sch = '0 0 6 ? * *';
        String jobID = System.schedule('UpdateProductPartsBatch At 6 Every Day', sch, new UpdateProductPartsBatch());
    }
}