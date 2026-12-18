import { LightningElement, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import getStudents from '@salesforce/apex/CampusPortalController.getStudents';
import getPlacementPortalData from '@salesforce/apex/CampusPortalController.getPlacementPortalData';
import checkJobEligibility from '@salesforce/apex/CampusPortalController.checkJobEligibility';
import submitJobApplication from '@salesforce/apex/CampusPortalController.submitJobApplication';

const JOB_COLUMNS = [
    { label: 'Role', fieldName: 'jobTitle' },
    { label: 'Company', fieldName: 'companyName' },
    { label: 'Type', fieldName: 'jobType' },
    { label: 'Vacancies', fieldName: 'vacancies', type: 'number' },
    { label: 'Deadline', fieldName: 'applicationDeadline', type: 'date' },
    {
        type: 'button',
        typeAttributes: {
            label: 'Check / Apply',
            name: 'apply_job',
            variant: 'brand-outline'
        }
    }
];

const APPLICATION_COLUMNS = [
    { label: 'Application #', fieldName: 'applicationNumber' },
    { label: 'Student', fieldName: 'studentName' },
    { label: 'Role', fieldName: 'jobTitle' },
    { label: 'Company', fieldName: 'companyName' },
    { label: 'Status', fieldName: 'applicationStatus' },
    { label: 'CGPA', fieldName: 'cgpa', type: 'number' },
    { label: 'Applied Date', fieldName: 'applicationDate', type: 'date' }
];

const INTERVIEW_COLUMNS = [
    { label: 'Interview', fieldName: 'name' },
    { label: 'Student', fieldName: 'studentName' },
    { label: 'Role', fieldName: 'jobTitle' },
    { label: 'Round', fieldName: 'interviewRound' },
    { label: 'Mode', fieldName: 'interviewMode' },
    { label: 'Date', fieldName: 'interviewDate', type: 'date' },
    { label: 'Status', fieldName: 'interviewStatus' },
    { label: 'Result', fieldName: 'result' }
];

export default class PlacementPortal extends LightningElement {
    @track studentOptions = [{ label: 'All Students', value: '' }];
    @track applyStudentOptions = [];
    @track portalData = { openJobs: [], applications: [], interviews: [] };
    selectedStudentId = '';
    isLoading = true;
    isSaving = false;
    showApplyModal = false;
    selectedJob = {};
    applyStudentId = '';
    cgpa = 8.0;
    graduationYear = new Date().getFullYear();
    resumeUrl = '';
    eligibilityMessage = '';
    isEligible = false;
    wiredPlacementResult;

    jobColumns = JOB_COLUMNS;
    applicationColumns = APPLICATION_COLUMNS;
    interviewColumns = INTERVIEW_COLUMNS;

    @wire(getStudents, { departmentId: null, limitCount: 100 })
    wiredStudents({ data }) {
        if (data) {
            const mapped = data.map((s) => ({
                label: `${s.name} (${s.studentId || 'N/A'})`,
                value: s.id
            }));
            this.studentOptions = [{ label: 'All Students', value: '' }, ...mapped];
            this.applyStudentOptions = mapped;
            if (!this.applyStudentId && mapped.length > 0) {
                this.applyStudentId = mapped[0].value;
            }
        }
    }

    @wire(getPlacementPortalData, { studentId: '$effectiveStudentId' })
    wiredPlacement(result) {
        this.wiredPlacementResult = result;
        if (result.data) {
            this.portalData = result.data;
            this.isLoading = false;
        } else if (result.error) {
            this.isLoading = false;
        }
    }

    get effectiveStudentId() {
        return this.selectedStudentId ? this.selectedStudentId : null;
    }

    get hasJobs() { return this.portalData?.openJobs?.length > 0; }
    get hasApplications() { return this.portalData?.applications?.length > 0; }
    get hasInterviews() { return this.portalData?.interviews?.length > 0; }

    get eligibilityBoxClass() {
        return this.isEligible
            ? 'slds-box slds-box_x-small eligibility-pass slds-m-top_small'
            : 'slds-box slds-box_x-small eligibility-fail slds-m-top_small';
    }

    handleStudentFilterChange(event) {
        this.selectedStudentId = event.detail.value;
        this.isLoading = true;
    }

    handleJobAction(event) {
        if (event.detail.action.name === 'apply_job') {
            this.selectedJob = event.detail.row;
            this.eligibilityMessage = '';
            this.isEligible = false;
            this.showApplyModal = true;
        }
    }

    handleApplyStudentChange(event) { this.applyStudentId = event.detail.value; }
    handleCgpaChange(event) { this.cgpa = Number(event.detail.value); }
    handleGradYearChange(event) { this.graduationYear = Number(event.detail.value); }
    handleResumeChange(event) { this.resumeUrl = event.detail.value; }
    handleCloseModal() { this.showApplyModal = false; }

    handleCheckEligibility() {
        checkJobEligibility({
            jobPostingId: this.selectedJob.jobPostingId || this.selectedJob.id,
            cgpa: this.cgpa,
            graduationYear: this.graduationYear
        })
            .then((eligible) => {
                this.isEligible = eligible;
                this.eligibilityMessage = eligible
                    ? 'Eligible: Student meets CGPA, graduation year, and deadline criteria.'
                    : 'Not Eligible: Student does not meet minimum criteria for this posting.';
            })
            .catch((error) => {
                this.showToast('Error', error?.body?.message || 'Unable to check eligibility.', 'error');
            });
    }

    handleSubmitApplication() {
        if (!this.applyStudentId) {
            this.showToast('Validation Error', 'Please select a student.', 'error');
            return;
        }
        this.isSaving = true;
        submitJobApplication({
            studentId: this.applyStudentId,
            jobPostingId: this.selectedJob.jobPostingId || this.selectedJob.id,
            cgpa: this.cgpa,
            graduationYear: this.graduationYear,
            resumeUrl: this.resumeUrl
        })
            .then(() => {
                this.showToast('Application Submitted', 'Job application submitted successfully.', 'success');
                this.showApplyModal = false;
                return refreshApex(this.wiredPlacementResult);
            })
            .catch((error) => {
                this.showToast('Error', error?.body?.message || 'Unable to submit application.', 'error');
            })
            .finally(() => {
                this.isSaving = false;
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}
