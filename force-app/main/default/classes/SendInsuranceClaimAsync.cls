public class SendInsuranceClaimAsync {

    @future(callout=true)
    public static void sendClaim(String claimData) {

        HttpRequest request = new HttpRequest();

        request.setEndpoint(
            'callout:LabSystem_NC/insurance/claims'
        );

        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');
        request.setBody(claimData);

        Http http = new Http();
        HttpResponse response = http.send(request);

        System.debug('Claim Response: ' + response.getBody());
        System.debug('Status Code: ' + response.getStatusCode());
    }
}
