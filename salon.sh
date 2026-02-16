#!/bin/bash
# PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"
PSQL="psql --username=freecodecamp --dbname=salon -tA -c"

IFS=' '
SERVICES_RES=$($PSQL "SELECT * FROM services")
echo -e "\n~~~~~ MY SALON ~~~~~\n"

BOOK_SERVICE()
{
  # read phone num
  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")
  if [[ -z $CUSTOMER_NAME ]]
  then
    echo -e "\nI don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME

    # insert new customer info
    INSERT_CUSTOMER_RES=$($PSQL "INSERT INTO customers(phone,name) VALUES('$CUSTOMER_PHONE','$CUSTOMER_NAME') RETURNING customer_id")
    # CUSTOMER_ID=$INSERT_CUSTOMER_RES | sed 's/^INSERT 0 1//' | tr -d '\n'
  fi

  # ask for booking time
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$1")
  echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
  read SERVICE_TIME

  # add to appointment
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE name='$CUSTOMER_NAME'")
  APPOINT_RES=$($PSQL "INSERT INTO appointments(customer_id,service_id,time) VALUES($CUSTOMER_ID,$1,'$SERVICE_TIME')")
  echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
}

MAIN_MENU()
{
  # print title
  echo -e $1
  # print services
  echo $SERVICES_RES | while IFS="|" read SERVICE_ID NAME
  do
    echo "$SERVICE_ID) $NAME"
  done

  # read input
  read SERVICE_ID_SELECTED
  case $SERVICE_ID_SELECTED in
    1) BOOK_SERVICE $SERVICE_ID_SELECTED ;;
    2) BOOK_SERVICE $SERVICE_ID_SELECTED ;;
    3) BOOK_SERVICE $SERVICE_ID_SELECTED ;;
    4) BOOK_SERVICE $SERVICE_ID_SELECTED ;;
    5) BOOK_SERVICE $SERVICE_ID_SELECTED ;;
    *) MAIN_MENU "\nI could not find that service. What would you like today?" ;;
  esac
}

MAIN_MENU "Welcome to My Salon, how can I help you?\n"
