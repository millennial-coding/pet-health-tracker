#!/bin/bash

# ==============================================================================
# PROJECT: Vanguard Health Tracker
# VERSION: 1.1.0
# ==============================================================================

# --- CONFIGURATION VARIABLES ---

SUBJECT_NAME="Sasha"
DATA_DIR="./data"
LOGFILE="$DATA_DIR/health.log"
JOURNAL_FILE="$DATA_DIR/journal.log"
DOSE_INTERVAL=8 # hours between doses

while true; do
	clear
	echo "===================================================="
	echo "    VANGUARD HEALTH SYSTEM: $SUBJECT_NAME"
	echo "===================================================="

	# Feature 1: Next dose calculation
	LAST_ENTRY=$(grep -i "medication" "$LOGFILE" 2>/dev/null | tail -n 1)
	if [[ -n "$LAST_ENTRY" ]]; then
		LAST_TIME=$(echo "$LAST_ENTRY" | cut -d '[' -f 2 | cut -d ']' -f 1)
		NEXT_DOSE=$(date -d "$LAST_TIME + $DOSE_INTERVAL hours" "+%d-%m-%Y %H:%M:%S" 2>/dev/null)
		echo "NEXT DOSE DUE: $NEXT_DOSE"
	else
		echo "STATUS: No medication history found."
	fi
	echo "----------------------------------------------------"
	echo "1) Log dose (NOW)"
	echo "2) Log dose (RETROACTIVE)"
	echo "3) Edit log file (MANUAL)"
	echo "4) View full history"
	echo "5) Add journal entry (Nutrition/notes)"
	echo "6) View journal history"
	echo "7) EXIT"
	read -p "Select an option [1-7]: " OPTION

		case $OPTION in
			1)
				TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
				echo "[$TIMESTAMP] Medication administered (Live)" >> "$LOGFILE"
				echo "Logged: $TIMESTAMP"
				sleep 1
				;;
			2) 
				echo "Enter time (e.g., '2 hours ago' or 'YYYY-MM-DD HH:MM'):"
				    read -p ">> " USER_TIME
				    
				    # Test if the date command works to prevent future empty entries
				    TIMESTAMP=$(date -d "$USER_TIME" "+%Y-%m-%d %H:%M:%S" 2>/dev/null)
				
				    if [[ -z "$TIMESTAMP" ]]; then
				        echo "ERROR: Invalid format. Nothing logged."
				    else                
				        echo "[$TIMESTAMP] Medication administered. (Retroactive)" >> "$LOGFILE"
				        sort -o "$LOGFILE" "$LOGFILE"
				        echo "Logged and sorted: $TIMESTAMP"
				    fi
				    sleep 1
				    ;;
			3)	
				echo "Opening $LOGFILE in micro..."
				sleep 1
				micro "$LOGFILE"
				# Re-sort after manual edit just in case
				sort -o "$LOGFILE" "$LOGFILE"
				;;

			4)
				clear
				echo "--- Full History ---"
				if [ -s "$LOGFILE" ]; then
					cat "$LOGFILE"
				else
					echo "Log file is currently empty."
				fi
				echo ""
				read -p "Press enter to return to menu..."
				;;

			5) 
				echo "--- Add Journal Entry ($SUBJECT_NAME) ---"
				read -p "Enter note (Nutrition/Behavior/Health): " JOURNAL_ENTRY
				if [[ -z "$JOURNAL_ENTRY" ]]; then
					echo "Error: Entry was empty. Nothing saved."
				else
					TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
					echo "[$TIMESTAMP] $JOURNAL_ENTRY" >> "$JOURNAL_FILE"
					echo "Successfully logged to journal."
				fi
				sleep 1
				;;
				
			6)
				clear
				echo "--- ${SUBJECT_NAME}'s Journal History ---" 
				if [ -s "$JOURNAL_FILE" ]; then
					tail -n 10 "$JOURNAL_FILE"
				else
					echo "Journal is currently empty."
				fi
				echo ""
				read -p "Press enter to return to menu..."
				;;

			7)
				echo "Exiting Medication Manager..."
				sleep 1
				exit 0
				;;
				
			*)
				echo "Invalid option. Returning to menu."
				sleep 1
				;;
		esac
	done
