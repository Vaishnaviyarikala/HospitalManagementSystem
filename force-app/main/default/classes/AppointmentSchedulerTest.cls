@IsTest
private class AppointmentSchedulerTest {

    @TestSetup
    static void setupData() {

        Patient__c patient = new Patient__c(
            Name = 'Scheduler Patient'
        );
        insert patient;

        Doctor__c doctor = new Doctor__c(
            Name = 'Scheduler Doctor',
            License_No__c = 'MCI-111111'
        );

        for (Schema.PicklistEntry entry :
             Doctor__c.Availability__c.getDescribe().getPicklistValues()) {

            if (entry.isActive() && entry.getValue() != 'On Leave') {
                doctor.Availability__c = entry.getValue();
                break;
            }
        }
        insert doctor;

        Date tomorrow = Date.today().addDays(1);

        Appointment__c booked = new Appointment__c(
            Patient__c = patient.Id,
            Doctor__c = doctor.Id,
            Slot__c = DateTime.newInstance(
                tomorrow, Time.newInstance(10, 0, 0, 0)
            ),
            Status__c = 'Confirmed'
        );
        insert booked;

        Appointment__c cancelled = new Appointment__c(
            Patient__c = patient.Id,
            Doctor__c = doctor.Id,
            Slot__c = DateTime.newInstance(
                tomorrow, Time.newInstance(11, 0, 0, 0)
            ),
            Status__c = 'Cancelled'
        );
        insert cancelled;
    }

    @IsTest
    static void testAvailableSlots() {

        Doctor__c doctor = [
            SELECT Id FROM Doctor__c
            WHERE Name = 'Scheduler Doctor'
            LIMIT 1
        ];

        Date tomorrow = Date.today().addDays(1);

        Test.startTest();
        List<Datetime> slots =
            AppointmentScheduler.getAvailableSlots(
                doctor.Id, tomorrow, tomorrow
            );
        Test.stopTest();

        System.assert(!slots.isEmpty());

        System.assert(
            !slots.contains(
                DateTime.newInstance(
                    tomorrow, Time.newInstance(10, 0, 0, 0)
                )
            )
        );

        System.assert(
            slots.contains(
                DateTime.newInstance(
                    tomorrow, Time.newInstance(11, 0, 0, 0)
                )
            )
        );
    }

    @IsTest
    static void testInvalidDoctor() {

        try {
            AppointmentScheduler.getAvailableSlots(
                null, Date.today(), Date.today()
            );
            System.assert(false, 'Expected HospitalException');
        } catch (HospitalException ex) {
            System.assertEquals(
                'Invalid scheduling details.',
                ex.getMessage()
            );
        }
    }

    @IsTest
    static void testInvalidDateRange() {

        try {
            AppointmentScheduler.getAvailableSlots(
                UserInfo.getUserId(),
                Date.today().addDays(2),
                Date.today()
            );
            System.assert(false, 'Expected HospitalException');
        } catch (HospitalException ex) {
            System.assertEquals(
                'Invalid scheduling details.',
                ex.getMessage()
            );
        }
    }
}
