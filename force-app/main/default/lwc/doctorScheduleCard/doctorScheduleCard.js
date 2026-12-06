import { LightningElement, api, wire } from 'lwc';
import getAppointmentsByDoctor
    from '@salesforce/apex/DoctorScheduleController.getAppointmentsByDoctor';

export default class DoctorScheduleCard extends LightningElement {

    @api doctorId;
    @api selectedDate;

    appointments = [];
    error;

    @wire(getAppointmentsByDoctor, {
        doctorId: '$doctorId',
        selectedDate: '$selectedDate'
    })
    wiredAppointments({ data, error }) {
        if (data) {
            this.appointments = data;
            this.error = undefined;
        } else if (error) {
            this.error = error.body?.message || 'Unable to load appointments';
            this.appointments = [];
        }
    }

    handleSelect(event) {
        const appointmentId = event.currentTarget.dataset.id;

        this.dispatchEvent(
            new CustomEvent('appointmentselected', {
                detail: appointmentId
            })
        );
    }
}
