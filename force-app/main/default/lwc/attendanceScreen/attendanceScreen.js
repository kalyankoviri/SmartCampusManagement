import { LightningElement, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getClassSchedules from '@salesforce/apex/CampusPortalController.getClassSchedules';
import getStudentsForSchedule from '@salesforce/apex/CampusPortalController.getStudentsForSchedule';
import recordBulkAttendance from '@salesforce/apex/CampusPortalController.recordBulkAttendance';

const STATUS_OPTIONS = [
    { label: 'Present', value: 'Present' },
    { label: 'Absent', value: 'Absent' },
    { label: 'Late', value: 'Late' },
    { label: 'Half Day', value: 'Half Day' },
    { label: 'Excused', value: 'Excused' }
];

const METHOD_OPTIONS = [
    { label: 'Manual', value: 'Manual' },
    { label: 'QR Code', value: 'QR Code' },
    { label: 'Biometric', value: 'Biometric' },
    { label: 'RFID', value: 'RFID' }
];

export default class AttendanceScreen extends LightningElement {
    @track scheduleOptions = [];
    @track studentRows = [];
    selectedScheduleId;
    attendanceDate = new Date().toISOString().slice(0, 10);
    attendanceMethod = 'Manual';
    isLoading = false;
    isSaving = false;

    statusOptions = STATUS_OPTIONS;
    methodOptions = METHOD_OPTIONS;

    @wire(getClassSchedules)
    wiredSchedules({ data }) {
        if (data) {
            this.scheduleOptions = data.map((s) => ({
                label: s.label,
                value: s.id
            }));
            if (!this.selectedScheduleId && this.scheduleOptions.length > 0) {
                this.selectedScheduleId = this.scheduleOptions[0].value;
                this.isLoading = true;
            }
        }
    }

    @wire(getStudentsForSchedule, { classScheduleId: '$selectedScheduleId' })
    wiredStudents({ data, error }) {
        if (data) {
            this.studentRows = data.map((stu) => ({
                studentId: stu.id,
                studentCode: stu.studentId || 'N/A',
                studentName: stu.name,
                departmentName: stu.departmentName || '',
                status: 'Present',
                remarks: ''
            }));
            this.isLoading = false;
        } else if (error) {
            this.studentRows = [];
            this.isLoading = false;
        }
    }

    get hasStudents() {
        return this.studentRows && this.studentRows.length > 0;
    }

    handleScheduleChange(event) {
        this.selectedScheduleId = event.detail.value;
        this.isLoading = true;
    }

    handleDateChange(event) {
        this.attendanceDate = event.detail.value;
    }

    handleMethodChange(event) {
        this.attendanceMethod = event.detail.value;
    }

    handleRowStatusChange(event) {
        const studentId = event.currentTarget.dataset.id;
        const status = event.detail.value;
        this.studentRows = this.studentRows.map((row) =>
            row.studentId === studentId ? { ...row, status } : row
        );
    }

    handleRowRemarksChange(event) {
        const studentId = event.currentTarget.dataset.id;
        const remarks = event.detail.value;
        this.studentRows = this.studentRows.map((row) =>
            row.studentId === studentId ? { ...row, remarks } : row
        );
    }

    handleMarkAllPresent() {
        this.studentRows = this.studentRows.map((row) => ({
            ...row,
            status: 'Present'
        }));
    }

    handleSubmit() {
        if (!this.selectedScheduleId || !this.attendanceDate) {
            this.showToast('Validation Error', 'Please select a Class Schedule and Attendance Date.', 'error');
            return;
        }
        if (!this.hasStudents) {
            this.showToast('Validation Error', 'No students available to mark attendance.', 'error');
            return;
        }

        const entries = this.studentRows.map((row) => ({
            studentId: row.studentId,
            status: row.status,
            remarks: row.remarks
        }));

        this.isSaving = true;
        this.isLoading = true;
        recordBulkAttendance({
            entries,
            classScheduleId: this.selectedScheduleId,
            attendanceDate: this.attendanceDate,
            attendanceMethod: this.attendanceMethod
        })
            .then((count) => {
                this.showToast(
                    'Attendance Recorded',
                    `Successfully recorded attendance for ${count} student(s).`,
                    'success'
                );
            })
            .catch((error) => {
                this.showToast(
                    'Error Recording Attendance',
                    error?.body?.message || 'Unable to record attendance.',
                    'error'
                );
            })
            .finally(() => {
                this.isSaving = false;
                this.isLoading = false;
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}
