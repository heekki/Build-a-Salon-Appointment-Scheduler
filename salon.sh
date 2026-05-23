#!/bin/bash
PSQL="psql -X --username=freecodecamp --dbname=salon --no-align --tuples-only -c"
echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "Welcome to My Salon, how can I help you?\n"

MAIN_MENU(){
  if [[ $1 ]]
  then
    echo -e "\n$1\n"
  fi
  
  OUT_SERVICES="$($PSQL "select service_id, name from services")"
  MAX_SERVICES="$($PSQL "select max(service_id) from services")"
  echo "$OUT_SERVICES" | while IFS="|" read S_ID S_NAME
  do
    echo "$S_ID) $S_NAME"
  done
  read SERVICE_ID_SELECTED
  if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
  then
    MAIN_MENU "male ka ser"
  elif [[ $SERVICE_ID_SELECTED -le 0 || $SERVICE_ID_SELECTED -gt $MAX_SERVICES ]]
  then
    MAIN_MENU "Please pick the correct service number"
  else
    #ask phone number
    echo -e "\nWhat's your phone number?"
    read CUSTOMER_PHONE
    CHECK_CUSTOMER_PHONE="$($PSQL "select phone from customers where phone = '$CUSTOMER_PHONE'")"
    #if phone number is non-existent
    if [[ -z $CHECK_CUSTOMER_PHONE ]] 
    then
      #get customer name
      echo -e "\nI don't have a record for that phone number, what's your name?"
      read CUSTOMER_NAME
      INSERT_CUSTOMER_NAME="$($PSQL "insert into customers(name, phone) values('$CUSTOMER_NAME', '$CUSTOMER_PHONE')")"
    fi
    GET_CUSTOMER_ID="$($PSQL "select customer_id from customers where phone = '$CUSTOMER_PHONE'")"
    GET_CUSTOMER_NAME="$($PSQL "select name from customers where phone ='$CUSTOMER_PHONE'")"
    echo -e "\nWhat time would you like your cut, $GET_CUSTOMER_NAME?"
    read SERVICE_TIME
    GET_SERVICE_TIME="$($PSQL "insert into appointments(time, customer_id, service_id) values('$SERVICE_TIME', $GET_CUSTOMER_ID, $SERVICE_ID_SELECTED)")"
    echo -e "\nI have put you down for a cut at $SERVICE_TIME, $GET_CUSTOMER_NAME."
    
  fi
}

MAIN_MENU