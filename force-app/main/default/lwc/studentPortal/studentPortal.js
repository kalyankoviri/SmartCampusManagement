import { LightningElement, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import getStudents from '@salesforce/apex/CampusPortalController.getStudents';
import getStudentPortalData from '@salesforce/apex/CampusPortalController.getStudentPortalData';
import markNotificationRead from '@salesforce/apex/CampusPortalController.markNotificationRead';

const ENROLLMENT_COLUMNS = [
    { label: 'Enrollment #', fieldName: 'name' },
    { label: 'Course', fieldName: 'courseName' },
    { label: 'Academic Term', fieldName: 'termName' },
    { label: 'Status', fieldName: 'status' },
    { label: 'Date', fieldName: 'enrollmentDate', type: 'date' },
    { label: 'Total Fee', fieldName: 'totalFee', type: 'currency' }
];

const ATTENDANCE_COLUMNS = [
    { label: 'Date', fieldName: 'attendanceDate', type: 'date' },
    { label: 'Class Schedule', fieldName: 'classScheduleName' },
    { label: 'Faculty', fieldName: 'facultyName' },
    { label: 'Status', fieldName: 'attendanceStatus' },
    { label: 'Method', fieldName: 'attendanceMethod' }
];

const RESULT_COLUMNS = [
    { label: 'Examination', fieldName: 'examinationName' },
    { label: 'Marks', fieldName: 'marksObtained', type: 'number' },
    { label: 'Max Marks', fieldName: 'maximumMarks', type: 'number' },
    { label: 'Percentage', fieldName: 'percentage', type: 'number' },
    { label: 'Grade', fieldName: 'grade' },
    { label: 'Status', fieldName: 'resultStatus' }
];

const FEE_COLUMNS = [
    { label: 'Fee #', fieldName: 'studentFeeNumber' },
    { label: 'Term', fieldName: 'academicTermName' },
    { label: 'Total Fee', fieldName: 'totalFee', type: 'currency' },
    { label: 'Paid', fieldName: 'amountPaid', type: 'currency' },
    { label: 'Balance', fieldName: 'balanceAmount', type: 'currency' },
    { label: 'Due Date', fieldName: 'dueDate', type: 'date' },
    { label: 'Status', fieldName: 'paymentStatus' }
];

export default class StudentPortal extends LightningElement {
    @track studentOptions = [];
    @track portalData;
    selectedStudentId;
    isLoading = false;
    wiredPortalResult;

    enrollmentColumns = ENROLLMENT_COLUMNS;
    attendanceColumns = ATTENDANCE_COLUMNS;
    resultColumns = RESULT_COLUMNS;
    feeColumns = FEE_COLUMNS;

    @wire(getStudents, { departmentId: null, limitCount: 100 })
    wiredStudents({ data }) {
        if (data) {
            this.studentOptions = data.map((s) => ({
                label: `${s.name} (${s.studentId || 'N/A'})`,
                value: s.id
            }));
            if (!this.selectedStudentId && this.studentOptions.length > 0) {
                this.selectedStudentId = this.studentOptions[0].value;
                this.isLoading = true;
            }
        }
    }

    @wire(getStudentPortalData, { studentId: '$selectedStudentId' })
    wiredPortal(result) {
        this.wiredPortalResult = result;
        if (result.data) {
            this.portalData = result.data;
            this.isLoading = false;
        } else if (result.error) {
            this.portalData = null;
            this.isLoading = false;
        }
    }

    get hasEnrollments() { return this.portalData?.enrollments?.length > 0; }
    get hasAttendance() { return this.portalData?.attendanceRecords?.length > 0; }
    get hasResults() { return this.portalData?.examResults?.length > 0; }
    get hasFees() { return this.portalData?.fees?.length > 0; }
    get hasNotifications() { return this.portalData?.notifications?.length > 0; }

    handleStudentChange(event) {
        this.selectedStudentId = event.detail.value;
        this.isLoading = true;
    }

    handleMarkRead(event) {
        const notificationId = event.currentTarget.dataset.id;
        markNotificationRead({ notificationId })
            .then(() => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Notification Updated',
                        message: 'Marked notification as read.',
                        variant: 'success'
                    })
                );
                return refreshApex(this.wiredPortalResult);
            })
            .catch((error) => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: error?.body?.message || 'Unable to update notification.',
                        variant: 'error'
                    })
                );
            });
    }
}
