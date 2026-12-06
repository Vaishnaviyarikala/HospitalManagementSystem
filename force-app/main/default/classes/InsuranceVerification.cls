public class InsuranceVerification {

    public static Boolean verifyCoverage(String policyNumber) {

        if (String.isBlank(policyNumber)) {
            throw new HospitalException(
                'Policy number is required.'
            );
        }

        InsuranceService.InsurancePort port =
            new InsuranceService.InsurancePort();

        return port.verifyInsurance(policyNumber);
    }
}
