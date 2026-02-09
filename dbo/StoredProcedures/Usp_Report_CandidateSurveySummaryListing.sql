CREATE PROCEDURE [Usp_Report_CandidateSurveySummaryListing]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 30-03-2017
-- Description	: Get summary of candidate completed survey. 
-- Parameters	: Exec [Usp_Report_CandidateSurveySummaryListing]  1,20,0,'','',3,235
-- =============================================
--DECLARE
@PageNo    INT      = 1,
@PageSize  INT      = 100,
@UserID    INT      = 0,
@StartDate DATETIME = NULL,
@EndDate   DATETIME = NULL,
@flag      INT      = 0,
@LoginID	 INT		= 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@PageSize = 0)
                 BEGIN
                     SELECT @PageSize = COUNT(0)
                     FROM ClientMaturity;
                 END;
             DECLARE @firstRecord INT, @ActionTaken INT= 0;
             SET @firstRecord = (@pageNo - 1) * @pageSize;
             IF(@StartDate IS NULL
                OR @StartDate = '')
                 BEGIN
                     SET @StartDate = CAST('1753-1-1' AS DATETIME);
                 END;
             IF(@EndDate IS NULL
                OR @EndDate = '')
                 BEGIN
                     SET @EndDate = GETDATE();
                 END;
             IF @flag = 1
                 BEGIN
                     SET @ActionTaken = 3;
                 END;
             ELSE
             IF @flag = 2
                 BEGIN
                     SET @ActionTaken = 5;
                 END;
             ELSE
             IF @flag = 3
                 BEGIN
                     SET @ActionTaken = 7;
                 END;
             ELSE
                 BEGIN
                     SET @ActionTaken = 0;
                 END;

		   DECLARE @TempUserList TABLE(uSERiD INT)
			  
		  
		  IF OBJECT_ID('TEMPDB..#T')IS NOT NULL
			 BEGIN
				  DROP TABLE #T
			 END 


		  IF EXISTS (SELECT 1 FROM UserMaster WHERE RoleID IN (2,8,14) AND UserID = @LoginID )
			 BEGIN
				;WITH q
				  AS (
					  SELECT *
					  FROM UserReportAuthority
					  WHERE ParentUserID = @LoginID -- this condition defines the ultimate ancestors in your chain, change it as appropriate
			
					  UNION ALL
			
					  SELECT m.*
					  FROM UserReportAuthority m
					  JOIN q ON m.ParentUserID = q.UserID
					  )
				    INSERT @TempUserList(uSERiD)
				    SELECT m.UserID
					   FROM (
							SELECT q.UserID
							FROM q			
							UNION			
							SELECT @LoginID
							) m
						INNER JOIN UserMaster um ON um.UserID = m.UserID
						WHERE um.IsActive = 1

				END
			ELSE
				BEGIN
				    SET @LoginID = NULL
				END



		 -- SELECT * FROM @TempUserList 

---------------For Count On Tab------------------------------------

Select 
		'SubmissionCount' =  (Select distinct Count(1) OVER()
							From CandidateRepliedWith CRW WITH(NOLOCK) 
								INNER JOIN SurveyQuestionAction SQA WITH(NOLOCK) 
									   ON SQA.SurveyQuestionID = CRW.SurveyQuestionID
								--INNER JOIN Selection S WITH(NOLOCK) 
								--	   ON  S.CandidateID = CRW.CandidateID
							Where SQA.ActionID = 3 
							AND (((@USERID IS NULL
							   OR @USERID = 0)
							  AND 1 = 1)
							 OR ((@USERID IS NOT NULL
								 AND @USERID > 0)
								AND CRW.UserID = @UserID))

							AND (((@LoginID IS NULL
							   OR @LoginID = 0)
							  AND 1 = 1)
							 OR ((@LoginID IS NOT NULL
								 AND @LoginID > 0)
								AND CRW.UserID in (SELECT uSERiD FROM @TempUserList ))) 

							AND CAST( CRW.RepliedDate AS DATE) 
									BETWEEN  CAST(ISNULL(@StartDate, CRW.RepliedDate) AS DATE)
											AND CAST(ISNULL(@EndDate,CRW.RepliedDate) AS DATE)
							AND CRW.UserID IS NOT NULL Group By UserID,CRW.CandidateID), --  S.RequirementID),
		'InterviewCount' =  (Select distinct Count(1) OVER() 
							From CandidateRepliedWith CRW inner join SurveyQuestionAction SQA 
								     ON SQA.SurveyQuestionID = CRW.SurveyQuestionID
							--INNER JOIN Selection S WITH(NOLOCK) 
							--		ON  S.CandidateID = CRW.CandidateID
							Where SQA.ActionID = 5
							AND (((@USERID IS NULL
							   OR @USERID = 0)
							  AND 1 = 1)
							 OR ((@USERID IS NOT NULL
								 AND @USERID > 0)
								AND CRW.UserID = @UserID))

							AND (((@LoginID IS NULL
							   OR @LoginID = 0)
							  AND 1 = 1)
							 OR ((@LoginID IS NOT NULL
								 AND @LoginID > 0)
								AND CRW.UserID in (SELECT uSERiD FROM @TempUserList ))) 

							AND CAST( CRW.RepliedDate AS DATE) 
									BETWEEN  CAST(ISNULL(@StartDate, CRW.RepliedDate) AS DATE)
											AND CAST(ISNULL(@EndDate, CRW.RepliedDate) AS DATE)
							AND CRW.UserID IS NOT NULL Group By UserID,CRW.CandidateID),-- S.RequirementID),
		'HiredCount' =  (Select distinct Count(1) OVER() 
							From CandidateRepliedWith CRW inner join SurveyQuestionAction SQA 
								     ON SQA.SurveyQuestionID = CRW.SurveyQuestionID
							--INNER JOIN Selection S WITH(NOLOCK) 
							--		ON  S.CandidateID = CRW.CandidateID
							Where SQA.ActionID = 7
							AND (((@USERID IS NULL
							   OR @USERID = 0)
							  AND 1 = 1)
							 OR ((@USERID IS NOT NULL
								 AND @USERID > 0)
								AND CRW.UserID = @UserID))

							AND (((@LoginID IS NULL
							   OR @LoginID = 0)
							  AND 1 = 1)
							 OR ((@LoginID IS NOT NULL
								 AND @LoginID > 0)
								AND CRW.UserID in (SELECT uSERiD FROM @TempUserList ))) 

							AND SQA.SurveyQuestionID <> 13
							AND CAST( CRW.RepliedDate AS DATE) 
									BETWEEN  CAST(ISNULL(@StartDate, CRW.RepliedDate) AS DATE)
											AND CAST(ISNULL(@EndDate, CRW.RepliedDate) AS DATE)
							AND CRW.UserID IS NOT NULL Group By UserID,CRW.CandidateID) -- S.RequirementID)

----------------------------------End---------------------------------


		   
             ---- DECLARE @USERID INT = 0, @StartDate Datetime = '2017-03-01', @EndDate Datetime = '2017-03-29'
             DECLARE @S VARCHAR(MAX)= '', @listStr VARCHAR(MAX)= '', @listStrCol VARCHAR(MAX)= '';
             IF OBJECT_ID('tempdb..#T') IS NOT NULL
                 BEGIN
                     DROP TABLE #T;
                 END;

             WITH T
                  AS (SELECT DISTINCT
                             UM.UserID,
                             UM.DisplayUserName,
                             SQ.SurveyQuestionID,
                             SQ.QuestionText AS QuestionText,
                             CASE
                                 WHEN SOA.OfferedAnswerText LIKE '%No%'
                                 THEN 'No'
                                 ELSE 'Yes'
                             END AS SurveyAnswer,
                             --CRW.SurveyOfferedAnswerID
                             SOA.OfferedAnswerText,
                             SOA.CreatedBy,
                             AM.ActionID,
                             AM.ActionName AS SurveyAction,
                             CRW.RepliedDate AS SurveyDate
                      FROM dbo.CandidateRepliedWith AS CRW WITH (NOLOCK)
                           INNER JOIN dbo.UserMaster AS um WITH (NOLOCK) ON CRW.UserID = UM.UserID
                           INNER JOIN dbo.SurveyQuestion AS SQ WITH (NOLOCK) ON CRW.SurveyQuestionID = SQ.SurveyQuestionID
                           INNER JOIN dbo.SurveyOfferedAnswer AS SOA WITH (NOLOCK) ON CRW.SurveyOfferedAnswerID = SOA.SurveyOfferedAnswerID
                                                                                      AND SQ.SurveyQuestionID = SOA.SurveyQuestionID
                           INNER JOIN [dbo].[SurveyQuestionAction] AS SQA WITH (NOLOCK) ON SQA.SurveyQuestionID = SQ.SurveyQuestionID
                           INNER JOIN DBO.ActionMaster AS AM WITH (NOLOCK) ON AM.ActionID = SQA.ActionID
                           INNER JOIN Selection AS S WITH (NOLOCK) ON S.CandidateID = CRW.CandidateID
                      WHERE
					 (((@USERID IS NULL
							   OR @USERID = 0)
							  AND 1 = 1)
							 OR ((@USERID IS NOT NULL
								 AND @USERID > 0)
								AND CRW.UserID = @UserID))

					AND (((@LoginID IS NULL
							   OR @LoginID = 0)
							  AND 1 = 1)
							 OR ((@LoginID IS NOT NULL
								 AND @LoginID > 0)
							AND CRW.UserID in (SELECT uSERiD FROM @TempUserList ))) 
                          AND CAST(CRW.RepliedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
                          AND (((@ActionTaken = 0)
                                AND 1 = 1)
                                OR ((@ActionTaken > 0)
                                    AND AM.ActionID = @ActionTaken)))
                  SELECT UserID,
                         DisplayUserName,
                         QuestionText,
                         SurveyAnswer,
                         ('Q'+LTRIM(STR(SurveyQuestionID))+''+SurveyAnswer) Questions,
                         SurveyAction,
                         COUNT(1) ANSCOUNT,
                         SUM(COUNT(1)) OVER(PARTITION BY surveyanswer,
                                                         DisplayUserName,
                                                         ActionID ORDER BY surveyanswer,
                                                                           DisplayUserName,
                                                                           ActionID) TotalUserWiseAnswer
                  INTO #T
                  FROM T
				    --WHERE T.UserID in (SELECT uSERiD FROM @TempUserList )
                  GROUP BY UserID,
                           DisplayUserName,
                           QuestionText,
                           SurveyAnswer,
                           SurveyQuestionID,
                           SurveyAction,
                           ActionID
                  ORDER BY DisplayUserName,
                           ActionID,
                           QuestionText,
                           SurveyAnswer;



		  IF EXISTS(SELECT 1 from #T)
			 BEGIN

				 SELECT @listStrCol = @listStrCol+'ISNULL(['+Questions+'],0) as ['+Questions+'],'
				    FROM
				    (
					   SELECT DISTINCT
							Questions
					   FROM #T
				    ) A;
				    SELECT @listStr = @listStr+'['+Questions+'],'
				    FROM
				    (
					   SELECT DISTINCT
							Questions
					   FROM #T
				    ) A;
				    SELECT @listStrCol = LEFT(@listStrCol, LEN(@listStrCol) - 1);
				    SELECT @listStr = LEFT(@listStr, LEN(@listStr) - 1);
				    SELECT @S = 'SELECT SurveyAction, UserID, DisplayUserName, '+@listStrCol+', Count(1) over() as TotalCount
										FROM (
										  SELECT UserID, DisplayUserName, Questions,  SurveyAction, ANSCOUNT FROM #T
									  )AS E PIVOT
									  (
										  MIN(ANSCOUNT) for Questions in ( '+@listStr+')
									  )
									  AS EE ORDER BY DisplayUserName OFFSET '+LTRIM(STR(@firstRecord))+'ROWS FETCH  NEXT '+LTRIM(STR(@pageSize))+'ROWS ONLY OPTION (RECOMPILE)';
				    --PRINT(@S);
				    EXEC (@S);
			 END

         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

