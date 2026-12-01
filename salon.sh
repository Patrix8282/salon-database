#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=salon --tuples-only --no-align -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"

echo -e "Welcome to My Salon, how can I help you?\n"


MAIN_MENU() {

  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi



  AVAILABLE_SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id;")

echo "$AVAILABLE_SERVICES" | while IFS="|" read SERVICE_ID SERVICE_NAME
do
  echo "$SERVICE_ID) $SERVICE_NAME"

done

read SERVICE_ID_SELECTED

if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
then

  MAIN_MENU "I could not find that service. What would you like today?"

  else 
  PICKED_SERVICE=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")

  if [[ -z $PICKED_SERVICE ]]
    then

    MAIN_MENU "I could not find that service. What would you like today?"


  else

    echo -e "\nWhat's your phone number?"
    read CUSTOMER_PHONE

    PHONE_INPUT=$($PSQL "SELECT phone FROM customers WHERE phone = '$CUSTOMER_PHONE'")
    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")

    # if doesnt exist:

    if [[ -z $PHONE_INPUT ]]
    then

      echo -e "\nI don't have a record for that phone number, what's your name?"
      read CUSTOMER_NAME

      
      INSERTING_PHONE_NAME=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")

     

    fi

      echo -e "\nWhat time would you like your $PICKED_SERVICE, $CUSTOMER_NAME?"
      read SERVICE_TIME


      CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
      
      INSERT_DATE=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

      echo -e "\nI have put you down for a $PICKED_SERVICE at $SERVICE_TIME, $CUSTOMER_NAME."


  fi

fi
}




MAIN_MENU