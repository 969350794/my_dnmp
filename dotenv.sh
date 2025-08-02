#!/bin/bash

ENV_FILE=".env"

if [ -f "$ENV_FILE" ]; then
	set -a

	ENV_LINE=""
	ENV_DELI=""
	ENV_MATCH="no"
	ENV_KEY=""
	ENV_VAL=""

	while read -r ENV_LINE
	do
		if [ "$ENV_DELI" != "" ]; then
			if [ "$ENV_LINE" = "$ENV_DELI" ]; then
				if [ "$ENV_VAL" != "" ]; then
					ENV_VAL=${ENV_VAL%??}
				fi
				ENV_DELI=""
				ENV_MATCH="yes"
			else
				ENV_VAL="${ENV_VAL}${ENV_LINE}\n"
			fi
		else
			if [ "$(echo $ENV_LINE | grep -E '=|<<')" != "" ]; then
				if [ $(echo ${ENV_LINE%%<<*} | wc -c) -lt $(echo ${ENV_LINE%%=*} | wc -c) ]; then
					ENV_KEY="${ENV_LINE%%<<*}"
					ENV_VAL=""
					ENV_DELI="${ENV_LINE#*<<}"
					ENV_MATCH="no"
				else
					ENV_KEY="${ENV_LINE%%=*}"
					ENV_VAL="${ENV_LINE#*=}"
					ENV_DELI=""
					ENV_MATCH="yes"
				fi
			fi
		fi

		if [ "$ENV_MATCH" = "yes" ]; then
			if [ "$(echo $ENV_KEY | grep -E '^[a-zA-Z_][a-zA-Z0-9_]*')" != "" ]; then
				eval "$ENV_KEY=\$ENV_VAL"
			fi

			ENV_KEY=""
			ENV_VAL=""
			ENV_MATCH="no"
		fi
	done < $ENV_FILE

	unset ENV_LINE
	unset ENV_DELI
	unset ENV_MATCH
	unset ENV_KEY
	unset ENV_VAL
	set +a
fi