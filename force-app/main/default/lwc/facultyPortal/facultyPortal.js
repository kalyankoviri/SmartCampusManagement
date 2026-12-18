import { LightningElement, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getFacultyList from '@salesforce/apex/CampusPortalController.getFacultyList';
import getFacultyPortalData from '@salesforce/apex/CampusPortalController.getFacultyPortalData';

const SUBJECT_COLUMNS = [
    { label: 'Subject', fieldName: 'name' },
    { label: 'Code', fieldName: 'subjectCode' },
    { label: 'Course', fieldName: 'courseName' },
    { label: 'Sem', fieldName: 'semesterNumber', type: 'number' },
    { label: 'Credits', fieldName: 'credits', type: 'number' }
];

const SCHEDULE_COLUMNS = [
    { label: 'Subject', fieldName: 'subjectName' },
    { label: 'Day', fieldName: 'dayOfWeek' },
    { label: 'Date', fieldName: 'classDate', type: 'date' },
    { label: 'Room', fieldName: 'classroom' },
    { label: 'Status', fieldName: 'status' }
];

export default class FacultyPortal extends NavigationMixin(LightningElement) {
    @track facultyOptions = [];
    @track portalData;
    selectedFacultyId;
    isLoading = false;

    subjectColumns = SUBJECT_COLUMNS;
    scheduleColumns = SCHEDULE_COLUMNS;

    @wire(getFacultyList)
    wiredFaculty({ data }) {
        if (data) {
            this.facultyOptions = data.map((f) => ({
                label: `${f.name} (${f.designation || 'Faculty'})`,
                value: f.id
            }));
            if (!this.selectedFacultyId && this.facultyOptions.length > 0) {
                this.selectedFacultyId = this.facultyOptions[0].value;
                this.isLoading = true;
            }
        }
    }

    @wire(getFacultyPortalData, { facultyId: '$selectedFacultyId' })
    wiredPortal({ data, error }) {
        if (data) {
            this.portalData = data;
            this.isLoading = false;
        } else if (error) {
            this.portalData = null;
            this.isLoading = false;
        }
    }

    get hasSubjects() { return this.portalData?.subjects?.length > 0; }
    get hasSchedules() { return this.portalData?.schedules?.length > 0; }

    handleFacultyChange(event) {
        this.selectedFacultyId = event.detail.value;
        this.isLoading = true;
    }

    handleGoAttendance() {
        this.dispatchEvent(
            new CustomEvent('navigateportal', {
                detail: { portal: 'attendance' },
                bubbles: true,
                composed: true
            })
        );
    }

    handleOpenRecord() {
        if (!this.selectedFacultyId) return;
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.selectedFacultyId,
                objectApiName: 'Faculty__c',
                actionName: 'view'
            }
        });
    }
}
