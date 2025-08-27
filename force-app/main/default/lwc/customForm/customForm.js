import { LightningElement, api, track } from 'lwc';
import { notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';
import  { labels, fetchRecordData, cleanRecordData, loadLayout, 
     processSections, parseFieldsForUpdate, validateFieldValuesForUpdate, 
     getValidationErrorsFromMap, setErrorsOnFields, parseFieldsForCreate, 
     validateFieldValuesForCreate, parseForMutation } from 'c/flexiPageUtility';
import updateFieldValuesApex from '@salesforce/apex/FlexiPageController.updateFieldValues';
import createMutationRequestApex from '@salesforce/apex/FlexiPageController.createMutationRequest';
import createRecordApex from '@salesforce/apex/FlexiPageController.createRecord';
import loadMutationRequestUpdateApex from '@salesforce/apex/FlexiPageController.loadMutationRequestForEdit';

export default class CustomForm extends LightningElement {
    _mode = null; // or edit or create or mutationView

    @api
    get mode() {
        return this._mode;
    }
    set mode(value) {
        this._mode = value;
        this.handleLoading();
    }
    _layoutName;
    
    @api
    get layoutName() {
        return this._layoutName;
    }
    set layoutName(value) {
        this._layoutName = value;
        this.handleLoading();
    }

    _recordId; // depending on the mode, this can be the recordId for showing/editing or the relatedRecordId for a mutation request
    @api
    get recordId() {
        return this._recordId;
    }
    set recordId(value) {
        this._recordId = value;
        this._dataLoaded = false;
        this.handleLoading();
    }

    _mutationRequestId; // Property to store the actual mutation request ID
    @api
    get mutationRequestId() {
        return this._mutationRequestId;
    }
    set mutationRequestId(value) {
        this._mutationRequestId = value;
        this._dataLoaded = false;
        this.handleLoading();
    }

    @api valuesSettable = false;

    @api recordIdsByRelationshipToBaseObject;
    @api loadDefaultValues = false;
    @api readOnly = false;
    @api showSaveButton = false;
    @api showCancelButton = false;
    @api viewMode = 'sections'; // or tabs or fields
    @api saveMode = 'record'; // or mutation
    @api saveLabel = labels.save;
    @api cancelLabel = labels.cancel;

    initialMode;

    // _recordData;
    // @api
    // get recordData() {
    //     return this._recordData;
    // }
    // set recordData(value) {
    //     this._recordData = value;
    //     if (value) {
    //         this.updateViewOnDataChange(value);
    //         this._dataLoaded = true;
    //     }
    // }

    _layoutLoaded = false;
    _dataLoaded = false;
    saving = false;

    changedFields = [];
    mutationRelatedToRecordId;

    get UIShowSaveButton() {
        return this.showSaveButton && !this.isViewMode;
    }

    get UIShowCancelButton() {
        return this.showCancelButton && !this.isViewMode;
    }

    get loaded() {
        return (this._dataLoaded && this._layoutLoaded);
    }

    get modeSet() {
        return this.mode !== null && this.mode !== undefined;
    }

    get layoutNameSet() {
        return this.layoutName !== null && this.layoutName !== undefined;
    }

    get recordIdSet() {
        return this.recordId !== null && this.recordId !== undefined;
    }

    get mutationRequestIdSet() {
        return this.mutationRequestId;
    }

    get isViewMode() {
        return this.mode === 'view';
    }

    get isMutationRequestCreateMode() {
        return this.mode === 'mutationRequestCreate';
    }

    get isReviewMutationRequestViewMode() {
        return this.mode === 'reviewMutationView';
    }

    get isMutationRequestViewMode() {
        return this.mode === 'mutationView';
    }

    get isMutationRequestEditMode() {
        return this.mode === 'mutationEdit';
    }

    get isEditMode() {
        return this.mode === 'edit';
    }

    get isCreateMode() {
        return this.mode === 'create';
    }

    get saveToRecord() {
        return this.saveMode === 'record';
    }

    get saveToMutation() {
        return this.saveMode === 'mutation';
    }

    get needsDataFetch() {
        return this.isViewMode || this.isEditMode;
    }

    get isReadOnly() {
        return (this.readOnly === true || this.readOnly === 'true') || this.isReviewMutationRequestViewMode || this.isMutationRequestViewMode;
    }

    objectName;
    parsedSections;
    fieldWrappers;
    recordData = {};
    _initialRecordData;
    _recordDataFirstSet = true;
    error;
    @track visibleSections;

    async handleLoading() {
        if (this.modeSet && !this.loaded) {
            if (!this.layoutLoaded && this.layoutNameSet) {
                const layoutLoadedSuccessfully = await this.loadLayout();
                if (!layoutLoadedSuccessfully) {
                    return false;
                }
            }

            if (this.isCreateMode) {
                this.handleCreateModeLoad();
            }
            else if (this.needsDataFetch && this.recordIdSet) {
                this.handleRecordLoad();
            }
            else if (this.isReviewMutationRequestViewMode && this.mutationRequestIdSet) {
                this.handleMutationRequestLoad();
            }
            else if (this.isMutationRequestViewMode && this.mutationRequestIdSet) {
                this.handleMutationRequestLoad();
            }
            else if (this.isMutationRequestEditMode && this.mutationRequestIdSet) {
                this.handleMutationRequestLoad();
            }
            else {
                throw new Error('invalid mode: ' + this.mode);
            }
        }
    }

    connectedCallback() {
        // console.log('CustomForm connectedCallback');
        // console.log('mode ', this.mode);
        // console.log('layoutName ', this.layoutName);
        // console.log('recordId ', this.recordId);
        // console.log('mutationRequestId ', this.mutationRequestId);
        // console.log('recordIdsByRelationshipToBaseObject ', this.recordIdsByRelationshipToBaseObject);
        // console.log('readOnly ', this.readOnly);
        // console.log('showSaveButton ', this.showSaveButton);
        // console.log('showCancelButton ', this.showCancelButton);
    }

    async handleMutationRequestLoad() {
        const mutationData = await loadMutationRequestUpdateApex({mutationRequestId: this.mutationRequestId});

        this.objectName = mutationData.objectName;
        this.recordIdsByRelationshipToBaseObject = mutationData.recordIdsByRelationshipToBaseObject;
        this.layoutName = mutationData.layoutName;
        this.mutationRelatedToRecordId = mutationData.recordId;
        this.changedFields = mutationData.changedFields;

        const currentRecordData = await fetchRecordData(this.objectName, this.mutationRelatedToRecordId, this.recordIdsByRelationshipToBaseObject, JSON.stringify(this.fieldWrappers));
        const updatedRecordData = { ...currentRecordData };

        Object.keys(currentRecordData).forEach(fieldId => {
            if (this.changedFields.includes(fieldId) 
                && mutationData.fieldValuesByFieldId[fieldId]?.value !== currentRecordData[fieldId]?.value) {
                updatedRecordData[fieldId] = {
                    ...currentRecordData[fieldId],
                    hasChanged: true,
                    oldValue: currentRecordData[fieldId].value,
                    value: mutationData.fieldValuesByFieldId[fieldId].value
                };
            }
        });

        this.updateViewOnDataChange(updatedRecordData);
        this._dataLoaded = true;
    }

    async handleRecordLoad() {
        if (!this.layoutLoaded) {
            const layoutLoadedSuccessfully = await this.loadLayout();
            if (!layoutLoadedSuccessfully) {
                return false;
            }
        }

        if (this.recordId) {
            const dataLoadedSuccessfully = await this.fetchDataFromRecord();
            if (!dataLoadedSuccessfully) {
                return false;
            }
        }

        return true;
    }

    async handleCreateModeLoad() {
        if (!this.layoutLoaded) {
            const layoutLoadedSuccessfully = await this.loadLayout();
            if (!layoutLoadedSuccessfully) {
                return false;
            }
        }

        this.visibleSections = processSections(this.parsedSections, this.recordData, this.fieldWrappers);
        this._dataLoaded = true;

        return true;
    }

    async loadLayout() {
        const layout = await loadLayout(this.layoutName);

        this.layoutConfig = JSON.parse(layout);
        let tmp = JSON.parse(layout);
        this.objectName = tmp.sobjectType;
        this.parsedSections = tmp.parsedConfig;
        this.fieldWrappers = tmp.fieldWrappers;
        
        this._layoutLoaded = true;
        return true;
    }

    async fetchDataFromRecord() {
        this._dataLoaded = false;
        this.error = null;

        fetchRecordData(this.objectName, this.recordId, this.recordIdsByRelationshipToBaseObject, JSON.stringify(this.fieldWrappers))
        .then((recordData) => {
            this.updateViewOnDataChange(recordData, null);
            this._dataLoaded = true;

            return true;
        })
        .catch(error => {
            console.error('error', error);
            this.error = 'Unexpected error while loading data';
            this._dataLoaded = true;

            return false;
        })
    }

    updateViewOnDataChange(recordData) {
        this.recordData = cleanRecordData(recordData, this.fieldWrappers);
        if (this._recordDataFirstSet) {
            this._initialRecordData = JSON.parse(JSON.stringify(this.recordData));
            this._recordDataFirstSet = false;
        }
        let tmpVisibleSections = processSections(this.parsedSections, this.recordData, this.fieldWrappers);
        this.visibleSections = tmpVisibleSections;
    }

    handleSwitchMode(event) {
        this.initialMode = this.mode;
        this.mode = event.detail.mode;
    }

    handleCancelClick() {
        this.mode = 'view';
    }

    async handleSaveClick() {
        await this.save();
        if (this.initialMode) {
            this.mode = this.initialMode;
        }
    }

    handleFieldChange(event) {
        let tmp = {...this.recordData};
        tmp[event.detail.fieldId] = {
            ...tmp[event.detail.fieldId],
            value: event.detail.value
        };

        this.updateViewOnDataChange(tmp);
    }

    setChangedFields() {
        this.changedFields = Object.keys(this.recordData).filter(fieldId => {
            // Check if field has explicitly been marked as changed
            if (this.recordData[fieldId].hasChanged) {
                return true;
            }

            const currentValue = this.recordData[fieldId]?.value;
            const initialValue = this._initialRecordData[fieldId]?.value;
            
            // Handle complex objects (like addresses) with deep comparison
            if (typeof currentValue === 'object' && currentValue !== null) {
                return JSON.stringify(currentValue) !== JSON.stringify(initialValue);
            }
            
            // Simple value comparison
            return currentValue !== initialValue;
        });
    }

    @api async save() {
        this.error = null;
        this.saving = true;
    
        try {
            if (!this.isCreateMode) { // if recordId is set, we're faking an edit mode mutation request
                this.setChangedFields();
            }
    
            if (this.isEditMode) {
                return await this.handleEditModeSave();
            }
            else if (this.isCreateMode) {
                return await this.handleCreateModeSave();
            }
            else if (this.isMutationRequestEditMode) {
                return await this.handleMutationRequestEditModeSave();
            }
            else if (this.isReviewMutationRequestViewMode) {
                return await this.handleMutationRequestViewModeSave();
            }
            else {
                throw new Error('invalid mode: ' + this.mode);
            }
        } catch (error) {
            console.error('Error in save method:', error);
            return { success: false };
        } finally {
            this.saving = false;
        }
    }

    async handleMutationRequestEditModeSave() {
        if (this.refs.mutationEditForm.validate()) {
            let parsedData = parseFieldsForUpdate(this.recordData, 
                this.fieldWrappers, this.visibleSections, this.changedFields);

            let validationErrors = await validateFieldValuesForUpdate(parsedData);
            if (Object.keys(validationErrors).length > 0) {
                this.setValidationErrors(validationErrors);
                return {success: false };
            }
            else {
                if (this.saveToRecord) {
                    const result = await updateFieldValuesApex({recordFieldValuesMap: parsedData});
                    if (result.success) {
                        notifyRecordUpdateAvailable(result.recordIds.map(id => ({recordId: id})));
                        this.dispatchEvent(new CustomEvent('recordUpdated', {
                            detail: {recordIds: result.recordIds}, 
                            bubbles: true, 
                            composed: true
                        }));
                    }
                    return {success: true, recordIds: result.recordIds};
                }
                else if (this.saveToMutation) {
                    let parsedMutationData = parseForMutation(
                        this.mutationRelatedToRecordId, this.objectName,
                        this.recordIdsByRelationshipToBaseObject, this.recordData, 
                        this.fieldWrappers, this.visibleSections, this.changedFields);
                    const result = await this.createMutationRequest(parsedMutationData);
                    if (result.success) {
                        this.dispatchEvent(new CustomEvent('mutationrequestcreated', {
                            detail: {recordId: result.recordId}
                        }));
                    }
                     
                    return result;
                }
                else {
                    return {success: false};
                }
            }
        }
        else {
            return {success: false};
        }
    }

    async handleMutationRequestViewModeSave() {
        let parsedData = parseFieldsForUpdate(this.recordData, this.fieldWrappers, this.visibleSections, this.changedFields);
        
        if (Object.keys(parsedData).length === 0) {
            return {success: true};
        }
        const result = await updateFieldValuesApex({recordFieldValuesMap: parsedData});
        if (result.success) {   
            notifyRecordUpdateAvailable(result.recordIds.map(id => ({recordId: id})));
            this.dispatchEvent(new CustomEvent('recordUpdated', {
                detail: {recordIds: result.recordIds}, 
                bubbles: true, 
                composed: true
            }));
        }
        return result;
    }

    async handleEditModeSave() {
        let isValid = this.refs.editForm.validate();
        if (isValid) {
            let parsedData = parseFieldsForUpdate(this.recordData, 
                this.fieldWrappers, this.visibleSections, this.changedFields)
            let validationErrors = await validateFieldValuesForUpdate(parsedData);
            if (Object.keys(validationErrors).length > 0) {
                this.setValidationErrors(validationErrors);
                return {success: false };
            }
            else {
                if (this.saveToRecord) {
                    const result = await updateFieldValuesApex({recordFieldValuesMap: parsedData});
                    if (result.success) {
                        notifyRecordUpdateAvailable(result.recordIds.map(id => ({recordId: id})));
                        this.dispatchEvent(new CustomEvent('recordUpdated', {
                            detail: {recordIds: result.recordIds}, 
                            bubbles: true, 
                            composed: true
                        }));
                    }
                    return {success: true, recordIds: result.recordIds};
                }
                else if (this.saveToMutation) {
                    let parsedMutationData = parseForMutation(
                        this.recordId, this.objectName,
                        this.recordIdsByRelationshipToBaseObject, this.recordData, 
                        this.fieldWrappers, this.visibleSections, this.changedFields);
                    
                    const result = await this.createMutationRequest(parsedMutationData);
                    if (result.success) {
                        this.dispatchEvent(new CustomEvent('mutationrequestcreated', {
                            detail: {recordId: result.recordId}
                        }));
                    }
                     
                    return result;
                }
                else {
                    return {success: false};
                }
            }
        }
        else {
            return {success: false};
        }
    }

    async handleCreateModeSave() {
        if (this.refs.createForm) {
            if (this.refs.createForm.validate()) {
                let parsedData = parseFieldsForCreate(this.recordData, this.fieldWrappers, this.visibleSections, this.changedFields);
                let validationErrors = await validateFieldValuesForCreate(this.objectName, parsedData);
                if (Object.keys(validationErrors).length > 0) {
                    this.setValidationErrors(validationErrors);
                    return {success: false};
                }
                else {
                    if (this.saveToRecord) {
                        const result = await createRecordApex({
                            objectName: this.objectName,
                            recordFieldValuesMap: parsedData
                        });
                        if (result.success) {
                            notifyRecordUpdateAvailable([{recordId: result.createdRecordId}]);
                            this.dispatchEvent(new CustomEvent('recordCreated', {
                                detail: {recordId: result.recordId}, 
                                bubbles: true, 
                                composed: true
                            }));
                        }
                        return result;
                    }
                    else if (this.saveToMutation) {
                        let parsedMutationData = parseForMutation(
                            this.recordId, this.objectName,
                            this.recordIdsByRelationshipToBaseObject, this.recordData, 
                            this.fieldWrappers, this.visibleSections, this.changedFields);
                        const result = await this.createMutationRequest(parsedMutationData);
                        
                        if (result.success) {
                            this.dispatchEvent(new CustomEvent('mutationrequestcreated', {
                                detail: {recordId: result.recordId}
                            }));
                        }
                         
                        return result;
                    }
                    else {
                        console.error('invalid save mode: ' + this.saveMode);
                        return {success: false};
                    }
                }
            }
        }

        return false;
    }

    async createMutationRequest(parsedData) {
        const result = await createMutationRequestApex({
            objectName: this.objectName,
            layoutName: this.layoutName,
            recordId: this.isMutationRequestEditMode ? this.mutationRelatedToRecordId : this.recordId,
            valuesJson: JSON.stringify(parsedData)
        });

        return result;
    }

    setValidationErrors(validationErrors) {
        if (this.isEditMode || this.isMutationRequestEditMode) {
            let validationErrorsParsed = getValidationErrorsFromMap(validationErrors);
            this.visibleSections = [...setErrorsOnFields(this.visibleSections, validationErrorsParsed.allFieldErrors)];
            this.error = validationErrorsParsed.allTopLevelErrors.map(error => error.errorMessage).join('\n');
        }
        else if (this.isCreateMode) {
            const topLevelErrors = validationErrors.filter(error => error.errorDisplayLocation === 'Top');
            const fieldErrors = validationErrors.filter(error => error.errorDisplayLocation === 'Field');

            if (fieldErrors.length > 0) {
                this.visibleSections = setErrorsOnFields(this.visibleSections, fieldErrors);
            }

            if (topLevelErrors.length > 0) {
                this.error = topLevelErrors.map(error => error.errorMessage).join('\n');
            }
        }
    }
}