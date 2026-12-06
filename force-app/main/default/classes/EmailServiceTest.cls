@IsTest
private class EmailServiceTest {

    @IsTest
    static void testSendEmail() {
        Test.startTest();
        EmailService.sendEmail(
            'patient@example.com',
            'Test Subject',
            'Test email body'
        );
        Test.stopTest();
    }

    @IsTest
    static void testSendPatientEmail() {
        Test.startTest();
        EmailService.sendPatientEmail(
            'patient@example.com',
            'Patient notification'
        );
        Test.stopTest();
    }

    @IsTest
    static void testSendDoctorEmail() {
        Test.startTest();
        EmailService.sendDoctorEmail(
            'doctor@example.com',
            'Doctor notification'
        );
        Test.stopTest();
    }

    @IsTest
    static void testBlankEmail() {
        try {
            EmailService.sendEmail(
                '',
                'Test Subject',
                'Test Body'
            );
            System.assert(false, 'Expected HospitalException');
        } catch (HospitalException ex) {
            System.assertEquals(
                'Email address is required.',
                ex.getMessage()
            );
        }
    }
}
