# create the PSQL variable to access the periodic_table database
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"


# this function is run when a valid argument is given
DISP_PROPERTIES() {
  # the elements table contains atomic_number symbol name columns
  PROPERTIES=$($PSQL "select * from properties inner join elements using(atomic_number) where atomic_number=$ATOMIC_NUMBER;") 
  echo $PROPERTIES | while IFS="|" read ATOMIC_NUMBER MASS MELT_PT BOIL_PT TYPE_ID SYMBOL NAME
  do 
    TYPE=$($PSQL "select type from types where type_id=$TYPE_ID")
    echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELT_PT celsius and a boiling point of $BOIL_PT celsius."
  done 
}


INPUT=$1

# check whether input is empty first, then whether input is a number, symbol, or name
if [[ -z $INPUT ]]
then
  echo "Please provide an element as an argument."
elif [[ $INPUT =~ [1-9] || $INPUT == 10 ]]
then
  ATOMIC_NUMBER=$INPUT
  DISP_PROPERTIES

else
  # find atomic number matching the input
  ATOMIC_NUMBER=$($PSQL "select atomic_number from elements where symbol='$INPUT' or name='$INPUT'")

  # check whether input matches any element in the database
  if [[ -z $ATOMIC_NUMBER ]]
  then
    echo "I could not find that element in the database."
  else 
    DISP_PROPERTIES
  fi
fi
