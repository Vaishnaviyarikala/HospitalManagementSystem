public class EmailService {

    public static void sendEmail(
        String toAddress,
        String subject,
        String body
    ) {
        if (String.isBlank(toAddress)) {
            throw new HospitalException('Email address is required.');
        }

        Messaging.SingleEmailMessage email =
            new Messaging.SingleEmailMessage();

        email.setToAddresses(new String[] { toAddress });
        email.setSubject(subject);
        email.setPlainTextBody(body);

        Messaging.sendEmail(
            new Messaging.SingleEmailMessage[] { email }
        );
    }

    public static void sendPatientEmail(
        String emailAddress,
        String message
    ) {
        sendEmail(
            emailAddress,
            'Hospital Notification',
            message
        );
    }

    public static void sendDoctorEmail(
        String emailAddress,
        String message
    ) {
        sendEmail(
            emailAddress,
            'Doctor Notification',
            message
        );
    }
}
