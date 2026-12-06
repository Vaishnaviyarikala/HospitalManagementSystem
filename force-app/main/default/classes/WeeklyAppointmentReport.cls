global class WeeklyAppointmentReport implements Schedulable {

    global void execute(SchedulableContext sc) {

        Integer totalAppointments = [
            SELECT COUNT()
            FROM Appointment__c
            WHERE Slot__c = LAST_N_DAYS:7
        ];

        Messaging.SingleEmailMessage email =
            new Messaging.SingleEmailMessage();

        email.setToAddresses(
            new String[] {'sindhuyarikala@gmail.com'}
        );

        email.setSubject('Weekly Hospital Appointment Report');

        email.setPlainTextBody(
            'Weekly Appointment Summary\n\n' +
            'Total Appointments in the Last 7 Days: ' +
            totalAppointments
        );

        Messaging.sendEmail(
            new Messaging.SingleEmailMessage[] {email}
        );
    }
}
