import { LightningElement, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

import {
    MessageContext,
    subscribe,
    unsubscribe,
    APPLICATION_SCOPE
} from 'lightning/messageService';

import APPOINTMENT_REFRESH from '@salesforce/messageChannel/AppointmentRefresh__c';

import getTotalAppointments from '@salesforce/apex/HospitalDashboardController.getTotalAppointments';
import getDepartmentSummary from '@salesforce/apex/HospitalDashboardController.getDepartmentSummary';
import getTodayAppointmentsCount from '@salesforce/apex/HospitalDashboardController.getTodayAppointmentsCount';
import getTodayCompletedAppointments from '@salesforce/apex/HospitalDashboardController.getTodayCompletedAppointments';
import getTodayPendingAppointments from '@salesforce/apex/HospitalDashboardController.getTodayPendingAppointments';

import { refreshApex } from '@salesforce/apex';

export default class HospitalDashboard extends NavigationMixin(LightningElement) {

    totalPatients = 150;
    totalDoctors = 25;
    totalAppointments = 0;
    totalRevenue = 250000;

    todayAppointments = 0;
    todayCompleted = 0;
    todayPending = 0;

    departmentSummary = [];

    doctorId = '';
    selectedDate = new Date().toISOString().slice(0, 10);

    isFlowVisible = false;

    subscription = null;
    wiredAppointmentResult;

    connectedCallback() {
        this.loadTodayStatistics();
    }

    @wire(MessageContext)
    wiredMessageContext(context) {
        if (context && !this.subscription) {
            this.subscription = subscribe(
                context,
                APPOINTMENT_REFRESH,
                () => {
                    this.refreshDashboard();
                },
                { scope: APPLICATION_SCOPE }
            );
        }
    }

    @wire(getTotalAppointments)
    wiredTotalAppointments(result) {
        this.wiredAppointmentResult = result;

        if (result.data !== undefined) {
            this.totalAppointments = result.data;
        } else if (result.error) {
            console.error('Appointment error:', result.error);
        }
    }

    @wire(getDepartmentSummary)
    wiredDepartments({ data, error }) {
        if (data) {
            this.departmentSummary = data;
        } else if (error) {
            console.error('Department error:', error);
        }
    }

    async loadTodayStatistics() {
        try {
            const results = await Promise.all([
                getTodayAppointmentsCount(),
                getTodayCompletedAppointments(),
                getTodayPendingAppointments()
            ]);

            this.todayAppointments = results[0];
            this.todayCompleted = results[1];
            this.todayPending = results[2];

        } catch (error) {
            console.error('Today statistics error:', error);
        }
    }

    async refreshDashboard() {
        if (this.wiredAppointmentResult) {
            await refreshApex(this.wiredAppointmentResult);
        }

        await this.loadTodayStatistics();
    }

    disconnectedCallback() {
        if (this.subscription) {
            unsubscribe(this.subscription);
            this.subscription = null;
        }
    }

    handleDoctorChange(event) {
        this.doctorId = event.detail.recordId;
    }

    handleDateChange(event) {
        this.selectedDate = event.target.value;
    }

    handleAppointmentSelected(event) {
        console.log('Selected Appointment:', event.detail);
    }

    handleRegisterPatient() {
        this.isFlowVisible = true;
    }

    handleFlowStatusChange(event) {
        if (event.detail.status === 'FINISHED') {
            this.isFlowVisible = false;
        }
    }

    // Child-to-parent communication
    handleAppointmentCreated(event) {
        const appointmentId = event.detail;

        console.log('New Appointment Created:', appointmentId);

        this.refreshDashboard();
    }

    // Navigate to Patient Registration Flow
   handleOpenRegistrationFlow() {
    this[NavigationMixin.Navigate]({
        type: 'standard__flow',
        attributes: {
            devName: 'New_Patient_Registration'
        }
    });
}
}
