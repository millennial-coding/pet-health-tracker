#!/bin/bash

# ==============================================================================
# PROJECT: Vanguard Health Tracker
# VERSION: 2.0.0
# ==============================================================================

CONFIG_FILE="./.vanguard_config"

# Setup wizard
run_setup() { 
	echo "===================================================="
	echo "      VANGUARD HEALTH TRACKER: INITIAL SETUP"
	echo "===================================================="
	read -p "Enter your pet's name: " SUBJECT_NAME
	read -p "Enter medication name: " MED_NAME
	read -p "Dose interval (in hours): " DOSE_INTERVAL
	read -p "Grace period before 'OVERDUE' (in minutes): " GRACE_PERIOD

	# Save to config file
	echo "SUBJECT_NAME=\"$SUBJECT_NAME\"" > "$CONFIG_FILE"
	echo "MED_NAME=\"$MED_NAME\"" >> "$CONFIG_FILE"
	echo "DOSE_INTERVAL=$DOSE_INTERVAL" >> "$CONFIG_FILE"
	echo "GRACE_PERIOD=$GRACE_PERIOD" >> "$CONFIG_FILE"
	echo "DATA_DIR=\"./data\"" >> "$CONFIG_FILE"

	mkdir -p "./data"
	echo "Setup complete! Configuration saved to $CONFIG_FILE"
	sleep 2
}

if [[ ! -f "$CONFIG_FILE" ]]; then
	run_setup
fi

# Load variables
source "$CONFIG_FILE"
LOGFILE="$DATA_DIR/health.log"
JOURNAL_FILE="$DATA_DIR/journal.log"

while true; do
	clear
	echo "===================================================="
	echo "   VANGUARD HEALTH TRACKER v2.0.0: $SUBJECT_NAME"
	echo "===================================================="

	# Feature 1: Next dose calculation
	LAST_ENTRY=$(grep -i "medication" "$LOGFILE" 2>/dev/null | sed 's/^[[:space:]]*//' | sort | tail -n 1)
	if [[ -n "$LAST_ENTRY" ]]; then
		# Extract timestamp string
		LAST_TIME=$(echo "$LAST_ENTRY" | cut -d '[' -f 2 | cut -d ']' -f 1)

		# 1. Convert the log time to a Unix Timestamp (seconds since 1970)
		# 2. Add the interval in seconds (8 hours * 3600)
		# 3. Convert back to the display format
		LAST_UNIX=$(date -d "$LAST_TIME" +%s)
		NEXT_UNIX=$(( LAST_UNIX + (DOSE_INTERVAL * 3600) ))
		NEXT_DOSE=$(date -d "@$NEXT_UNIX" "+%d-%m-%Y %H:%M:%S")
		
		echo "NEXT DOSE DUE: $NEXT_DOSE"

		CURRENT_UNIX=$(date +%s)
		GRACE_SECONDS=$(( GRACE_PERIOD * 60 ))
		THRESHOLD=$(( NEXT_UNIX + GRACE_SECONDS ))
		
		if [ "$CURRENT_UNIX" -gt "$THRESHOLD" ]; then
		    # Worst case: Past due time AND grace period
		    echo -e "\e[31mSTATUS: OVERDUE\e[0m"
		elif [ "$CURRENT_UNIX" -gt "$NEXT_UNIX" ]; then
		    # Middle case: Past due time, but still within grace period
		    echo -e "\e[33mSTATUS: DUE NOW (Grace period active)\e[0m"
		else
		    # Best case: Future dose
		    echo "STATUS: On Track"
		fi
		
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
				echo "--- Full History: $SUBJECT_NAME ---"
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
