@IsTest
private class BillingCalculatorTest {

    @IsTest
    static void testCalculateTotal() {
        Decimal result = BillingCalculator.calculateTotal(
            10000, 10, 2000
        );
        System.assertEquals(7000.00, result);
    }

    @IsTest
    static void testNullDiscountAndInsurance() {
        Decimal result = BillingCalculator.calculateTotal(
            5000, null, null
        );
        System.assertEquals(5000.00, result);
    }

    @IsTest
    static void testZeroTotal() {
        Decimal result = BillingCalculator.calculateTotal(
            1000, 50, 1000
        );
        System.assertEquals(0.00, result);
    }

    @IsTest
    static void testFullDiscount() {
        Decimal result = BillingCalculator.calculateTotal(
            1000, 100, 0
        );
        System.assertEquals(0.00, result);
    }

    @IsTest
    static void testNullProcedureAmount() {
        try {
            BillingCalculator.calculateTotal(null, 10, 0);
            System.assert(false);
        } catch (HospitalException ex) {
            System.assertEquals('Invalid procedure amount.', ex.getMessage());
        }
    }

    @IsTest
    static void testNegativeProcedureAmount() {
        try {
            BillingCalculator.calculateTotal(-100, 10, 0);
            System.assert(false);
        } catch (HospitalException ex) {
            System.assertEquals('Invalid procedure amount.', ex.getMessage());
        }
    }

    @IsTest
    static void testInvalidDiscount() {
        try {
            BillingCalculator.calculateTotal(10000, 150, 1000);
            System.assert(false);
        } catch (HospitalException ex) {
            System.assertEquals(
                'Discount must be between 0 and 100.',
                ex.getMessage()
            );
        }
    }

    @IsTest
    static void testNegativeDiscount() {
        try {
            BillingCalculator.calculateTotal(1000, -10, 0);
            System.assert(false);
        } catch (HospitalException ex) {
            System.assertEquals(
                'Discount must be between 0 and 100.',
                ex.getMessage()
            );
        }
    }

    @IsTest
    static void testNegativeInsurance() {
        try {
            BillingCalculator.calculateTotal(1000, 10, -100);
            System.assert(false);
        } catch (HospitalException ex) {
            System.assertEquals(
                'Insurance coverage cannot be negative.',
                ex.getMessage()
            );
        }
    }
}
