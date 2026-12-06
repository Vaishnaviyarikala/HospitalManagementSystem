@IsTest(SeeAllData=false)
private class MonthlyBillingReportTest {

    private static Billing__c createTestBill() {

        Patient__c patient = new Patient__c(
            Name = 'Billing Test Patient'
        );
        insert patient;

        Doctor__c doctor = new Doctor__c(
            Name = 'Billing Test Doctor',
            License_No__c = 'MCI-654321'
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

        Billing__c bill = new Billing__c(
            Appointment__c = appointment.Id,
            Amount_Due__c = 5000
        );
        insert bill;

        Test.setCreatedDate(
            bill.Id,
            DateTime.now().addMonths(-1)
        );

        return bill;
    }

    @IsTest
    static void testMonthlyBillingBatch() {

        Billing__c bill = createTestBill();

        Test.startTest();

        Database.executeBatch(
            new MonthlyBillingReport(),
            100
        );

        Test.stopTest();

        System.assertEquals(
            1,
            [SELECT COUNT() FROM Billing__c WHERE Id = :bill.Id]
        );
    }

    @IsTest
    static void testMonthlyBillingSchedule() {

        createTestBill();

        Test.startTest();

        String jobId = System.schedule(
            'Test Monthly Billing Report',
            '0 0 6 1 * ?',
            new MonthlyBillingReport()
        );

        Test.stopTest();

        System.assertNotEquals(null, jobId);
    }
}
