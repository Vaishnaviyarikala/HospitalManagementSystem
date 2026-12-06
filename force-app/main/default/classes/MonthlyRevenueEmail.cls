
public class MonthlyRevenueEmail implements Schedulable {

    public void execute(SchedulableContext sc) {

        List<AggregateResult> results = [
            SELECT Department__c department,
                   SUM(Amount_Due__c) totalAmount
            FROM Billing__c
            WHERE CreatedDate = LAST_MONTH
            GROUP BY Department__c
        ];

        String emailBody = 'Monthly Revenue by Department\n\n';
        Decimal grandTotal = 0;

        for (AggregateResult result : results) {
            String department = (String) result.get('department');
            Decimal amount = (Decimal) result.get('totalAmount');

            emailBody += department + ': INR ' + amount + '\n';
            grandTotal += amount;
        }

        emailBody += '\nTotal Monthly Revenue: INR ' + grandTotal;

        Messaging.SingleEmailMessage mail =
            new Messaging.SingleEmailMessage();

        // Configure the recipient using a secure org-specific setting.
        // Do not hardcode personal email addresses in source control.

        mail.setSubject('Monthly Hospital Revenue Report');
        mail.setPlainTextBody(emailBody);

        // Add the configured recipient before sending.
    }
}
