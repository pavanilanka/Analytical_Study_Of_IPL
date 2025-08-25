SELECT * FROM ipldatadb.ipl;
#Q1. Team with most wins
SELECT * FROM ipl;
SELECT winner, COUNT(*) AS wins
FROM IPL
GROUP BY winner
ORDER BY wins DESC
LIMIT 1;

#Q2. Player with most 'Player of the Match' awards
SELECT player_of_match, COUNT(*) AS awards
FROM IPL
GROUP BY player_of_match
ORDER BY awards DESC
LIMIT 1;

#Q3. City hosting most matches
SELECT city, COUNT(*) AS matches_hosted
FROM IPL
GROUP BY city
ORDER BY matches_hosted DESC
LIMIT 1;

#Q4. Highest win by runs (defending)
SELECT winner, result_margin
FROM IPL
WHERE result = 'runs'
ORDER BY result_margin DESC
LIMIT 1;

#Q5. Highest win by wickets (chasing)
SELECT winner, result_margin
FROM IPL
WHERE result = 'wickets'
ORDER BY result_margin DESC
LIMIT 1;

#Q6. Matches won by toss winners
SELECT COUNT(*) AS toss_and_match_wins
FROM IPL
WHERE winner = toss_winner;

#Q7. Matches decided by runs vs wickets
SELECT result, COUNT(*) AS total
FROM IPL
WHERE result IN ('runs', 'wickets')
GROUP BY result;

#Q8. Top 5 venues by match count
SELECT venue, COUNT(*) AS matches
FROM IPL
GROUP BY venue
ORDER BY matches DESC
LIMIT 5;

#Q9. Total matches won by each team
SELECT winner, COUNT(*) AS wins
FROM IPL
GROUP BY winner
ORDER BY wins DESC;

#Q10. Toss decision (bat/field) leading to more wins
SELECT toss_decision, COUNT(*) AS wins
FROM IPL
WHERE toss_winner = winner
GROUP BY toss_decision
ORDER BY wins DESC;

#Q11. Matches won by more than 50 runs
SELECT id, winner, result_margin
FROM IPL
WHERE result = 'runs' AND result_margin > 50
ORDER BY result_margin DESC;

#Q12. Matches with 1-run or 1-wicket victory
SELECT id, winner, result, result_margin
FROM IPL
WHERE (result = 'runs' AND result_margin = 1)
   OR (result = 'wickets' AND result_margin = 1);

#Q13. Matches played by each team
SELECT team, COUNT(*) AS matches_played
FROM (
    SELECT team1 AS team FROM IPL
    UNION ALL
    SELECT team2 AS team FROM IPL
) AS all_teams
GROUP BY team
ORDER BY matches_played DESC;

#Q14. Most wins after choosing to bat first
SELECT winner, COUNT(*) AS wins
FROM IPL
WHERE toss_winner = winner AND toss_decision = 'bat'
GROUP BY winner
ORDER BY wins DESC;

#Q15. Toss winners who also won match (percentage)
SELECT 
    (COUNT(*)*100.0 / (SELECT COUNT(*) FROM IPL ))AS toss_win_match_win_percent
FROM IPL
WHERE toss_winner = winner;

#Q16. Matches with no result or tie
SELECT id, winner, result
FROM IPL
WHERE result NOT IN ('runs', 'wickets');

#Q17. Top 5 ‘Player of the Match’ winners
SELECT player_of_match, COUNT(*) AS awards
FROM IPL
GROUP BY player_of_match
ORDER BY awards DESC
LIMIT 5;

#Q18. Wins when batting first vs chasing
SELECT
    toss_decision,
    COUNT(*) AS wins
FROM IPL
WHERE toss_winner = winner
GROUP BY toss_decision;

#Q19. Team with most wins at a specific venue (e.g., Mumbai)
SELECT winner, COUNT(*) AS wins
FROM IPL
WHERE venue LIKE '%Mumbai%'
GROUP BY winner
ORDER BY wins DESC;

#Q20. Team with most wins against specific opponent (e.g., vs RCB)
SELECT winner, COUNT(*) AS wins
FROM IPL
WHERE (team1 = 'Royal Challengers Bangalore' OR team2 = 'Royal Challengers Bangalore')
  AND winner != 'NA'
  AND winner != ''
GROUP BY winner
ORDER BY wins DESC;

