@IsTest
private class PatientServiceTest {

    @IsTest
    static void testMinorPatient() {

        Patient__c patient = new Patient__c(
            Name = 'Minor Patient',
            DOB__c = Date.today().addYears(-15)
        );
        insert patient;

        Integer result = PatientService.calculateAgeGroup(patient.Id);

        System.assertEquals(1, result);
    }

    @IsTest
    static void testAdultPatient() {

        Patient__c patient = new Patient__c(
            Name = 'Adult Patient',
            DOB__c = Date.today().addYears(-30)
        );
        insert patient;

        Integer result = PatientService.calculateAgeGroup(patient.Id);

        System.assertEquals(2, result);
    }

    @IsTest
    static void testSeniorPatient() {

        Patient__c patient = new Patient__c(
            Name = 'Senior Patient',
            DOB__c = Date.today().addYears(-65)
        );
        insert patient;

        Integer result = PatientService.calculateAgeGroup(patient.Id);

        System.assertEquals(3, result);
    }
}
