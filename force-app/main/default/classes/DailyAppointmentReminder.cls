global class DailyAppointmentReminder implements Schedulable {

    global void execute(SchedulableContext sc) {

        List<Appointment__c> appointments = [
            SELECT Id, Name, Slot__c, Status__c
            FROM Appointment__c
            WHERE Slot__c = TODAY
            AND Status__c = 'Confirmed'
        ];

        for (Appointment__c appointment : appointments) {
            System.debug(
                'Appointment Reminder: ' + appointment.Name
            );
        }
    }
}
