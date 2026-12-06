@IsTest
private class DailyAppointmentReminderTest {

    @IsTest
    static void testDailyReminder() {

        Patient__c patient = new Patient__c(
            Name = 'Reminder Patient'
        );
        insert patient;

        Doctor__c doctor = new Doctor__c(
            Name = 'Reminder Doctor',
            License_No__c = 'MCI-222222'
        );

        for (Schema.PicklistEntry entry :
             Doctor__c.Availability__c.getDescribe().getPicklistValues()) {

            if (entry.isActive() && entry.getValue() != 'On Leave') {
                doctor.Availability__c = entry.getValue();
                break;
            }
        }
        insert doctor;

        Appointment__c appointment = new Appointment__c(
            Patient__c = patient.Id,
            Doctor__c = doctor.Id,
            Slot__c = DateTime.newInstance(
    Date.today().addDays(1),
    Time.newInstance(10, 0, 0, 0)
),
            Status__c = 'Confirmed'
        );
        insert appointment;

        Test.startTest();

        String jobId = System.schedule(
            'Daily Reminder Test',
            '0 0 0 * * ?',
            new DailyAppointmentReminder()
        );

        Test.stopTest();

        System.assertNotEquals(null, jobId);
    }

    @IsTest
    static void testReminderWithoutAppointments() {

        Test.startTest();

        String jobId = System.schedule(
            'Empty Daily Reminder Test',
            '0 0 1 * * ?',
            new DailyAppointmentReminder()
        );

        Test.stopTest();

        System.assertNotEquals(null, jobId);
    }
}
