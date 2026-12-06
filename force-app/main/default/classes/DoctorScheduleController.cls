public with sharing class DoctorScheduleController {

    @AuraEnabled(cacheable=true)
    public static List<Appointment__c> getAppointmentsByDoctor(
        Id doctorId,
        Date selectedDate
    ) {
        return [
            SELECT Id, Name, Slot__c, Status__c,
                   Patient__c, Patient__r.Name,
                   Doctor__c, Doctor__r.Name
            FROM Appointment__c
            WHERE Doctor__c = :doctorId
            AND DAY_ONLY(Slot__c) = :selectedDate
            ORDER BY Slot__c
        ];
    }
}
