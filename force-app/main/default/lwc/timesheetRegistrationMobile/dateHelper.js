export default class DateHelper {
	constructor(component) {
		this.component = component;
	}
	
	dateToYYYYMMDD(date) {
		// Handle case when date is a string
		if (typeof date === 'string') {
			// Try to create a Date object from the string
			date = new Date(date);
		}
		
		// Ensure we have a valid Date object
		if (!(date instanceof Date) || isNaN(date.getTime())) {
			console.error('Invalid date provided to dateToYYYYMMDD:', date);
			// Return today's date as fallback
			return new Date().toISOString().split('T')[0];
		}
		
		return date.toISOString().split('T')[0];
	}
	
	// Method to build the week array for the given date - renamed to match desktop version
	getWeekArray(date) {
		if (!date) return [];
		
		// Create a new date object to avoid modifying the original
		const currentDate = new Date(date);
		
		// Get the day of the week (0 = Sunday, 1 = Monday, ..., 6 = Saturday)
		const dayOfWeek = currentDate.getDay();
		
		// Calculate the date of Monday (first day of the week)
		// If today is Sunday (0), we need to go back 6 days
		// If today is Monday (1), we don't need to change the date
		// If today is Tuesday (2), we need to go back 1 day, etc.
		const mondayOffset = dayOfWeek === 0 ? -6 : 1 - dayOfWeek;
		
		// Create the result array
		const weekArray = [];
		
		// Start with Monday and add 7 days
		for (let i = 0; i < 7; i++) {
			// Create a new date object for each day
			const dayDate = new Date(currentDate);
			
			// Set the date to the correct day of the week
			dayDate.setDate(currentDate.getDate() + mondayOffset + i);
			
			// Get day name and number separately
			const { dayName, dayNumber } = this.getCompactDayParts(dayDate);
			
			// Check if this is the selected date
			const isSelected = this.dateToYYYYMMDD(dayDate) === this.dateToYYYYMMDD(this.component.entryDate);
			
			const isWeekend = (dayDate.getDay() === 0 || dayDate.getDay() === 6);

			let baseClass = 'slds-col slds-size_1-of-7 hover-cursor-pointer';

			if(isSelected) {
				baseClass += ' selected';
			}

			if(isWeekend) {
				baseClass += ' weekend';
			}
			
			weekArray.push({
				date: this.dateToYYYYMMDD(dayDate),
				dayName: dayName,
				dayNumber: dayNumber,
				isWeekend: isWeekend,
				isSelected: isSelected,
				class: baseClass
			});
		}
		
		return weekArray;
	}
	
	// New method to get day name and number separately
	getCompactDayParts(date) {
		try {
			const locale = navigator.language || 'default';
			const weekday = new Intl.DateTimeFormat(locale, { weekday: 'short' }).format(date);
			// Get just the first two characters of the weekday for shorter display
			const shortWeekday = weekday.substring(0, 2);
			// Capitalize first letter
			const dayName = shortWeekday.charAt(0).toUpperCase() + shortWeekday.slice(1);
			const dayNumber = date.getDate();
			
			return { dayName, dayNumber };
		} catch (error) {
			console.error('Error formatting compact date', error);
			return { dayName: '', dayNumber: date.getDate() };
		}
	}

	// Keep the original method for backward compatibility
	getCompactDay(date) {
		const { dayName, dayNumber } = this.getCompactDayParts(date);
		return `${dayName} ${dayNumber}`;
	}

	handleDateSelected(e) {
		// Convert the string date value to a Date object
		const selectedDate = new Date(e.target.value);
		this.processDates(selectedDate);
	}
	
	handlePreviousWeek() {
		const prevWeekDate = new Date(this.component.entryDate);
		prevWeekDate.setDate(prevWeekDate.getDate() - 7);
		this.processDates(prevWeekDate);
	}

	handleToday() {
		this.processDates(this.dateToYYYYMMDD(new Date()));
	}

	handleNextWeek() {
		const nextWeekDate = new Date(this.component.entryDate);
		nextWeekDate.setDate(nextWeekDate.getDate() + 7);
		this.processDates(nextWeekDate);
	}

	// Method to handle day selection
	handleDaySelect(e) {
		// Find the closest parent element with data-day attribute
		const element = e.target.closest('[data-day]');
		if (element) {
			const selectedDate = element.dataset.day;
			this.processDates(selectedDate);
		} else {
			console.error('No element with data-day attribute found');
		}
	}
	
	processDates(date) {
		// console.log('processDates() ::: date', date);
		// Check for unsaved changes and handle them
		this.component.helpers.uxHelper.checkForChanges();
		
		// Set the component to loading state to prevent user interaction
		this.component.helpers.uxHelper.setComponentStateToLoading();

		// console.log('changesMade in processDates(): ', this.component.states.changesMade);
        // console.log('rowsChanged in processDates(): ', this.component.states.rowsChanged);
        // console.log('commutesChanged in processDates(): ', this.component.states.commutesChanged);

		// If there are unsaved changes, save them before changing dates
		if(this.component.states.changesMade) {
			// The dmlHelper.handleSave will handle the entryDate update after save completes
			this.component.helpers.dmlHelper.handleSave(date);
		} else {
			// If no changes, just update the date directly
			this.component.entryDate = date instanceof Date ? date : new Date(date);
		}
	}
	
	getMonthName(date) {
		const monthName = date.toLocaleString('default', { month: 'long' });
		return monthName.charAt(0).toUpperCase() + monthName.slice(1);
	}

	getWeekNumber(date) {
		// ISO week number calculation
		const tempDate = new Date(date);
		const dayNum = tempDate.getUTCDate();
		const dayOfWeek = tempDate.getUTCDay() || 7;
		tempDate.setUTCDate(dayNum + 4 - dayOfWeek);
		const startOfYear = new Date(Date.UTC(tempDate.getUTCFullYear(), 0, 1));
		return Math.ceil((((tempDate - startOfYear) / 86400000) + 1) / 7);
	}

	// Format date for display in Dutch format (e.g., "15 jan 2024")
	formatDateForDisplay(dateString) {
		if (!dateString) return '';
		
		try {
			// Handle both ISO string and date object
			const date = typeof dateString === 'string' ? new Date(dateString) : dateString;
			
			// Check if date is valid
			if (isNaN(date.getTime())) {
				return dateString; // Return original if invalid
			}
			
			// Format in Dutch locale with short month name
			return new Intl.DateTimeFormat('nl-NL', {
				day: 'numeric',
				month: 'short',
				year: 'numeric'
			}).format(date);
		} catch (error) {
			console.error('Error formatting date for display:', error);
			return dateString; // Return original string on error
		}
	}
}