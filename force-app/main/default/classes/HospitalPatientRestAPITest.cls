@IsTest
private class HospitalPatientRestAPITest {

    @IsTest
    static void testGetPatient() {

        Patient__c patient = new Patient__c(
            Name = 'REST Test Patient',
            Blood_Group__c = 'O+',
            Email__c = 'patient@example.com'
        );
        insert patient;

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.requestURI =
            '/services/apexrest/HMS/patient/' + patient.Id;
        request.httpMethod = 'GET';

        RestContext.request = request;
        RestContext.response = response;

        Test.startTest();

        Patient__c result =
            HospitalPatientRestAPI.getPatient();

        Test.stopTest();

        System.assertEquals(patient.Id, result.Id);
        System.assertEquals('REST Test Patient', result.Name);
        System.assertEquals('O+', result.Blood_Group__c);
        System.assertEquals('patient@example.com', result.Email__c);
    }
}
