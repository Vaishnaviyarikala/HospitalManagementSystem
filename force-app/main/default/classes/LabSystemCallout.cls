public class LabSystemCallout {

    public static String getLabResults(Id patientId) {

        if (patientId == null) {
            throw new HospitalException('Patient ID is required.');
        }

        HttpRequest request = new HttpRequest();

        request.setEndpoint(
            'callout:LabSystem_NC/lab/results?patientId=' +
            EncodingUtil.urlEncode(String.valueOf(patientId), 'UTF-8')
        );

        request.setMethod('GET');
        request.setHeader('Content-Type', 'application/json');

        Http http = new Http();
        HttpResponse response = http.send(request);

        if (response.getStatusCode() == 200) {
            return response.getBody();
        }

        throw new HospitalException(
            'Lab API error: ' + response.getStatusCode()
        );
    }
}
