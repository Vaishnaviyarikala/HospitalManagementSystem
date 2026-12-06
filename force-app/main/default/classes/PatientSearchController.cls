public with sharing class PatientSearchController {

    @AuraEnabled
    public static List<Patient__c> searchPatients(String searchKey) {

        if (String.isBlank(searchKey)) {
            return new List<Patient__c>();
        }

        String searchTerm = '%' + searchKey.trim() + '%';

        return [
            SELECT Id, Name, Patient_ID__c, DOB__c, Blood_Group__c
            FROM Patient__c
            WHERE Name LIKE :searchTerm
               OR Patient_ID__c LIKE :searchTerm
            ORDER BY Name
            LIMIT 50
        ];
    }
}
