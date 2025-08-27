import { LightningElement, track } from 'lwc';
// ---- Labels for i18n ----
import LABEL_HERO_PREMIUM from '@salesforce/label/c.Hero_Premium_Title';
import LABEL_SELECT_PREMIUM_PACKAGE from '@salesforce/label/c.Select_Premium_Package';
import LABEL_INCLUDED_SERVICES from '@salesforce/label/c.Included_Services';
import LABEL_SAVE from '@salesforce/label/c.Save_Label';
import LABEL_FEATURED from '@salesforce/label/c.Featured_Label';
import LABEL_SELECT_SERVICES from '@salesforce/label/c.Select_Services_Title';
import LABEL_BACK from '@salesforce/label/c.Back_Label';
import LABEL_NEXT from '@salesforce/label/c.Next_Label';
import LABEL_CONTINUE from '@salesforce/label/c.Continue_Label';
import LABEL_NOT_INTERESTED from '@salesforce/label/c.Not_Interested_Label';
import LABEL_SELECT_PLACEMENTS_REVIEW from '@salesforce/label/c.Select_Placements_Review_Title';
import LABEL_SELECTED_PACKAGE from '@salesforce/label/c.Selected_Package';
import LABEL_PACKAGE_SUMMARY_PRICING from '@salesforce/label/c.Package_Summary_Pricing';
import LABEL_TOTAL_PER_HOUR from '@salesforce/label/c.Total_Per_Hour';
import LABEL_PREMIUM_SERVICES from '@salesforce/label/c.Premium_Services';
import LABEL_BACK_TO_SELECTION from '@salesforce/label/c.Back_To_Selection_Label';
import LABEL_CONFIRM_PLACE_ORDER from '@salesforce/label/c.Confirm_Place_Order_Label';
import LABEL_THANK_YOU from '@salesforce/label/c.Thank_You';
import LABEL_SUCCESS_REGISTERED from '@salesforce/label/c.Success_Message_Registered';
import LABEL_TOTAL_SELECTED_PER_HOUR from '@salesforce/label/c.Total_Selected_Per_Hour';
import LABEL_COL_NAME from '@salesforce/label/c.Column_Name';
import LABEL_COL_DESCRIPTION from '@salesforce/label/c.Column_Description';
import LABEL_COL_PRICE from '@salesforce/label/c.Column_Price';
import getInitData from '@salesforce/apex/UpsellingController.getInitData';
import saveSelections from '@salesforce/apex/UpsellingController.saveSelections';

export default class UpsellingWizard extends LightningElement {
    // Enums/constants
    static Steps = Object.freeze({
        BUNDLES: 'bundles',
        SERVICES: 'services',
        PLACEMENTS: 'placements',
        RECEIPT: 'receipt',
        DONE: 'done'
    });
    static ServiceTypes = Object.freeze({
        PAYMENT_TERM: 'Payment Term'
    });
    @track loading = true;
    @track init = { placements: [], bundles: [], services: [], bundleServices: [], discountServiceId: null };

    // selections
    @track selectedPlacementIds = [];
    @track selectedBundleId = null;
    @track notInterested = false;
    @track selectedPaymentTermId = null;
    @track selectedOtherServiceIds = [];

    @track step = UpsellingWizard.Steps.BUNDLES; // bundles -> services (if custom) -> placements -> receipt -> done
    @track toast = { variant: 'info', message: '' };
    @track saving = false;
    @track showToast = false;
    @track validationErrors = {};
    @track transitioning = false;

    // Expose labels to template
    label = {
        HERO_PREMIUM: LABEL_HERO_PREMIUM,
        SELECT_PREMIUM_PACKAGE: LABEL_SELECT_PREMIUM_PACKAGE,
        INCLUDED_SERVICES: LABEL_INCLUDED_SERVICES,
        SAVE: LABEL_SAVE,
        FEATURED: LABEL_FEATURED,
        SELECT_SERVICES: LABEL_SELECT_SERVICES,
        BACK: LABEL_BACK,
        NEXT: LABEL_NEXT,
        CONTINUE: LABEL_CONTINUE,
        NOT_INTERESTED: LABEL_NOT_INTERESTED,
        SELECT_PLACEMENTS_REVIEW: LABEL_SELECT_PLACEMENTS_REVIEW,
        SELECTED_PACKAGE: LABEL_SELECTED_PACKAGE,
        PACKAGE_SUMMARY_PRICING: LABEL_PACKAGE_SUMMARY_PRICING,
        TOTAL_PER_HOUR: LABEL_TOTAL_PER_HOUR,
        PREMIUM_SERVICES: LABEL_PREMIUM_SERVICES,
        BACK_TO_SELECTION: LABEL_BACK_TO_SELECTION,
        CONFIRM_PLACE_ORDER: LABEL_CONFIRM_PLACE_ORDER,
        THANK_YOU: LABEL_THANK_YOU,
        SUCCESS_REGISTERED: LABEL_SUCCESS_REGISTERED,
        TOTAL_SELECTED_PER_HOUR: LABEL_TOTAL_SELECTED_PER_HOUR
    };
    @track transitioning = false;

    connectedCallback() {
        this.load();
    }

    async load() {
        this.loading = true;
        try {
            this.init = await getInitData();
            
            // Validate data structure
            if (!this.init) {
                this.showErrorToast('No data received from server');
                return;
            }
            
            // auto-select single placement case (parity with flow)
            if (this.init.placements && this.init.placements.length === 1) {
                this.selectedPlacementIds = [this.init.placements[0].Id];
            }
            
        } catch (e) {
            // eslint-disable-next-line no-console
            console.error('Error loading data:', e);
            this.showErrorToast('Error loading data: ' + e.message);
        } finally {
            this.loading = false;
        }
    }

    // ---------- Getters ----------
    get placementColumns() {
        return [
            { label: 'Display name', fieldName: 'Display_name__c', wrapText: true, type: 'text' },
            { label: 'Professional name', fieldName: 'Professional_name__c', wrapText: true, type: 'text' }
        ];
    }

    get serviceColumns() {
        return [
            { label: LABEL_COL_NAME, fieldName: 'Name', type: 'text', wrapText: true },
            { label: LABEL_COL_DESCRIPTION, fieldName: 'cleanDescription', type: 'text', wrapText: true },
            { label: LABEL_COL_PRICE, fieldName: 'priceFormatted', type: 'text' }
        ];
    }

    get bundlesAsOptions() {
        return (this.init.bundles || []).map(b => ({
            label: b.Description__c,
            value: b.Id
        }));
    }

    get paymentTermOptions() {
        return (this.init.services || [])
            .filter(s => s.Type__c === UpsellingWizard.ServiceTypes.PAYMENT_TERM)
            .map(s => ({ label: `${s.Name} - ${this.formatCurrency(s.Price__c)} p/u`, value: s.Id }));
    }

    get otherServiceOptions() {
        return (this.init.services || [])
            .filter(s => s.Type__c !== UpsellingWizard.ServiceTypes.PAYMENT_TERM)
            .map(s => ({ label: `${s.Name} - ${this.formatCurrency(s.Price__c)} p/u`, value: s.Id }));
    }

    get selectedBundle() {
        const bundle = (this.init.bundles || []).find(b => b.Id === this.selectedBundleId);
        if (bundle) {
            return {
                ...bundle,
                cleanDescription: this.stripHtml(bundle.Description__c || ''),
                priceFormatted: this.formatCurrency(bundle.Discount__c || 0)
            };
        }
        return null;
    }

    get isMakeYourOwn() {
        const b = this.selectedBundle;
        return b ? b.Is_make_your_own_choice_bundle__c : false;
    }

    get selectedServicesForReview() {
        const idToService = new Map((this.init.services || []).map(s => [s.Id, s]));

        let ids = [];
        if (this.isMakeYourOwn) {
            if (this.selectedPaymentTermId) ids.push(this.selectedPaymentTermId);
            ids = ids.concat(this.selectedOtherServiceIds || []);
        } else if (this.selectedBundleId) {
            const byBundle = (this.init.bundleServices || []).filter(bs => bs.Premium_bundle__c === this.selectedBundleId);
            ids = byBundle.map(x => x.Premium_service__c);
        }

        const rows = [];
        let total = 0;
        ids.forEach(id => {
            const s = idToService.get(id);
            if (s) {
                rows.push({ 
                    Id: s.Id, 
                    Name: s.Name, 
                    cleanDescription: this.stripHtml(s.Description__c || ''), 
                    Price__c: s.Price__c, 
                    priceFormatted: `${this.formatCurrency(s.Price__c)}` 
                });
                total += s.Price__c || 0;
            }
        });

        // Apply bundle discount visually if applicable
        if (!this.isMakeYourOwn && this.selectedBundle && this.selectedBundle.Discount__c) {
            rows.push({ 
                Id: 'discount', 
                Name: 'Discount', 
                cleanDescription: '', 
                Price__c: -this.selectedBundle.Discount__c, 
                priceFormatted: `- ${this.formatCurrency(this.selectedBundle.Discount__c)}` 
            });
            total -= this.selectedBundle.Discount__c;
        }

        this._computedTotal = total;
        return rows;
    }

    get computedTotalFormatted() {
        return this.formatCurrency(this._computedTotal || 0);
    }

    // Busy state for disabling UI during save/transition
    get isUiBusy() {
        return this.saving || this.transitioning;
    }

    get showBundles() { return this.step === UpsellingWizard.Steps.BUNDLES; }
    get showServices() { return this.step === UpsellingWizard.Steps.SERVICES; }
    get showPlacements() { return this.step === UpsellingWizard.Steps.PLACEMENTS; }
    get showReceipt() { return this.step === UpsellingWizard.Steps.RECEIPT; }
    get showDone() { return this.step === UpsellingWizard.Steps.DONE; }

    // Legacy getters removed (using enum-based getters above)

    get hasData() {
        return this.init.placements && this.init.placements.length > 0;
    }



    // Progress indicator removed - simplified 2-step flow

    get bundleCards() {
        return (this.init.bundles || []).map(b => {
            const bundleServices = this.getBundleServices(b.Id);
            const isSelected = b.Id === this.selectedBundleId;
            const isHighlighted = !!b.Highlight__c;
            // Calculate total price for this bundle (sum of services minus discount)
            const servicesSubtotal = (bundleServices || []).reduce((sum, s) => sum + (s.Price__c || 0), 0);
            const discount = b.Discount__c || 0;
            const totalPrice = servicesSubtotal - discount;
            return {
                ...b,
                isSelected: isSelected,
                isHighlighted: isHighlighted,
                priceFormatted: this.formatCurrency(b.Discount__c || 0),
                cleanDescription: this.stripHtml(b.Description__c || ''),
                services: bundleServices,
                serviceCount: bundleServices.length,
                subtotal: servicesSubtotal,
                subtotalFormatted: this.formatCurrency(servicesSubtotal),
                totalPrice: totalPrice,
                totalPriceFormatted: this.formatCurrency(totalPrice),
                cardClass: [
                    'slds-card slds-card_boundary bundle-card-horizontal',
                    isSelected ? 'bundle-card--selected' : '',
                    isHighlighted ? 'bundle-card--highlight' : ''
                ].filter(Boolean).join(' ')
            };
        });
    }

    getBundleServices(bundleId) {
        const bundleServices = this.init.bundleServices || [];
        const serviceIds = bundleServices
            .filter(bs => bs.Premium_bundle__c === bundleId)
            .map(bs => bs.Premium_service__c);
        
        const allServices = this.init.services || [];
        return serviceIds
            .map(id => allServices.find(s => s.Id === id))
            .filter(s => s)
            .map(s => ({ ...s, cleanDescription: this.stripHtml(s.Description__c || '') }));
    }

    get placementCards() {
        return (this.init.placements || []).map(p => ({
            ...p,
            isSelected: this.selectedPlacementIds.includes(p.Id)
        }));
    }

    get servicesByCategory() {
        const services = this.init.services || [];
        
        const categories = {
            paymentTerms: services.filter(s => s.Type__c === UpsellingWizard.ServiceTypes.PAYMENT_TERM),
            others: services.filter(s => s.Type__c !== UpsellingWizard.ServiceTypes.PAYMENT_TERM)
        };
        
        return Object.entries(categories).map(([key, items]) => ({
            key,
            label: key === 'paymentTerms' ? 'Payment Terms' : 'Other Services',
            isPaymentTerms: key === 'paymentTerms',
            items: items.map(item => ({
                ...item,
                cleanDescription: this.stripHtml(item.Description__c || ''),
                priceFormatted: this.formatCurrency(item.Price__c),
                isSelected: key === 'paymentTerms' ? 
                    this.selectedPaymentTermId === item.Id : 
                    this.selectedOtherServiceIds.includes(item.Id)
            })),
            isEmpty: items.length === 0
        })).filter(cat => !cat.isEmpty);
    }

    getCategoryLabel(key) {
        const labels = {
            paymentTerms: 'Payment Terms',
            insurance: 'Insurance Options',
            other: 'Additional Services'
        };
        return labels[key] || 'Services';
    }

    // Helper methods for service state management
    isServiceIndividuallyAvailable(serviceId) {
        // For now, assume all services can be selected individually unless we add a field to indicate otherwise
        // This can be enhanced based on business rules
        return true;
    }

    isServiceDisabled(service, isBundleOnly) {
        if (this.isMakeYourOwn) {
            // In "Make your own" mode, bundle-only services are disabled
            return isBundleOnly;
        } else if (this.selectedBundleId) {
            // When a pre-configured bundle is selected, all services are disabled (auto-selected)
            return true;
        }
        return false;
    }

    isServiceSelected(service, categoryKey) {
        if (this.selectedBundleId && !this.isMakeYourOwn) {
            // Auto-select services that are part of the selected bundle
            return this.isServiceInSelectedBundle(service.Id);
        } else if (this.isMakeYourOwn || !this.selectedBundleId) {
            // Manual selection mode
            return categoryKey === 'paymentTerms' ? 
                this.selectedPaymentTermId === service.Id : 
                this.selectedOtherServiceIds.includes(service.Id);
        }
        return false;
    }

    isServiceAutoSelected(serviceId) {
        return this.selectedBundleId && !this.isMakeYourOwn && this.isServiceInSelectedBundle(serviceId);
    }

    isServiceInSelectedBundle(serviceId) {
        const bundleServices = this.init.bundleServices || [];
        return bundleServices.some(bs => 
            bs.Premium_bundle__c === this.selectedBundleId && 
            bs.Premium_service__c === serviceId
        );
    }

    // Live pricing calculation
    get livePricing() {
        const selectedServices = this.getSelectedServicesForPricing();
        const selectedPlacements = this.selectedPlacementIds.length;
        
        let subtotal = 0;
        const breakdown = [];
        
        selectedServices.forEach(service => {
            const price = service.Price__c || 0;
            subtotal += price;
            breakdown.push({
                name: service.Name,
                price: price,
                priceFormatted: this.formatCurrency(price)
            });
        });
        
        let discount = 0;
        if (this.selectedBundle && this.selectedBundle.Discount__c && !this.isMakeYourOwn) {
            discount = this.selectedBundle.Discount__c;
            breakdown.push({
                name: 'Bundle Discount',
                price: -discount,
                priceFormatted: `- ${this.formatCurrency(discount)}`
            });
        }
        
        const total = subtotal - discount;
        
        return {
            breakdown,
            subtotal,
            discount,
            total,
            totalFormatted: this.formatCurrency(total),
            selectedPlacements,
            hasSelections: selectedServices.length > 0 && selectedPlacements > 0
        };
    }

    getSelectedServicesForPricing() {
        const idToService = new Map((this.init.services || []).map(s => [s.Id, s]));
        let serviceIds = [];
        
        if (this.isMakeYourOwn) {
            if (this.selectedPaymentTermId) serviceIds.push(this.selectedPaymentTermId);
            serviceIds = serviceIds.concat(this.selectedOtherServiceIds || []);
        } else if (this.selectedBundleId) {
            const bundleServices = (this.init.bundleServices || []).filter(bs => bs.Premium_bundle__c === this.selectedBundleId);
            serviceIds = bundleServices.map(bs => bs.Premium_service__c);
        }
        
        return serviceIds.map(id => idToService.get(id)).filter(s => s);
    }

    // ---------- Handlers ----------
    handlePlacementSelection(event) {
        this.selectedPlacementIds = event.detail.selectedRows.map(r => r.Id);
    }

    handleBundleChange(event) {
        this.selectedBundleId = event.detail.value;
        this.updateServiceSelectionsForBundle();
        this.clearValidationError('bundle');
    }

    handleBundleCardClick(event) {
        const bundleId = String(event.currentTarget.dataset.bundleId);
        this.selectedBundleId = bundleId;
        this.updateServiceSelectionsForBundle();
        this.clearValidationError('bundle');
        
        // Update visual state of bundle cards
        this.updateBundleCardVisualState();
    }

    updateBundleCardVisualState() {
        // This will trigger a re-render of bundleCards getter
        // which will update the isSelected property
    }

    updateServiceSelectionsForBundle() {
        if (this.isMakeYourOwn) {
            // For "Make your own" bundle, reset to manual selection mode
            this.selectedPaymentTermId = null;
            this.selectedOtherServiceIds = [];
        } else if (this.selectedBundleId) {
            // For pre-configured bundles, auto-select the bundle's services
            this.autoSelectBundleServices();
        } else {
            // No bundle selected, reset all selections
            this.selectedPaymentTermId = null;
            this.selectedOtherServiceIds = [];
        }
    }

    autoSelectBundleServices() {
        const bundleServices = this.init.bundleServices || [];
        const bundleServiceIds = bundleServices
            .filter(bs => bs.Premium_bundle__c === this.selectedBundleId)
            .map(bs => bs.Premium_service__c);
        
        // Auto-select payment terms
        const paymentTerms = (this.init.services || []).filter(s => s.Type__c === UpsellingWizard.ServiceTypes.PAYMENT_TERM);
        const bundlePaymentTerm = paymentTerms.find(pt => bundleServiceIds.includes(pt.Id));
        this.selectedPaymentTermId = bundlePaymentTerm ? bundlePaymentTerm.Id : null;
        
        // Auto-select other services
        const otherServices = (this.init.services || []).filter(s => s.Type__c !== UpsellingWizard.ServiceTypes.PAYMENT_TERM);
        this.selectedOtherServiceIds = otherServices
            .filter(s => bundleServiceIds.includes(s.Id))
            .map(s => s.Id);
    }

    handlePlacementCardClick(event) {
        const placementId = String(event.currentTarget.dataset.placementId);
        const isSelected = this.selectedPlacementIds.includes(placementId);
        
        if (isSelected) {
            // Remove from selection
            this.selectedPlacementIds = this.selectedPlacementIds.filter(id => id !== placementId);
        } else {
            // Add to selection
            this.selectedPlacementIds = [...this.selectedPlacementIds, placementId];
        }
        this.clearValidationError('placement');
    }

    // Not interested is now only available from placements step
    // handleNotInterested() removed - replaced with handleNotInterestedFromPlacements()

    handlePaymentTermChange(event) {
        const value = (event.currentTarget && event.currentTarget.dataset && event.currentTarget.dataset.value) || (event.target && event.target.value);
        if (value) {
            this.selectedPaymentTermId = value;
        }
    }

    handlePaymentTermRadioChange(event) {
        const value = event && event.target && event.target.value;
        if (value) {
            this.selectedPaymentTermId = value;
        }
    }

    handlePaymentTermRowClick(event) {
        const value = event && event.currentTarget && event.currentTarget.dataset && event.currentTarget.dataset.value;
        if (value) {
            this.selectedPaymentTermId = value;
        }
    }

    handleOtherServicesChange(event) {
        const serviceId = (event.currentTarget && event.currentTarget.dataset && event.currentTarget.dataset.value) || (event.target && event.target.value);
        const isChecked = event.target && event.target.type === 'checkbox' ? event.target.checked : undefined;
        if (!serviceId) return;
        const current = new Set(this.selectedOtherServiceIds || []);
        // If the click arrived from the container, toggle; if from the input, respect its checked
        if (typeof isChecked === 'boolean') {
            if (isChecked) current.add(serviceId); else current.delete(serviceId);
        } else {
            if (current.has(serviceId)) current.delete(serviceId); else current.add(serviceId);
        }
        this.selectedOtherServiceIds = Array.from(current);
    }

    // More reliable checkbox handler to prevent occasional missed toggles
    handleOtherServiceCheckboxChange(event) {
        const serviceId = event && event.target && event.target.value;
        if (!serviceId) return;
        const isChecked = !!(event.target && event.target.checked);
        const current = new Set(this.selectedOtherServiceIds || []);
        if (isChecked) {
            current.add(serviceId);
        } else {
            current.delete(serviceId);
        }
        this.selectedOtherServiceIds = Array.from(current);
    }

    stopEventPropagation(event) {
        if (event && typeof event.stopPropagation === 'function') {
            event.stopPropagation();
        }
    }

    handleServiceCardClick(event) {
        const serviceId = event.currentTarget.dataset.serviceId;
        const serviceType = event.currentTarget.dataset.serviceType;
        
        // Only allow manual selection in "Make your own" mode
        if (!this.isMakeYourOwn && this.selectedBundleId) {
            return; // Services are auto-selected, no manual interaction allowed
        }
        
        if (serviceType === UpsellingWizard.ServiceTypes.PAYMENT_TERM) {
            // Radio button behavior for payment terms
            this.selectedPaymentTermId = this.selectedPaymentTermId === serviceId ? null : serviceId;
        } else {
            // Checkbox behavior for other services
            const currentIndex = this.selectedOtherServiceIds.indexOf(serviceId);
            if (currentIndex > -1) {
                this.selectedOtherServiceIds = this.selectedOtherServiceIds.filter(id => id !== serviceId);
            } else {
                this.selectedOtherServiceIds = [...this.selectedOtherServiceIds, serviceId];
            }
        }
    }

    // ---------- Navigation ----------
    handleNextFromBundles() {
        this.clearAllValidationErrors();
        
        if (!this.selectedBundleId) {
            this.setValidationError('bundle', 'Please select a premium package');
            return;
        }

        if (this.isMakeYourOwn) {
            this.step = UpsellingWizard.Steps.SERVICES;
        } else {
            this.step = UpsellingWizard.Steps.PLACEMENTS;
        }
        this.triggerTransition();
    }

    handleNextFromServices() {
        this.clearAllValidationErrors();
        
        // Validate service selections for "Make your own" mode
        const hasPaymentTerm = this.selectedPaymentTermId;
        const hasOtherServices = this.selectedOtherServiceIds.length > 0;
        
        if (!hasPaymentTerm && !hasOtherServices) {
            this.setValidationError('services', 'Please select at least one service');
            return;
        }

        this.step = UpsellingWizard.Steps.PLACEMENTS;
        this.triggerTransition();
    }

    handleNextFromPlacements() {
        this.clearAllValidationErrors();
        
        if (!this.selectedPlacementIds || this.selectedPlacementIds.length === 0) {
            this.setValidationError('placement', 'Please select at least one placement');
            return;
        }

        this.step = UpsellingWizard.Steps.RECEIPT;
        this.triggerTransition();
    }

    handleBack() {
        if (this.step === UpsellingWizard.Steps.SERVICES) {
            this.step = UpsellingWizard.Steps.BUNDLES;
        } else if (this.step === UpsellingWizard.Steps.PLACEMENTS) {
            this.step = this.isMakeYourOwn ? UpsellingWizard.Steps.SERVICES : UpsellingWizard.Steps.BUNDLES;
        } else if (this.step === UpsellingWizard.Steps.RECEIPT) {
            this.step = UpsellingWizard.Steps.PLACEMENTS;
        }
        this.triggerTransition();
    }

    async handleNotInterestedFromPlacements() {
        this.clearAllValidationErrors();
        
        if (!this.selectedPlacementIds || this.selectedPlacementIds.length === 0) {
            this.setValidationError('placement', 'Please select at least one placement to mark as not interested');
            return;
        }

        await this.persist('NOT_INTERESTED', []);
        this.step = UpsellingWizard.Steps.DONE;
    }

    // Legacy methods for backward compatibility
    handleNext() {
        if (this.step === 'bundles') {
            this.handleNextFromBundles();
        } else if (this.step === 'services') {
            this.handleNextFromServices();
        } else if (this.step === 'placements') {
            this.handleNextFromPlacements();
        }
    }

    handleNextFromStep1() {
        this.handleNextFromBundles();
    }

    handlePrevFromStep2() {
        this.handleBack();
    }

    handleNextFromStep2() {
        this.handleNext();
    }

    async handleSave() {
        const serviceIds = [];
        if (this.isMakeYourOwn) {
            if (this.selectedPaymentTermId) serviceIds.push(this.selectedPaymentTermId);
            (this.selectedOtherServiceIds || []).forEach(id => serviceIds.push(id));
        } else {
            const byBundle = (this.init.bundleServices || []).filter(bs => bs.Premium_bundle__c === this.selectedBundleId);
            byBundle.forEach(x => serviceIds.push(x.Premium_service__c));
        }

        await this.persist('INTERESTED', serviceIds);
        this.step = UpsellingWizard.Steps.DONE;
    }

    async persist(interest, serviceIds) {
        this.saving = true;
        try {
            await saveSelections({
                placementIds: this.selectedPlacementIds,
                selectedBundleId: this.selectedBundleId,
                selectedServiceIds: serviceIds,
                interest: interest
            });
            this.showSuccessToast('Saved successfully');
        } catch (e) {
            // eslint-disable-next-line no-console
            console.error(e);
            this.showErrorToast('Save failed');
        } finally {
            this.saving = false;
        }
    }

    // ---------- Validation & Toast Utils ----------
    setValidationError(field, message) {
        this.validationErrors = { ...this.validationErrors, [field]: message };
    }

    clearValidationError(field) {
        const errors = { ...this.validationErrors };
        delete errors[field];
        this.validationErrors = errors;
    }

    clearAllValidationErrors() {
        this.validationErrors = {};
    }

    showSuccessToast(message) {
        this.toast = { variant: 'success', message, className: 'slds-notify slds-notify_toast slds-theme_success' };
        this.showToast = true;
        // Auto-hide after 3 seconds
        clearTimeout(this._toastTimer);
        this._toastTimer = setTimeout(() => { this.showToast = false; }, 3000);
    }

    showErrorToast(message) {
        this.toast = { variant: 'error', message, className: 'slds-notify slds-notify_toast slds-theme_error' };
        this.showToast = true;
        // Auto-hide after 5 seconds
        clearTimeout(this._toastTimer);
        this._toastTimer = setTimeout(() => { this.showToast = false; }, 5000);
    }

    handleToastClose() {
        this.showToast = false;
    }

    // ---------- Utils ----------
    currencyFormatter = new Intl.NumberFormat(undefined, { style: 'currency', currency: 'EUR', minimumFractionDigits: 2 });
    formatCurrency(amount) {
        try {
            return this.currencyFormatter.format(amount || 0);
        } catch (e) {
            return `€ ${Number(amount || 0).toFixed(2)}`;
        }
    }

    stripHtml(html) {
        if (!html) return '';
        // Create a temporary div element to parse HTML
        const tempDiv = document.createElement('div');
        tempDiv.innerHTML = html;
        return tempDiv.textContent || tempDiv.innerText || '';
    }

    // Transition helper: brief overlay to smooth step changes
    triggerTransition() {
        this.transitioning = true;
        clearTimeout(this._transitionTimer);
        this._transitionTimer = setTimeout(() => {
            this.transitioning = false;
        }, 180);
    }

    // ---------- Services step helpers ----------
    get hasSelectedServices() {
        return !!this.selectedPaymentTermId || (this.selectedOtherServiceIds && this.selectedOtherServiceIds.length > 0);
    }

    get selectedServicesTotalFormatted() {
        const total = (this.getSelectedServicesForPricing() || []).reduce((sum, s) => sum + (s?.Price__c || 0), 0);
        return this.formatCurrency(total);
    }
}