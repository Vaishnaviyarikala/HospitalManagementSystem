public class AppointmentTriggerHandler {


public static void beforeInsert(List<Appointment__c> newAppointments) {

    for (Appointment__c app : newAppointments) {

        if (app.Slot__c != null && app.Slot__c < System.now()) {
            app.addError('Appointment date and time cannot be in the past.');
        }
    }

    Set<Id> doctorIds = new Set<Id>();
    Set<Datetime> slotTimes = new Set<Datetime>();

    for (Appointment__c app : newAppointments) {
        if (app.Doctor__c != null && app.Slot__c != null) {
            doctorIds.add(app.Doctor__c);
            slotTimes.add(app.Slot__c);
        }
    }

    Set<String> bookedSlots = new Set<String>();

    if (!doctorIds.isEmpty() && !slotTimes.isEmpty()) {

        for (Appointment__c existingApp : [
            SELECT Doctor__c, Slot__c
            FROM Appointment__c
            WHERE Doctor__c IN :doctorIds
            AND Slot__c IN :slotTimes
            AND Status__c != 'Cancelled'
        ]) {
            String slotKey =
                String.valueOf(existingApp.Doctor__c) + '_' +
                String.valueOf(existingApp.Slot__c);

            bookedSlots.add(slotKey);
        }
    }

    for (Appointment__c app : newAppointments) {

        if (app.Doctor__c != null && app.Slot__c != null) {

            String slotKey =
                String.valueOf(app.Doctor__c) + '_' +
                String.valueOf(app.Slot__c);

            if (bookedSlots.contains(slotKey)) {
                app.addError(
                    'This doctor is already booked for the selected slot.'
                );
            } else {
                bookedSlots.add(slotKey);
            }
        }
    }


}




public static void beforeUpdate(
    List<Appointment__c> newAppointments,
    Map<Id, Appointment__c> oldMap
) {
    Set<Id> doctorIds = new Set<Id>();
    Set<Datetime> slotTimes = new Set<Datetime>();
    Set<Id> appointmentIds = new Set<Id>();

    for (Appointment__c app : newAppointments) {

        Appointment__c oldApp = oldMap.get(app.Id);

        if (app.Slot__c != oldApp.Slot__c &&
            app.Slot__c != null &&
            app.Slot__c < System.now()) {

            app.addError(
                'Appointment date and time cannot be in the past.'
            );
        }

        if (app.Doctor__c != null && app.Slot__c != null) {
            doctorIds.add(app.Doctor__c);
            slotTimes.add(app.Slot__c);
            appointmentIds.add(app.Id);
        }
    }

    Set<String> bookedSlots = new Set<String>();

    if (!doctorIds.isEmpty() && !slotTimes.isEmpty()) {

        for (Appointment__c existingApp : [
            SELECT Id, Doctor__c, Slot__c
            FROM Appointment__c
            WHERE Doctor__c IN :doctorIds
            AND Slot__c IN :slotTimes
            AND Status__c != 'Cancelled'
            AND Id NOT IN :appointmentIds
        ]) {
            String key =
                String.valueOf(existingApp.Doctor__c) + '_' +
                String.valueOf(existingApp.Slot__c);

            bookedSlots.add(key);
        }
    }

    for (Appointment__c app : newAppointments) {

        if (app.Doctor__c != null && app.Slot__c != null) {

            String key =
                String.valueOf(app.Doctor__c) + '_' +
                String.valueOf(app.Slot__c);

            if (bookedSlots.contains(key)) {
                app.addError(
                    'This doctor is already booked for the selected slot.'
                );
            } else {
                bookedSlots.add(key);
            }
        }
    }
}



public static void afterInsert(List<Appointment__c> newAppointments) {

    List<Task> taskList = new List<Task>();

    for (Appointment__c app : newAppointments) {

        Task t = new Task();

        t.Subject = 'Confirm Appointment with Patient';
        t.Status = 'Not Started';
        t.Priority = 'Normal';
        t.WhatId = app.Id;
        t.OwnerId = app.OwnerId;

        taskList.add(t);
    }

    if (!taskList.isEmpty()) {
        insert taskList;
    }
}



public static void afterUpdate(
    List<Appointment__c> newAppointments,
    Map<Id, Appointment__c> oldMap
) {
    List<Appointment__c> cancelledAppointments =
        new List<Appointment__c>();

    for (Appointment__c app : newAppointments) {

        Appointment__c oldApp = oldMap.get(app.Id);

        if (oldApp.Status__c != 'Cancelled' &&
            app.Status__c == 'Cancelled') {

            cancelledAppointments.add(app);
        }
    }

    if (!cancelledAppointments.isEmpty()) {
        sendCancellationEmails(cancelledAppointments);
    }
}

public static void sendCancellationEmails(
    List<Appointment__c> cancelledAppointments
) {
    Set<Id> patientIds = new Set<Id>();

    for (Appointment__c app : cancelledAppointments) {
        if (app.Patient__c != null) {
            patientIds.add(app.Patient__c);
        }
    }

    Map<Id, Patient__c> patientMap =
        new Map<Id, Patient__c>([
            SELECT Id, Email__c, Name
            FROM Patient__c
            WHERE Id IN :patientIds
        ]);

    List<Messaging.SingleEmailMessage> emails =
        new List<Messaging.SingleEmailMessage>();

    for (Appointment__c app : cancelledAppointments) {

        Patient__c patient = patientMap.get(app.Patient__c);

        if (patient != null && !String.isBlank(patient.Email__c)) {

            Messaging.SingleEmailMessage email =
                new Messaging.SingleEmailMessage();

            email.setToAddresses(new String[] { patient.Email__c });
            email.setSubject('Appointment Cancellation - Hospital Management System');

            email.setPlainTextBody(
                'Dear ' + patient.Name + ',\n\n' +
                'Your hospital appointment has been cancelled.\n\n' +
                'We apologize for the inconvenience. Please contact the hospital to reschedule your appointment.\n\n' +
                'Thank you,\nHospital Management Team'
            );

            emails.add(email);
        }
    }

    if (!emails.isEmpty()) {
        Messaging.sendEmail(emails);
    }
}


public static void afterDelete(List<Appointment__c> oldAppointments) {

    Set<Id> doctorIds = new Set<Id>();

    for (Appointment__c app : oldAppointments) {
        if (app.Doctor__c != null) {
            doctorIds.add(app.Doctor__c);
        }
    }

    if (doctorIds.isEmpty()) {
        return;
    }

    Map<Id, Integer> doctorCountMap = new Map<Id, Integer>();

    for (AggregateResult result : [
        SELECT Doctor__c, COUNT(Id) activeCount
        FROM Appointment__c
        WHERE Doctor__c IN :doctorIds
        AND Status__c != 'Cancelled'
        AND Status__c != 'Completed'
        GROUP BY Doctor__c
    ]) {
        doctorCountMap.put(
            (Id) result.get('Doctor__c'),
            (Integer) result.get('activeCount')
        );
    }

    List<Doctor__c> doctorsToUpdate = new List<Doctor__c>();

    for (Id doctorId : doctorIds) {

        Doctor__c doctor = new Doctor__c();

        doctor.Id = doctorId;
        doctor.Active_Appointments__c =
            doctorCountMap.containsKey(doctorId)
            ? doctorCountMap.get(doctorId)
            : 0;

        doctorsToUpdate.add(doctor);
    }

    if (!doctorsToUpdate.isEmpty()) {
        update doctorsToUpdate;
    }
}

}
