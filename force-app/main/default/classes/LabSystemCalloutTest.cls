@IsTest
private class LabSystemCalloutTest {

    private class LabMock implements HttpCalloutMock {

        public HttpResponse respond(HttpRequest request) {

            System.assertEquals('GET', request.getMethod());
            System.assert(request.getEndpoint().contains('patientId='));

            HttpResponse response = new HttpResponse();
            response.setStatusCode(200);
            response.setBody('{"result":"Blood Test Completed"}');

            return response;
        }
    }

    @IsTest
    static void testGetLabResults() {

        Test.setMock(
            HttpCalloutMock.class,
            new LabMock()
        );

        Id patientId = '001000000000001';

        Test.startTest();

        String result = LabSystemCallout.getLabResults(patientId);

        Test.stopTest();

        System.assert(result.contains('Blood Test Completed'));
    }
}
