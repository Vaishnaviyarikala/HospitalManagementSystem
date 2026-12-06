@IsTest
private class InsuranceVerificationTest {

    private class InsuranceMock implements WebServiceMock {

        public void doInvoke(
            Object stub,
            Object request,
            Map<String, Object> response,
            String endpoint,
            String soapAction,
            String requestName,
            String responseNamespace,
            String responseName,
            String responseType
        ) {
            InsuranceService.verifyInsuranceResponse_element result =
                new InsuranceService.verifyInsuranceResponse_element();

            result.verified = true;

            response.put('response_x', result);
        }
    }

    @IsTest
    static void testVerifyCoverage() {

        Test.setMock(
            WebServiceMock.class,
            new InsuranceMock()
        );

        Test.startTest();

        Boolean result =
            InsuranceVerification.verifyCoverage('POL12345');

        Test.stopTest();

        System.assertEquals(true, result);
    }

    @IsTest
    static void testBlankPolicyNumber() {

        try {
            InsuranceVerification.verifyCoverage('');

            System.assert(false, 'Expected HospitalException');
        } catch (HospitalException ex) {
            System.assertEquals(
                'Policy number is required.',
                ex.getMessage()
            );
        }
    }
}
