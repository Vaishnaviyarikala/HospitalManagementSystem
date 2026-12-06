@IsTest
private class LabResultProcessorTest {

    @IsTest
    static void testLabResultProcessing() {

        Patient__c patient = new Patient__c(
            Name = 'Lab Test Patient'
        );
        insert patient;

        Medical_Record__c record = new Medical_Record__c(
            Patient__c = patient.Id,
            Prescription__c = 'Test Prescription'
        );
        insert record;

        Test.startTest();

        System.enqueueJob(new LabResultProcessor());

        Test.stopTest();

        Medical_Record__c updatedRecord = [
            SELECT Id, Diagnosis__c
            FROM Medical_Record__c
            WHERE Id = :record.Id
        ];

        System.assertEquals(
            'Lab Result Processed',
            updatedRecord.Diagnosis__c
        );
    }

    @IsTest
    static void testExistingDiagnosis() {

        Patient__c patient = new Patient__c(
            Name = 'Existing Diagnosis Patient'
        );
        insert patient;

        Medical_Record__c record = new Medical_Record__c(
            Patient__c = patient.Id,
            Diagnosis__c = 'Blood Test',
            Prescription__c = 'Medicine'
        );
        insert record;

        Test.startTest();

        System.enqueueJob(new LabResultProcessor());

        Test.stopTest();

        Medical_Record__c result = [
            SELECT Diagnosis__c
            FROM Medical_Record__c
            WHERE Id = :record.Id
        ];

        System.assertEquals('Blood Test', result.Diagnosis__c);
    }
}
