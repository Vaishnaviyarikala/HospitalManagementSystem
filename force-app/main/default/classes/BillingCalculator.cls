public class BillingCalculator {

    public static Decimal calculateTotal(
        Decimal procedureAmount,
        Decimal discountPercent,
        Decimal insuranceCoverage
    ) {
        if (procedureAmount == null || procedureAmount < 0) {
            throw new HospitalException('Invalid procedure amount.');
        }

        if (discountPercent == null) {
            discountPercent = 0;
        }

        if (insuranceCoverage == null) {
            insuranceCoverage = 0;
        }

        if (discountPercent < 0 || discountPercent > 100) {
            throw new HospitalException('Discount must be between 0 and 100.');
        }

        if (insuranceCoverage < 0) {
            throw new HospitalException('Insurance coverage cannot be negative.');
        }

        Decimal discountedAmount =
            procedureAmount - (procedureAmount * discountPercent / 100);

        Decimal total = discountedAmount - insuranceCoverage;

        if (total < 0) {
            total = 0;
        }

        return total.setScale(2);
    }
}
