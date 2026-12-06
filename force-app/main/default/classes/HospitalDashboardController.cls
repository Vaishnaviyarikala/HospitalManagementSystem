public with sharing class HospitalDashboardController {

    @AuraEnabled(cacheable=true)
    public static Integer getTotalAppointments() {
        return [SELECT COUNT() FROM Appointment__c];
    }

    @AuraEnabled(cacheable=true)
    public static List<Department__c> getDepartmentSummary() {
        return [
            SELECT Id, Name, Floor__c, Bed_Count__c
            FROM Department__c
            ORDER BY Name
        ];
    }

    @AuraEnabled
    public static Integer getTodayAppointmentsCount() {
        return [
            SELECT COUNT()
            FROM Appointment__c
            WHERE Slot__c = TODAY
        ];
    }

    @AuraEnabled
    public static Integer getTodayCompletedAppointments() {
        return [
            SELECT COUNT()
            FROM Appointment__c
            WHERE Slot__c = TODAY
            AND Status__c = 'Completed'
        ];
    }

    @AuraEnabled
    public static Integer getTodayPendingAppointments() {
        return [
            SELECT COUNT()
            FROM Appointment__c
            WHERE Slot__c = TODAY
            AND Status__c IN ('Requested', 'Confirmed')
        ];
    }
}
