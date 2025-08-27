import { LightningElement, api, wire, track } from 'lwc';
import userId from '@salesforce/user/Id';
import deleteFile from '@salesforce/apex/FileUploadController.deleteFile';
import { loadStyle } from 'lightning/platformResourceLoader';
import styles from '@salesforce/resourceUrl/FileUploadStyling';
import globalStyles from '@salesforce/resourceUrl/globalStyles';
import FilePreviewModal from 'c/filePreviewModal';
import EventBus from 'c/eventBus';

import DeleteFileLabel from '@salesforce/label/c.Delete_file';
import PreviewLabel from '@salesforce/label/c.Preview';

const labels = {
	deleteFile: DeleteFileLabel,
	preview: PreviewLabel
};

export default class FileUploadList extends LightningElement {
	@api get allowDelete() {
		return this._allowDelete;
	}
	set allowDelete(val) {
		this._allowDelete = (val === 'true');
	}
	_allowDelete = false;

	@api recordId;
	@api allowPreview;
	
	@track files = [];
	@track uploadingFiles = [];
	deletingFiles = [];

	labels = labels;

	constructor() {
		super();
		
		Promise.all([
			loadStyle(this, styles),
			loadStyle(this, globalStyles)
		]);
	}

	alreadyLoaded = false;

	_filesInput;
    @api get filesInput() {
        return this._filesInput;
    }
    set filesInput(val) {
		if (!this.alreadyLoaded && val) {
			let parsedVal = (JSON.parse(JSON.stringify(val)));
			
			let tmpFiles = parsedVal.map((f) => {
				return {
					...f,
					allowDelete: this.allowDelete && f.createdById === userId,
					uploaded: true,
					fileName: f.title,
					ContentDocumentId: f.contentDocumentId,
					spinner: false,
					fileContainerClasses: 'file-container uploaded',
					hidden: this.deletingFiles.includes(f.contentDocumentId)
				};
			});
	
			this.files = [...tmpFiles];
			
			// Remove any completed files from uploadingFiles
			if (this.uploadingFiles.length > 0) {
				const completedFileNames = files.map(f => f.fileName);
				this.uploadingFiles = this.uploadingFiles.filter(f => 
					!completedFileNames.includes(f.fileName) || f.error);
			}
			
			this.alreadyLoaded = true;
		}
    }

	handlePreviewFile(e) {
		FilePreviewModal.open({
			size: 'medium',
			description: '',
			recordId: this.recordId,
			selectedFile: e.target.dataset.documentId,
		})
		.then((result) => {
			// Handle modal close if needed
		})
		.catch(error => {
			console.error('Error: ', JSON.stringify(error, null, 2));
		});
	}

	// handleDeleteFile(e) {
	// 	const ContentDocumentId = e.target.dataset.contentId;

	// 	console.log('handleDeleteFile', ContentDocumentId);
		
	// 	// Find the file and set spinner to true to show loading state
	// 	const fileIndex = this.files.findIndex((f) => f.ContentDocumentId === ContentDocumentId);
		
	// 	if (fileIndex >= 0) {
	// 		// Set spinner to true
	// 		this.files[fileIndex].spinner = true;
			
	// 		// Force refresh to show spinner
	// 		this.files = [...this.files];
			
	// 		// Call Apex to delete the file
	// 		deleteFile({
	// 			contentId: ContentDocumentId
	// 		})
	// 		.then(result => {
	// 			console.log('File deleted successfully:', ContentDocumentId);
				
	// 			// Remove the file from the files array after successful deletion
	// 			this.files = this.files.filter((f) => f.ContentDocumentId !== ContentDocumentId);
				
	// 			// Publish the fileDeleted event via EventBus
	// 			EventBus.publish('fileDeleted', {
	// 				recordId: this.recordId,
	// 				ContentDocumentId: ContentDocumentId
	// 			});
	// 		})
	// 		.catch(error => {
	// 			console.error('Error deleting file:', JSON.stringify(error.body, null, 2));
				
	// 			// Find the file again (in case the array changed)
	// 			const errorFileIndex = this.files.findIndex((f) => f.ContentDocumentId === ContentDocumentId);
				
	// 			if (errorFileIndex >= 0) {
	// 				// Turn off spinner and show error
	// 				this.files[errorFileIndex].spinner = false;
	// 				this.files[errorFileIndex].error = 'Error deleting file';
					
	// 				// Force refresh
	// 				this.files = [...this.files];
	// 			}
	// 		});
	// 	} else {
	// 		console.warn('File not found for deletion:', ContentDocumentId);
	// 	}
	// }

	handleDeleteFile(event) {
		console.log('handleDeleteFile in fileUploadList', event.target.dataset.contentId);
		const contentDocumentId = event.target.dataset.contentId;
		if (!contentDocumentId || this.deletingFiles.includes(contentDocumentId)) {
			return;
		}

		// Add to deletingFiles array to prevent duplicate deletion attempts
		this.deletingFiles.push(contentDocumentId);

		console.log('handleDeleteFile in fileUploadList before dispatching event', this.files);
		
		// Immediately remove from UI
		// this.files = this.files.filter(f => f.ContentDocumentId !== contentDocumentId);
		let tmp = this.files.filter(f => f.ContentDocumentId !== contentDocumentId);
		this.files = [...tmp];
		
		// console.log('handleDeleteFile in fileUploadList', this.files);
		this.dispatchEvent(new CustomEvent('filesetfordeletion', {
			detail: {
				recordId: this.recordId,
				filesCount: this.files.length,
				contentDocumentId: contentDocumentId
			}
		}));
		console.log('handleDeleteFile in fileUploadList after dispatching event', this.files);
		// Call Apex to delete t
		// Call Apex to delete the file
		deleteFile({
			contentId: contentDocumentId
		})
		.then(result => {
			// Remove from deletingFiles array
			this.deletingFiles = this.deletingFiles.filter(id => id !== contentDocumentId);
			
			// Dispatch event to notify parent component
			this.dispatchEvent(new CustomEvent('filedeleted', {
				detail: {
					recordId: this.recordId,
					filesCount: this.files.length,
					contentDocumentId: contentDocumentId
				}
			}));
		})
		.catch(error => {
			// On error, remove from deletingFiles array
			this.deletingFiles = this.deletingFiles.filter(id => id !== contentDocumentId);
		});
	}
	
	get allFiles() {
		const filesArray = this.files || [];
		const uploadingArray = this.uploadingFiles || [];
		
		// console.log('allFiles getter - files count:', filesArray.length);
		// console.log('allFiles getter - uploadingFiles count:', uploadingArray.length);
		
		// Check for files with errors
		const filesWithErrors = uploadingArray.filter(f => f.error);
		// console.log('Files with errors count:', filesWithErrors.length);
		if (filesWithErrors.length > 0) {
			console.log('Files with errors:', JSON.stringify(filesWithErrors));
		}
		
		// Create a combined list with unique IDs for each file
		const combinedFiles = [
			...filesArray.map(file => ({
				...file,
				uniqueId: file.ContentDocumentId || `completed-${file.fileName}-${file.recordId || Date.now()}`
			})),
			...uploadingArray.map(file => ({
				...file,
				uniqueId: `uploading-${file.fileName}-${file.recordId || Date.now()}`
			}))
		];
		
		// console.log('Combined files:', JSON.stringify(combinedFiles, null, 2));
		return combinedFiles;
	}
	
	updateFileProgress(progressData) {
		console.log('[FileUploadList] Updating file progress:', progressData);
		if (!progressData) return;
		
		// Initialize uploadingFiles if needed
		if (!this.uploadingFiles) this.uploadingFiles = [];
		
		// Find existing file or create new entry
		const existingIndex = this.uploadingFiles.findIndex(f => 
			f.fileName === progressData.fileName && f.recordId === progressData.recordId);
		
		const fileData = {
			...progressData,
			progress: progressData.progress,
			progressWidthStyle: `width: ${progressData.progress}%`,
			uploading: true,
			fileContainerClasses: 'file-container uploading',
			uniqueId: existingIndex >= 0 ? this.uploadingFiles[existingIndex].uniqueId : 
					 `uploading-${progressData.fileName}-${Date.now()}`
		};
		
		// Update or add the file
		if (existingIndex >= 0) {
			this.uploadingFiles[existingIndex] = { ...this.uploadingFiles[existingIndex], ...fileData };
		} else {
			this.uploadingFiles.push(fileData);
		}
		
		// Force refresh
		this.uploadingFiles = [...this.uploadingFiles];
		console.log('[FileUploadList] Updated uploadingFiles:', this.uploadingFiles);
	}
	
	addCompletedFile(fileData) {
		if (!fileData) return;
		
		// Initialize files if needed
		if (!this.files) this.files = [];
		
		// Extract ContentDocumentId
		const contentDocId = fileData.ContentDocumentId || 
							 (fileData.fileObj && fileData.fileObj.ContentDocumentId);
		
		// Check if file already exists
		const existingIndex = this.files.findIndex(f => 
			(f.ContentDocumentId && f.ContentDocumentId === contentDocId) || 
			(f.fileName === fileData.fileName && f.recordId === fileData.recordId));
		
		const newFileData = {
			...fileData,
			allowDelete: this.allowDelete,
			uploaded: true,
			uploading: false,
			fileName: fileData.fileName || fileData.Title,
			Title: fileData.fileName || fileData.Title,
			ContentDocumentId: contentDocId,
			spinner: false,
			fileContainerClasses: 'file-container uploaded',
			uniqueId: contentDocId || `completed-${fileData.fileName}-${Date.now()}`
		};
		
		// Update or add the file
		if (existingIndex >= 0) {
			this.files[existingIndex] = { ...this.files[existingIndex], ...newFileData };
		} else {
			this.files.push(newFileData);
		}
		
		// Force refresh
		this.files = [...this.files];
		
		// Remove from uploadingFiles if present
		this.removeFromUploadingFiles(fileData.fileName, fileData.recordId);
		
		// Also check for any files with 100% progress and remove them
		if (this.uploadingFiles && this.uploadingFiles.length > 0) {
			this.uploadingFiles = this.uploadingFiles.filter(f => 
				!(f.fileName === fileData.fileName && 
				  f.recordId === fileData.recordId && 
				  f.progress >= 100));
		}
	}
	
	updateFileError(errorData) {
		if (!errorData) return;
		
		// Initialize uploadingFiles if needed
		if (!this.uploadingFiles) this.uploadingFiles = [];
		
		// Find existing file or create new entry
		const existingIndex = this.uploadingFiles.findIndex(f => 
			f.fileName === errorData.fileName && f.recordId === errorData.recordId);
		
		const fileData = {
			...errorData,
			error: errorData.error,
			uploading: false,
			fileContainerClasses: 'file-container error',
			uniqueId: existingIndex >= 0 ? this.uploadingFiles[existingIndex].uniqueId : 
					 `error-${errorData.fileName}-${Date.now()}`
		};
		
		// Update or add the file
		if (existingIndex >= 0) {
			this.uploadingFiles[existingIndex] = { ...this.uploadingFiles[existingIndex], ...fileData };
		} else {
			this.uploadingFiles.push(fileData);
		}
		
		// Force refresh
		this.uploadingFiles = [...this.uploadingFiles];
	}

	// Helper method to remove a file from uploadingFiles
	removeFromUploadingFiles(fileName, recordId) {
		if (!this.uploadingFiles || this.uploadingFiles.length === 0) return;
		
		const index = this.uploadingFiles.findIndex(f => 
			f.fileName === fileName && f.recordId === recordId);
		
		if (index >= 0) {
			this.uploadingFiles.splice(index, 1);
			this.uploadingFiles = [...this.uploadingFiles];
		}
	}

	connectedCallback() {
		// Subscribe to all file-related events
		this.unsubscribeFileUploaded = EventBus.subscribe('fileUploaded', (fileData) => {
			if (fileData.recordId === this.recordId) {
				console.log('[FileUploadList] Received fileUploaded event:', fileData);
				this.addCompletedFile(fileData);
			}
		});
		
		// Make sure we're subscribing to 'fileProgress' (not 'fileprogress')
		this.unsubscribeFileProgress = EventBus.subscribe('fileProgress', (progressData) => {
			if (progressData.recordId === this.recordId) {
				console.log('[FileUploadList] Received fileProgress event:', progressData);
				this.updateFileProgress(progressData);
			}
		});
		
		this.unsubscribeFileError = EventBus.subscribe('fileError', (errorData) => {
			if (errorData.recordId === this.recordId) {
				console.log('[FileUploadList] Received fileError event:', errorData);
				this.updateFileError(errorData);
			}
		});
		
		// Log that we've subscribed
		// console.log(`[FileUploadList] Subscribed to events for recordId: ${this.recordId}`);
		EventBus.debug();
	}

	disconnectedCallback() {
		// Clean up all subscriptions when component is destroyed
		if (this.unsubscribeFileUploaded) {
			this.unsubscribeFileUploaded();
		}
		
		if (this.unsubscribeFileProgress) {
			this.unsubscribeFileProgress();
		}
		
		if (this.unsubscribeFileError) {
			this.unsubscribeFileError();
		}
	}
}