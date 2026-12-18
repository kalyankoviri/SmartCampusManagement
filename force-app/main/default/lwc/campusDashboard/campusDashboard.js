import { LightningElement, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getDashboardKPIs from '@salesforce/apex/CampusPortalController.getDashboardKPIs';
import getDepartmentStats from '@salesforce/apex/CampusPortalController.getDepartmentStats';
import getPublishedAnnouncements from '@salesforce/apex/CampusPortalController.getPublishedAnnouncements';
import globalSearch from '@salesforce/apex/CampusPortalController.globalSearch';

export default class CampusDashboard extends NavigationMixin(LightningElement) {
    @track kpis = {
        totalStudents: 0,
        activeStudents: 0,
        totalFaculty: 0,
        activeCourses: 0,
        openJobPostings: 0,
        totalApplications: 0,
        totalFeeBilled: 0,
        totalFeeCollected: 0,
        overdueFeeCount: 0,
        averageAttendanceRate: 0,
        unreadNotifications: 0
    };
    @track departmentStats = [];
    @track announcements = [];
    @track searchResults = [];
    searchTerm = '';
    isSearching = false;
    isLoading = true;
    searchTimeout;

    @wire(getDashboardKPIs)
    wiredKpis({ data, error }) {
        if (data) {
            this.kpis = data;
            this.isLoading = false;
        } else if (error) {
            this.isLoading = false;
        }
    }

    @wire(getDepartmentStats)
    wiredDeptStats({ data }) {
        if (data) {
            const maxStudents = Math.max(1, ...data.map((d) => d.studentCount || 0));
            this.departmentStats = data.map((d) => {
                const pct = Math.max(8, Math.round(((d.studentCount || 0) / maxStudents) * 100));
                return {
                    ...d,
                    barStyle: `width: ${pct}%;`
                };
            });
        }
    }

    @wire(getPublishedAnnouncements, { limitCount: 5 })
    wiredAnnouncements({ data }) {
        if (data) {
            this.announcements = data;
        }
    }

    get feeCollectionRate() {
        if (!this.kpis.totalFeeBilled || this.kpis.totalFeeBilled === 0) {
            return 0;
        }
        return Math.round((this.kpis.totalFeeCollected / this.kpis.totalFeeBilled) * 100);
    }

    get hasDepartmentStats() {
        return this.departmentStats && this.departmentStats.length > 0;
    }

    get hasAnnouncements() {
        return this.announcements && this.announcements.length > 0;
    }

    get showSearchResults() {
        return this.searchTerm && this.searchTerm.trim().length >= 2;
    }

    get hasSearchResults() {
        return this.searchResults && this.searchResults.length > 0;
    }

    handleSearchChange(event) {
        this.searchTerm = event.target.value;
        clearTimeout(this.searchTimeout);

        if (!this.searchTerm || this.searchTerm.trim().length < 2) {
            this.searchResults = [];
            this.isSearching = false;
            return;
        }

        this.isSearching = true;
        // eslint-disable-next-line @lwc/lwc/no-async-operation
        this.searchTimeout = setTimeout(() => {
            globalSearch({ searchTerm: this.searchTerm })
                .then((results) => {
                    this.searchResults = results || [];
                })
                .catch(() => {
                    this.searchResults = [];
                })
                .finally(() => {
                    this.isSearching = false;
                });
        }, 300);
    }

    handleResultClick(event) {
        const recordId = event.currentTarget.dataset.id;
        const objectApiName = event.currentTarget.dataset.object;
        this.searchTerm = '';
        this.searchResults = [];

        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId,
                objectApiName,
                actionName: 'view'
            }
        });
    }

    handlePortalNav(event) {
        const portal = event.currentTarget.dataset.portal;
        this.dispatchEvent(
            new CustomEvent('navigateportal', {
                detail: { portal },
                bubbles: true,
                composed: true
            })
        );
    }
}
