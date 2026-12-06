public class LabResultProcessor implements Queueable {

    public void execute(QueueableContext context) {

        List<Medical_Record__c> records = [
            SELECT Id, Diagnosis__c, Prescription__c
            FROM Medical_Record__c
            LIMIT 100
        ];

        for (Medical_Record__c record : records) {
            if (String.isBlank(record.Diagnosis__c)) {
                record.Diagnosis__c = 'Lab Result Processed';
            }
        }

        List<Medical_Record__c> recordsToUpdate =
            new List<Medical_Record__c>();

        for (Medical_Record__c record : records) {
            if (record.Diagnosis__c == 'Lab Result Processed') {
                recordsToUpdate.add(record);
            }
        }

        if (!recordsToUpdate.isEmpty()) {
            update recordsToUpdate;
        }

        System.debug('Lab results processed: ' + recordsToUpdate.size());

        if (records.size() == 100) {
            System.enqueueJob(new LabResultProcessor());
        }
    }
}
