trigger AppointmentTrigger on Appointment__c (
    before insert,
    before update,
    after insert,
    after update,
    after delete
) {
    if (Trigger.isBefore && Trigger.isInsert) {
        AppointmentTriggerHandler.beforeInsert(Trigger.new);
    }

    if (Trigger.isBefore && Trigger.isUpdate) {
        AppointmentTriggerHandler.beforeUpdate(
            Trigger.new,
            Trigger.oldMap
        );
    }

    if (Trigger.isAfter && Trigger.isInsert) {
        AppointmentTriggerHandler.afterInsert(Trigger.new);
    }

    if (Trigger.isAfter && Trigger.isUpdate) {
        AppointmentTriggerHandler.afterUpdate(
            Trigger.new,
            Trigger.oldMap
        );
    }

    if (Trigger.isAfter && Trigger.isDelete) {
        AppointmentTriggerHandler.afterDelete(Trigger.old);
    }
}
