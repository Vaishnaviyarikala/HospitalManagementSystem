global class MonthlyBillingReport
    implements Database.Batchable<SObject>,
               Database.Stateful,
               Schedulable {

    global Decimal totalRevenue = 0;
    global Integer totalBills = 0;

    global String financeEmail = 'finance@yourhospital.com';

    global Database.QueryLocator start(
        Database.BatchableContext bc
    ) {
        return Database.getQueryLocator([
            SELECT Id, Amount_Due__c
            FROM Billing__c
            WHERE CreatedDate = LAST_MONTH
        ]);
    }

    global void execute(
        Database.BatchableContext bc,
        List<SObject> records
    ) {
        for (SObject item : records) {
            Billing__c bill = (Billing__c)item;

            totalRevenue += bill.Amount_Due__c == null
                ? 0 : bill.Amount_Due__c;
            totalBills++;
        }
    }

    global void finish(Database.BatchableContext bc) {
        String reportBody =
            'Monthly Hospital Billing Report\n\n' +
            'Total Bills: ' + totalBills + '\n' +
            'Total Revenue: Rs. ' + totalRevenue;

        Messaging.SingleEmailMessage email =
            new Messaging.SingleEmailMessage();

        email.setToAddresses(new String[] { financeEmail });
        email.setSubject('Monthly Hospital Billing Report');
        email.setPlainTextBody(reportBody);

        Messaging.sendEmail(
            new Messaging.SingleEmailMessage[] { email }
        );

        System.debug(reportBody);
    }

    global void execute(SchedulableContext sc) {
        Database.executeBatch(new MonthlyBillingReport(), 100);
    }
}
