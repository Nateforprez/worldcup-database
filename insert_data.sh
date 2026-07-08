#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
echo $($PSQL "TRUNCATE TABLE games, teams;")
#year,round,winner,opponent,winner_goals,opponent_goals
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS 
do 
  if [[ $YEAR != "year" ]]
  then 
    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")
    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")
    #check if winner id exists 
    if [[ -z $WINNER_ID ]] 
    then 
      INSERT_INTO_WINNER=$($PSQL "INSERT INTO teams(name) VALUES('$WINNER')")
      if [[ $INSERT_INTO_WINNER == "INSERT 0 1" ]]
      then 
        echo $WINNER was added to teams 
      fi
      WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")
    fi 
    #check if opponent id exists 
    if [[ -z $OPPONENT_ID ]]
    then 
      INSERT_INTO_OPPONENT=$($PSQL "INSERT INTO teams(name) VALUES('$OPPONENT')")
      if [[ $INSERT_INTO_OPPONENT == "INSERT 0 1" ]] 
      then 
        echo $OPPONENT was added to teams 
      fi 
      OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")
    fi 

    #add the rest of the data into the games table 
    INSERT_INTO_GAME=$($PSQL "INSERT INTO games(
    year, round, winner_id, opponent_id, winner_goals, opponent_goals
    ) 
    VALUES(
    $YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS
    )")
    if [[ $INSERT_INTO_GAME == "INSERT 0 1" ]]
    then
      echo Successfully inserted $YEAR $ROUND: $WINNER: $WINNER_GOALS vs $OPPONENT: $OPPONENT_GOALS, 
    fi 


  fi 
done 





