import { LightningElement, wire } from 'lwc';
import { createRecord, getRecord } from 'lightning/uiRecordApi';
import { NavigationMixin } from 'lightning/navigation';

import {
    MessageContext,
    subscribe,
    unsubscribe,
    publish,
    APPLICATION_SCOPE
} from 'lightning/messageService';

import PATIENT_SELECTED
    from '@salesforce/messageChannel/PatientSelected__c';

import APPOINTMENT_REFRESH
    from '@salesforce/messageChannel/AppointmentRefresh__c';

import APPOINTMENT_OBJECT from '@salesforce/schema/Appointment__c';
import PATIENT_FIELD from '@salesforce/schema/Appointment__c.Patient__c';
import DOCTOR_FIELD from '@salesforce/schema/Appointment__c.Doctor__c';
import SLOT_FIELD from '@salesforce/schema/Appointment__c.Slot__c';
import STATUS_FIELD from '@salesforce/schema/Appointment__c.Status__c';
import APPOINTMENT_TYPE_FIELD from '@salesforce/schema/Appointment__c.Appointment_Type__c';
import SPECIALIST_REQUIRED_FIELD from '@salesforce/schema/Appointment__c.Specialist_Required__c';

import DOCTOR_NAME from '@salesforce/schema/Doctor__c.Name';
import DOCTOR_AVAILABILITY from '@salesforce/schema/Doctor__c.Availability__c';

export default class AppointmentForm extends NavigationMixin(LightningElement) {

    patientId;
    doctorId;
    doctorName = '';
    doctorAvailability = '';

    appointmentDate = '';
    appointmentTime = '';
    appointmentType = 'General Consultation';
    specialty = '';

    message = '';
    subscription = null;

    appointmentTypeOptions = [
        { label: 'General Consultation', value: 'General Consultation' },
        { label: 'Specialist Consultation', value: 'Specialist Consultation' },
        { label: 'Emergency', value: 'Emergency' }
    ];

    specialtyOptions = [
        { label: 'Cardiology', value: 'Cardiology' },
        { label: 'Neurology', value: 'Neurology' },
        { label: 'Orthopedics', value: 'Orthopedics' },
        { label: 'Pediatrics', value: 'Pediatrics' }
    ];

    @wire(MessageContext)
    messageContext;

    @wire(getRecord, {
        recordId: '$doctorId',
        fields: [DOCTOR_NAME, DOCTOR_AVAILABILITY]
    })
    wiredDoctor({ data, error }) {
        if (data) {
            this.doctorName = data.fields.Name.value;
            this.doctorAvailability =
                data.fields.Availability__c.value;
        } else if (error) {
            this.doctorName = '';
            this.doctorAvailability = '';
            console.error('Doctor error:', error);
        }
    }

    renderedCallback() {
        if (!this.subscription && this.messageContext) {
            this.subscription = subscribe(
                this.messageContext,
                PATIENT_SELECTED,
                (message) => {
                    this.patientId = message.patientId;
                },
                { scope: APPLICATION_SCOPE }
            );
        }
    }

    disconnectedCallback() {
        if (this.subscription) {
            unsubscribe(this.subscription);
            this.subscription = null;
        }
    }

    handleDoctorChange(event) {
        this.doctorId = event.detail.recordId;
        this.message = '';
    }

    handleDate(event) {
        this.appointmentDate = event.target.value;
        this.message = '';
    }

    handleTime(event) {
        this.appointmentTime = event.target.value;
        this.message = '';
    }

    handleType(event) {
        this.appointmentType = event.detail.value;
        this.specialty = '';
        this.message = '';
    }

    handleSpecialty(event) {
        this.specialty = event.detail.value;
        this.message = '';
    }

    get isSpecialist() {
        return this.appointmentType === 'Specialist Consultation';
    }

    async handleSubmit() {

        if (!this.patientId) {
            this.message = 'Please select a patient.';
            return;
        }

        if (!this.doctorId) {
            this.message = 'Please select a doctor.';
            return;
        }

        if (!this.appointmentDate || !this.appointmentTime) {
            this.message = 'Please select appointment date and time.';
            return;
        }

        if (this.isSpecialist && !this.specialty) {
            this.message = 'Please select a specialty.';
            return;
        }

        if (this.doctorAvailability === 'On Leave') {
            this.message = 'Doctor is currently on leave.';
            return;
        }

        try {
            this.message = 'Saving appointment...';

            // Convert selected local date and time to UTC ISO format
           const dateParts = this.appointmentDate.split('-');
const timeParts = this.appointmentTime.split(':');

const year = Number(dateParts[0]);
const month = Number(dateParts[1]);
const day = Number(dateParts[2]);

const hour = Number(timeParts[0]);
const minute = Number(timeParts[1]);

const dateTime = new Date(
    year,
    month - 1,
    day,
    hour,
    minute,
    0
);

if (isNaN(dateTime.getTime())) {
    this.message = 'Invalid appointment date or time.';
    return;
}

if (
    !this.appointmentDate ||
    !this.appointmentTime ||
    isNaN(dateTime.getTime())
) {
    this.message = 'Please enter a valid appointment date and time.';
    return;
}
            const fields = {};

            fields[PATIENT_FIELD.fieldApiName] = this.patientId;
            fields[DOCTOR_FIELD.fieldApiName] = this.doctorId;
            fields[SLOT_FIELD.fieldApiName] = dateTime.toISOString();
            fields[STATUS_FIELD.fieldApiName] = 'Requested';
            fields[APPOINTMENT_TYPE_FIELD.fieldApiName] =
                this.appointmentType;
            fields[SPECIALIST_REQUIRED_FIELD.fieldApiName] =
                this.isSpecialist ? 'Yes' : 'No';

            const result = await createRecord({
                apiName: APPOINTMENT_OBJECT.objectApiName,
                fields
            });

            this.message = 'Appointment created successfully!';

            // Refresh dashboard through Lightning Message Service
            publish(this.messageContext, APPOINTMENT_REFRESH, {
                refresh: true
            });

            // Send custom event to parent component
this.dispatchEvent(
    new CustomEvent('appointmentcreated', {
        detail: result.id
    })
);

            // Open the created appointment
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: result.id,
                    objectApiName: 'Appointment__c',
                    actionName: 'view'
                }
            });

        } catch (error) {

            console.error('Booking error:', error);
            console.error('Error body:', error.body);

            let errorMessage =
                error.body?.message || error.message || 'Unknown error';

            if (error.body?.output?.errors?.length) {
                errorMessage += ' | ' +
                    error.body.output.errors
                        .map(e => e.message)
                        .join(' | ');
            }

            if (error.body?.output?.fieldErrors) {
                errorMessage += ' | ' +
                    JSON.stringify(error.body.output.fieldErrors);
            }

            this.message = 'Booking failed: ' + errorMessage;
        }
    }
}
