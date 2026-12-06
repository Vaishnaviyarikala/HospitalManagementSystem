import { LightningElement, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

import searchPatients from '@salesforce/apex/PatientSearchController.searchPatients';

import {
    MessageContext,
    publish
} from 'lightning/messageService';

import PATIENT_SELECTED
    from '@salesforce/messageChannel/PatientSelected__c';

export default class PatientSearchBar extends NavigationMixin(LightningElement) {

    searchKey = '';
    patients = [];
    error;
    delayTimeout;

    @wire(MessageContext)
    messageContext;

    handleSearch(event) {
        this.searchKey = event.target.value;
        clearTimeout(this.delayTimeout);

        if (!this.searchKey.trim()) {
            this.patients = [];
            return;
        }

        this.delayTimeout = setTimeout(() => {
            this.findPatients();
        }, 300);
    }

    async findPatients() {
        try {
            this.patients = await searchPatients({
                searchKey: this.searchKey
            });

            this.error = undefined;

            this.dispatchEvent(new CustomEvent('searchresults', {
                detail: this.patients
            }));

        } catch (error) {
            this.error = error.body?.message || 'Search failed';
            this.patients = [];
        }
    }

    handlePatientSelect(event) {
        const patientId = event.currentTarget.dataset.id;

        publish(this.messageContext, PATIENT_SELECTED, {
            patientId: patientId
        });

        this.dispatchEvent(new CustomEvent('patientselected', {
            detail: patientId
        }));
    }

    handleViewPatient(event) {
        const patientId = event.currentTarget.dataset.id;

        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: patientId,
                objectApiName: 'Patient__c',
                actionName: 'view'
            }
        });
    }
}
