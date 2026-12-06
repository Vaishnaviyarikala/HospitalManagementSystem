@RestResource(urlMapping='/HMS/patient/*')
global with sharing class HospitalPatientRestAPI {

    @HttpGet
    global static Patient__c getPatient() {

        RestRequest req = RestContext.request;

        String patientId =
            req.requestURI.substringAfterLast('/');

        return [
            SELECT Id, Name, Patient_ID__c,
                   DOB__c, Blood_Group__c, Email__c
            FROM Patient__c
            WHERE Id = :patientId
            LIMIT 1
        ];
    }
}
