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

	/**
	 * Builds an array of dates for a week starting from Monday
	 * @param {Date} date - The date to start the week from
	 * @returns {Array} Array of objects with date, formatted string, isWeekend, and class
	 */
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
		
		// Dutch day abbreviations - starting with Monday
		const dutchDayAbbreviations = ['Ma', 'Di', 'Wo', 'Do', 'Vr', 'Za', 'Zo'];
		
		// Start with Monday and add 7 days
		for (let i = 0; i < 7; i++) {
			// Create a new date object for each day
			const dayDate = new Date(currentDate);
			
			// Set the date to the correct day of the week
			dayDate.setDate(currentDate.getDate() + mondayOffset + i);
			
			// Get the day of the month (1-31)
			const dayOfMonth = dayDate.getDate();
			
			// Format the string as "Ma 25", "Di 26", etc.
			// Since we're starting with Monday, we can use i directly to index the abbreviations
			const formattedString = `${dutchDayAbbreviations[i]} ${dayOfMonth}`;

			const isWeekend = i >= 5;
			const baseClass = 'slds-col slds-size_1-of-7 registration-cell'; // hover-cursor-pointer
			
			// Add the object with both date and formatted string to the array
			weekArray.push({
				date: dayDate,
				formatted: formattedString,
				isWeekend: isWeekend,
				class: isWeekend ? `${baseClass} is-weekend` : baseClass
			});
		}
		
		return weekArray;
	}

	handleDateSelected(e) {
		// Convert the string date value to a Date object
		const selectedDate = new Date(e.target.value);
		this.processDates(selectedDate);
	}
	
	/**
	 * Gets the Monday of the week containing the given date
	 * @param {Date} date - The date to find the Monday for
	 * @returns {Date} The Monday of that week
	 */
	getMondayOfWeek(date) {
		const targetDate = new Date(date);
		const dayOfWeek = targetDate.getDay();
		
		// Calculate offset to get to Monday
		// If today is Sunday (0), we need to go back 6 days
		// If today is Monday (1), we don't need to change the date
		// If today is Tuesday (2), we need to go back 1 day, etc.
		const mondayOffset = dayOfWeek === 0 ? -6 : 1 - dayOfWeek;
		
		targetDate.setDate(targetDate.getDate() + mondayOffset);
		return targetDate;
	}

	handlePreviousWeek() {
		const prevWeekDate = new Date(this.component.entryDate);
		prevWeekDate.setDate(prevWeekDate.getDate() - 7);
		const mondayOfPrevWeek = this.getMondayOfWeek(prevWeekDate);
		this.processDates(mondayOfPrevWeek);
	}

	handleToday() {
		this.processDates(this.dateToYYYYMMDD(new Date()));
	}

	handleNextWeek() {
		const nextWeekDate = new Date(this.component.entryDate);
		nextWeekDate.setDate(nextWeekDate.getDate() + 7);
		const mondayOfNextWeek = this.getMondayOfWeek(nextWeekDate);
		this.processDates(mondayOfNextWeek);
	}

	processDates(date) {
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

	toggleDatePicker() {
		const dateSelector = this.component.template.querySelector('#date-selector');
		
		if (dateSelector) {
			// Modern browsers support showPicker()
			if (dateSelector.showPicker) {
				dateSelector.showPicker();
			} else {
				// Fallback for older browsers
				dateSelector.focus();
				dateSelector.click();
			}
		} else {
			console.error('Date selector element not found');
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

	/**
	 * Checks if the given week spans two different months
	 * @param {Array} entryWeek - Array of week day objects
	 * @returns {Boolean} True if week spans two different months
	 */
	weekSpansTwoMonths(entryWeek) {
		if (!entryWeek || entryWeek.length === 0) {
			return false;
		}

		// Get the month of the first day (Monday) and last day (Sunday)
		const firstDayMonth = entryWeek[0].date.getMonth();
		const lastDayMonth = entryWeek[entryWeek.length - 1].date.getMonth();

		// If months are different, the week spans two months
		return firstDayMonth !== lastDayMonth;
	}

	// Format date for display in Dutch format (e.g., "15 jan 2024")
	formatDateForDisplay(dateString) {
		if (!dateString) return '';
		
		try {
			const date = new Date(dateString);
			const day = date.getDate();
			const monthNames = [
				'jan', 'feb', 'mrt', 'apr', 'mei', 'jun',
				'jul', 'aug', 'sep', 'okt', 'nov', 'dec'
			];
			const month = monthNames[date.getMonth()];
			const year = date.getFullYear();
			
			return `${day} ${month} ${year}`;
		} catch (error) {
			console.error('Error formatting date:', error);
			return dateString; // Return original string on error
		}
	}

	handleSwitchTimesheet(e) {
		const dateDirection = e.target.dateDirection || e.detail.dateDirection;
		
		console.log('handleSwitchTimesheet() ::: dateDirection', dateDirection);
		console.log('handleSwitchTimesheet() ::: entryDate', this.component.entryDate);
		console.log('handleSwitchTimesheet() ::: timesheetIdPerDayMap', JSON.stringify(Object.fromEntries(this.component.timesheetIdPerDayMap), null, 2));
		
		// Validate inputs
		if (!dateDirection) {
			console.error('DEBUG: No dateDirection provided to handleSwitchTimesheet');
			return;
		}
		
		if (!this.component.entryDate) {
			console.error('DEBUG: No entryDate available in component');
			return;
		}
		
		if (!this.component.timesheetIdPerDayMap || this.component.timesheetIdPerDayMap.size === 0) {
			console.error('DEBUG: No timesheetIdPerDayMap available');
			return;
		}

		const currentDateStr = this.dateToYYYYMMDD(this.component.entryDate);
		console.log('DEBUG: currentDateStr calculated as:', currentDateStr);

		// Convert map entries to array and sort by date
		const sortedDates = Array.from(this.component.timesheetIdPerDayMap.entries())
			.sort((a, b) => a[0].localeCompare(b[0]));
		
		console.log('DEBUG: sortedDates:', JSON.stringify(sortedDates));
		
		// Find index of current date
		const currentIndex = sortedDates.findIndex(([date]) => date === currentDateStr);
		console.log('DEBUG: currentIndex:', currentIndex);
		
		let date;

		if (currentIndex !== -1) {
			if (dateDirection === 'left') {
				// Look for the most recent date before the current date with a null timesheet ID
				console.log('DEBUG: Looking for date to the left (before current)');
				for (let i = currentIndex - 1; i >= 0; i--) {
					console.log(`DEBUG: Checking index ${i}: ${sortedDates[i][0]} -> ${sortedDates[i][1]}`);
					if (sortedDates[i][1] === null) {
						// Found a date with null timesheet ID
						const targetDateStr = sortedDates[i][0];
						// Convert YYYY-MM-DD string back to Date object
						date = targetDateStr;
						console.log('DEBUG: Found left target date:', date);
						break;
					}
				}
			} else if (dateDirection === 'right') {
				// Look for the next date after the current date with a null timesheet ID
				console.log('DEBUG: Looking for date to the right (after current)');
				for (let i = currentIndex + 1; i < sortedDates.length; i++) {
					console.log(`DEBUG: Checking index ${i}: ${sortedDates[i][0]} -> ${sortedDates[i][1]}`);
					if (sortedDates[i][1] === null) {
						// Found a date with null timesheet ID
						const targetDateStr = sortedDates[i][0];
						// Convert YYYY-MM-DD string back to Date object
						date = targetDateStr;
						console.log('DEBUG: Found right target date:', date);
						break;
					}
				}
			}
		} else {
			console.warn('DEBUG: Current date not found in sortedDates. This might indicate a problem.');
		}

		// Special handling for two-month weeks when no timesheets found
		if (!date && this.weekSpansTwoMonths(this.component.entryWeek)) {
			console.log('DEBUG: No date found via null timesheet search, trying two-month week logic');
			const entryDate = new Date(this.dateToYYYYMMDD(this.component.entryDate));
			const entryDayOfWeek = entryDate.getDay(); // 0=Sunday, 1=Monday, etc.
			const entryMonth = entryDate.getMonth();
			
			console.log('DEBUG: entryDate:', entryDate.toISOString());
			console.log('DEBUG: entryDayOfWeek:', entryDayOfWeek);
			console.log('DEBUG: entryMonth:', entryMonth);
			console.log('DEBUG: entryWeek:', JSON.stringify(this.component.entryWeek.map(day => ({
				date: day.date.toISOString(),
				formatted: day.formatted,
				month: day.date.getMonth()
			}))));
			
			if (dateDirection === 'right') {
				// Find first day of different month after entry date
				console.log('DEBUG: Looking for different month to the right');
				for (let i = 0; i < this.component.entryWeek.length; i++) {
					const dayOfWeek = this.component.entryWeek[i].date.getDay();
					const dayMonth = this.component.entryWeek[i].date.getMonth();
					
					if (dayMonth !== entryMonth && (dayOfWeek > entryDayOfWeek || (entryDayOfWeek === 6 && dayOfWeek === 0))) {
						date = this.dateToYYYYMMDD(this.component.entryWeek[i].date);
						console.log('DEBUG: Found right target date:', date);
						break;
					}
				}
			} else if (dateDirection === 'left') {
				if (entryDayOfWeek === 1) {
					// Entry date is Monday - go to previous week
					console.log('DEBUG: Entry date is Monday - going to previous week');
					const prevWeekDate = new Date(this.component.entryDate);
					prevWeekDate.setDate(prevWeekDate.getDate() - 7);
					const mondayOfPrevWeek = this.getMondayOfWeek(prevWeekDate);
					date = this.dateToYYYYMMDD(mondayOfPrevWeek);
					console.log('DEBUG: Previous week Monday:', date);
				} else {
					// Find first day of different month before entry date
					console.log('DEBUG: Looking for different month to the left');
					for (let i = this.component.entryWeek.length - 1; i >= 0; i--) {
						const dayOfWeek = this.component.entryWeek[i].date.getDay();
						const dayMonth = this.component.entryWeek[i].date.getMonth();
						
						if (dayMonth !== entryMonth && (dayOfWeek < entryDayOfWeek || (entryDayOfWeek === 0 && dayOfWeek === 6))) {
							date = this.dateToYYYYMMDD(this.component.entryWeek[i].date);
							console.log('DEBUG: Found left target date:', date);
							break;
						}
					}
				}
			}
		}

		console.log('DEBUG: Final target date determined:', date);

		// Validate the final date before processing
		if (!date) {
			console.error('DEBUG: No valid target date could be determined for timesheet switch');
			// Show user-friendly error message
			this.showErrorToast('Unable to switch timesheet periods. Please try refreshing the page.');
			return;
		}

		// Additional validation: ensure the date is a valid string
		if (typeof date !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(date)) {
			console.error('DEBUG: Invalid date format determined:', date);
			this.showErrorToast('Invalid date calculated. Please try refreshing the page.');
			return;
		}

		console.log('DEBUG: About to call processDates with date:', date);
		this.processDates(date);
	}
	
	showErrorToast(message) {
		// Simple error display - you might want to use a proper toast component
		console.error(message);
		// If you have a toast service available, use it here
	}
}