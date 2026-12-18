import { LightningElement, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import getAllStudentFees from '@salesforce/apex/CampusPortalController.getAllStudentFees';
import recordFeePayment from '@salesforce/apex/CampusPortalController.recordFeePayment';

const STATUS_OPTIONS = [
    { label: 'All Statuses', value: 'All' },
    { label: 'Overdue', value: 'Overdue' },
    { label: 'Pending', value: 'Pending' },
    { label: 'Partially Paid', value: 'Partially Paid' },
    { label: 'Paid', value: 'Paid' },
    { label: 'Waived', value: 'Waived' }
];

const PAYMENT_METHOD_OPTIONS = [
    { label: 'UPI', value: 'UPI' },
    { label: 'Credit Card', value: 'Credit Card' },
    { label: 'Debit Card', value: 'Debit Card' },
    { label: 'Net Banking', value: 'Net Banking' },
    { label: 'Bank Transfer', value: 'Bank Transfer' },
    { label: 'Cash', value: 'Cash' },
    { label: 'Cheque', value: 'Cheque' }
];

const COLUMNS = [
    { label: 'Fee #', fieldName: 'studentFeeNumber' },
    { label: 'Student', fieldName: 'studentName' },
    { label: 'Term', fieldName: 'academicTermName' },
    { label: 'Total Fee', fieldName: 'totalFee', type: 'currency' },
    { label: 'Paid', fieldName: 'amountPaid', type: 'currency' },
    { label: 'Balance', fieldName: 'balanceAmount', type: 'currency' },
    { label: 'Due Date', fieldName: 'dueDate', type: 'date' },
    { label: 'Status', fieldName: 'paymentStatus' },
    {
        type: 'button',
        typeAttributes: {
            label: 'Pay',
            name: 'record_payment',
            variant: 'brand-outline'
        }
    }
];

export default class FinancePortal extends LightningElement {
    @track fees = [];
    statusFilter = 'All';
    isLoading = true;
    isSaving = false;
    showPaymentModal = false;
    selectedFee = {};
    paymentAmount = 0;
    paymentMethod = 'UPI';
    referenceNumber = '';
    wiredFeesResult;

    statusOptions = STATUS_OPTIONS;
    paymentMethodOptions = PAYMENT_METHOD_OPTIONS;
    columns = COLUMNS;

    @wire(getAllStudentFees, { statusFilter: '$statusFilter' })
    wiredFees(result) {
        this.wiredFeesResult = result;
        if (result.data) {
            this.fees = result.data;
            this.isLoading = false;
        } else if (result.error) {
            this.fees = [];
            this.isLoading = false;
        }
    }

    get hasFees() { return this.fees && this.fees.length > 0; }
    get overdueButtonVariant() { return this.statusFilter === 'Overdue' ? 'brand' : 'neutral'; }

    get totalBilled() {
        return this.fees.reduce((sum, f) => sum + (f.totalFee || 0), 0);
    }

    get totalPaid() {
        return this.fees.reduce((sum, f) => sum + (f.amountPaid || 0), 0);
    }

    get totalBalance() {
        return this.fees.reduce((sum, f) => sum + (f.balanceAmount || 0), 0);
    }

    handleFilterChange(event) {
        this.statusFilter = event.detail.value;
        this.isLoading = true;
    }

    handleOverdueToggle() {
        this.statusFilter = this.statusFilter === 'Overdue' ? 'All' : 'Overdue';
        this.isLoading = true;
    }

    handleRowAction(event) {
        if (event.detail.action.name === 'record_payment') {
            this.selectedFee = event.detail.row;
            this.paymentAmount = this.selectedFee.balanceAmount > 0 ? this.selectedFee.balanceAmount : 1000;
            this.referenceNumber = '';
            this.showPaymentModal = true;
        }
    }

    handleAmountChange(event) { this.paymentAmount = Number(event.detail.value); }
    handleMethodChange(event) { this.paymentMethod = event.detail.value; }
    handleReferenceChange(event) { this.referenceNumber = event.detail.value; }
    handleCloseModal() { this.showPaymentModal = false; }

    handleConfirmPayment() {
        if (!this.paymentAmount || this.paymentAmount <= 0) {
            this.showToast('Validation Error', 'Payment amount must be greater than zero.', 'error');
            return;
        }
        this.isSaving = true;
        recordFeePayment({
            studentFeeId: this.selectedFee.id,
            studentId: this.selectedFee.studentId,
            amount: this.paymentAmount,
            paymentMethod: this.paymentMethod,
            referenceNumber: this.referenceNumber
        })
            .then(() => {
                this.showToast('Payment Recorded', 'Fee payment recorded successfully.', 'success');
                this.showPaymentModal = false;
                return refreshApex(this.wiredFeesResult);
            })
            .catch((error) => {
                this.showToast('Error', error?.body?.message || 'Unable to record payment.', 'error');
            })
            .finally(() => {
                this.isSaving = false;
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}
