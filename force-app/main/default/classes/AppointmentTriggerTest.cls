@IsTest
private class AppointmentTriggerTest {

    // Create a doctor with valid availability
    static Doctor__c createDoctor() {
        Doctor__c doctor = new Doctor__c(
            Name = 'Test Doctor',
            License_No__c = 'MCI-123456'
        );

        for (Schema.PicklistEntry entry :
             Doctor__c.Availability__c.getDescribe().getPicklistValues()) {

            if (entry.isActive() && entry.getValue() != 'On Leave') {
                doctor.Availability__c = entry.getValue();
                break;
            }
        }

        insert doctor;
        return doctor;
    }

    static Patient__c createPatient() {
        Patient__c patient = new Patient__c(
            Name = 'Test Patient',
            DOB__c = Date.newInstance(1995, 5, 10),
            Email__c = 'patienttest@example.com'
        );

        insert patient;
        return patient;
    }

    static Datetime futureSlot() {
        return DateTime.newInstance(
            Date.today().addDays(1),
            Time.newInstance(10, 0, 0, 0)
        );
    }

    // Test after insert and Task creation
    @IsTest
    static void testAppointmentTaskCreation() {

        Patient__c patient = createPatient();
        Doctor__c doctor = createDoctor();

        Appointment__c appointment = new Appointment__c(
            Patient__c = patient.Id,
            Doctor__c = doctor.Id,
            Slot__c = futureSlot(),
            Status__c = 'Confirmed'
        );

        Test.startTest();
        insert appointment;
        Test.stopTest();

        List<Task> tasks = [
            SELECT Id, Subject, WhatId
            FROM Task
            WHERE WhatId = :appointment.Id
        ];

        System.assertEquals(1, tasks.size());
        System.assertEquals(
            'Confirm Appointment with Patient',
            tasks[0].Subject
        );
    }

    // Test past appointment insertion
    @IsTest
    static void testPastAppointmentInsert() {

        Patient__c patient = createPatient();
        Doctor__c doctor = createDoctor();

        Appointment__c appointment = new Appointment__c(
            Patient__c = patient.Id,
            Doctor__c = doctor.Id,
            Slot__c = DateTime.newInstance(
                Date.today().addDays(-1),
                Time.newInstance(10, 0, 0, 0)
            ),
            Status__c = 'Confirmed'
        );

        Test.startTest();
        Database.SaveResult result =
            Database.insert(appointment, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
    }

    // Test duplicate doctor and slot during insertion
    @IsTest
    static void testDuplicateAppointmentInsert() {

        Patient__c patient = createPatient();
        Doctor__c doctor = createDoctor();

        Datetime slotTime = futureSlot();

        Appointment__c firstAppointment = new Appointment__c(
            Patient__c = patient.Id,
            Doctor__c = doctor.Id,
            Slot__c = slotTime,
            Status__c = 'Confirmed'
        );
        insert firstAppointment;

        Appointment__c secondAppointment = new Appointment__c(
            Patient__c = patient.Id,
            Doctor__c = doctor.Id,
            Slot__c = slotTime,
            Status__c = 'Confirmed'
        );

        Test.startTest();
        Database.SaveResult result =
            Database.insert(secondAppointment, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
    }

    // Test past appointment update
    @IsTest
    static void testPastAppointmentUpdate() {

        Patient__c patient = createPatient();
        Doctor__c doctor = createDoctor();

        Appointment__c appointment = new Appointment__c(
            Patient__c = patient.Id,
            Doctor__c = doctor.Id,
            Slot__c = futureSlot(),
            Status__c = 'Confirmed'
        );
        insert appointment;

        appointment.Slot__c = DateTime.newInstance(
            Date.today().addDays(-1),
            Time.newInstance(10, 0, 0, 0)
        );

        Test.startTest();
        Database.SaveResult result =
            Database.update(appointment, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
    }

    // Test duplicate booking during update
    @IsTest
    static void testDuplicateAppointmentUpdate() {

        Patient__c patient = createPatient();
        Doctor__c doctor = createDoctor();

        Datetime firstSlot = futureSlot();
        Datetime secondSlot = firstSlot.addHours(1);

        Appointment__c firstAppointment = new Appointment__c(
            Patient__c = patient.Id,
            Doctor__c = doctor.Id,
            Slot__c = firstSlot,
            Status__c = 'Confirmed'
        );

        Appointment__c secondAppointment = new Appointment__c(
            Patient__c = patient.Id,
            Doctor__c = doctor.Id,
            Slot__c = secondSlot,
            Status__c = 'Confirmed'
        );

        insert new List<Appointment__c>{
            firstAppointment, secondAppointment
        };

        secondAppointment.Slot__c = firstSlot;

        Test.startTest();
        Database.SaveResult result =
            Database.update(secondAppointment, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
    }

    // Test cancellation email

@IsTest
static void testCancellationEmail() {

    Patient__c patient = createPatient();
    Doctor__c doctor = createDoctor();

    Appointment__c appointment = new Appointment__c(
        Patient__c = patient.Id,
        Doctor__c = doctor.Id,
        Slot__c = futureSlot(),
        Status__c = 'Confirmed'
    );

    insert appointment;

    Test.startTest();

    appointment.Status__c = 'Cancelled';
    update appointment;

    Test.stopTest();

    Appointment__c updatedAppointment = [
        SELECT Status__c
        FROM Appointment__c
        WHERE Id = :appointment.Id
    ];

    System.assertEquals(
        'Cancelled',
        updatedAppointment.Status__c
    );
}


    // Test after delete doctor appointment count
    @IsTest
    static void testAppointmentDelete() {

        Patient__c patient = createPatient();
        Doctor__c doctor = createDoctor();

        Appointment__c firstAppointment = new Appointment__c(
            Patient__c = patient.Id,
            Doctor__c = doctor.Id,
            Slot__c = futureSlot(),
            Status__c = 'Confirmed'
        );

        Appointment__c secondAppointment = new Appointment__c(
            Patient__c = patient.Id,
            Doctor__c = doctor.Id,
            Slot__c = futureSlot().addHours(1),
            Status__c = 'Confirmed'
        );

        insert new List<Appointment__c>{
            firstAppointment, secondAppointment
        };

        Test.startTest();
        delete firstAppointment;
        Test.stopTest();

        Doctor__c updatedDoctor = [
            SELECT Active_Appointments__c
            FROM Doctor__c
            WHERE Id = :doctor.Id
        ];

        System.assertEquals(
            1,
            updatedDoctor.Active_Appointments__c
        );
    }
}
