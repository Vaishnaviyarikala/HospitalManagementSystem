@IsTest
private class SendInsuranceClaimAsyncTest {

    private class ClaimCalloutMock implements HttpCalloutMock {

        public HttpResponse respond(HttpRequest request) {

            HttpResponse response = new HttpResponse();

            response.setStatusCode(200);
            response.setBody('{"status":"Claim submitted successfully"}');

            return response;
        }
    }

    @IsTest
    static void testSendClaim() {

        Test.setMock(
            HttpCalloutMock.class,
            new ClaimCalloutMock()
        );

        String claimData =
            '{"claimId":"CLM001","amount":5000}';

        Test.startTest();

        SendInsuranceClaimAsync.sendClaim(claimData);

        Test.stopTest();
    }
}
