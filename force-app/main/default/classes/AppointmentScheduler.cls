public class AppointmentScheduler {

    public static List<Datetime> getAvailableSlots(
        Id doctorId,
        Date startDate,
        Date endDate
    ) {
        if (doctorId == null || startDate == null ||
            endDate == null || endDate < startDate) {
            throw new HospitalException('Invalid scheduling details.');
        }

        Datetime rangeStart = Datetime.newInstance(
            startDate, Time.newInstance(8, 0, 0, 0)
        );

        Datetime rangeEnd = Datetime.newInstance(
            endDate.addDays(1), Time.newInstance(8, 0, 0, 0)
        );

        Set<Datetime> bookedSlots = new Set<Datetime>();

        for (Appointment__c appointment : [
            SELECT Slot__c
            FROM Appointment__c
            WHERE Doctor__c = :doctorId
            AND Slot__c >= :rangeStart
            AND Slot__c < :rangeEnd
            AND Status__c != 'Cancelled'
        ]) {
            bookedSlots.add(appointment.Slot__c);
        }

        List<Datetime> availableSlots = new List<Datetime>();
        Datetime currentSlot = rangeStart;

        while (currentSlot < rangeEnd) {
            Integer hourValue = currentSlot.hour();

            if (hourValue >= 8 && hourValue < 20 &&
                currentSlot > Datetime.now() &&
                !bookedSlots.contains(currentSlot)) {
                availableSlots.add(currentSlot);
            }

            currentSlot = currentSlot.addHours(1);
        }

        return availableSlots;
    }
}
