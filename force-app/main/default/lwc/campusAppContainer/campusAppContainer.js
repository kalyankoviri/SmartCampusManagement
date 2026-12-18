import { LightningElement } from 'lwc';

const NAV_CONFIG = [
    { id: 'dashboard', label: 'Executive Dashboard', icon: 'utility:home' },
    { id: 'student', label: 'Student Portal', icon: 'utility:user' },
    { id: 'faculty', label: 'Faculty Portal', icon: 'utility:education' },
    { id: 'attendance', label: 'Mark Attendance', icon: 'utility:check' },
    { id: 'finance', label: 'Finance & Fees', icon: 'utility:moneybag' },
    { id: 'placement', label: 'Placements', icon: 'utility:company' }
];

export default class CampusAppContainer extends LightningElement {
    activePortal = 'dashboard';

    get navItems() {
        return NAV_CONFIG.map((item) => ({
            ...item,
            itemClass: item.id === this.activePortal ? 'nav-item active' : 'nav-item'
        }));
    }

    get activeTabLabel() {
        const found = NAV_CONFIG.find((item) => item.id === this.activePortal);
        return found ? found.label : 'Executive Dashboard';
    }

    get isDashboard() { return this.activePortal === 'dashboard'; }
    get isStudent() { return this.activePortal === 'student'; }
    get isFaculty() { return this.activePortal === 'faculty'; }
    get isAttendance() { return this.activePortal === 'attendance'; }
    get isFinance() { return this.activePortal === 'finance'; }
    get isPlacement() { return this.activePortal === 'placement'; }

    handleNavClick(event) {
        const portalId = event.currentTarget.dataset.id;
        if (portalId) {
            this.activePortal = portalId;
        }
    }

    handleNavigatePortal(event) {
        const portalId = event.detail && event.detail.portal;
        if (portalId && NAV_CONFIG.some((item) => item.id === portalId)) {
            this.activePortal = portalId;
        }
    }
}
