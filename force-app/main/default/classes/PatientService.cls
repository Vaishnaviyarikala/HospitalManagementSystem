public class PatientService {

    public static Integer calculateAgeGroup(Id patientId) {

        Patient__c patient = [
            SELECT Id, Age__c
            FROM Patient__c
            WHERE Id = :patientId
            LIMIT 1
        ];

        if (patient.Age__c == null) {
            throw new HospitalException('Patient age is not available.');
        }

        if (patient.Age__c < 18) {
            return 1;
        } else if (patient.Age__c < 60) {
            return 2;
        } else {
            return 3;
        }
    }

}
