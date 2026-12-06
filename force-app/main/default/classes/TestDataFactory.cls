@IsTest
public class TestDataFactory {

    public static Patient__c createPatient() {
        Patient__c patient = new Patient__c(
            Name = 'Factory Test Patient',
            DOB__c = Date.newInstance(1995, 5, 10),
            Email__c = 'factorytest@example.com'
        );

        insert patient;
        return patient;
    }

    public static Doctor__c createDoctor() {
        Doctor__c doctor = new Doctor__c(
            Name = 'Factory Test Doctor',
            License_No__c = 'MCI-987654'
        );

        insert doctor;
        return doctor;
    }
}
