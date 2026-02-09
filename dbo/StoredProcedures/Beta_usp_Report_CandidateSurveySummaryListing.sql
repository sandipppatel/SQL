CREATE PROCEDURE [Beta_usp_Report_CandidateSurveySummaryListing]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 30-03-2020
-- Description	: Get summary of candidate completed survey. 
-- Parameters	: Exec [Beta_usp_Report_CandidateSurveySummaryListing]  1,20,NULL,'2022-07-01','2022-07-30',4,1340,1,NULL
-- =============================================
--DECLARE
@PageNo    INT= 1,
@PageSize  INT= 100,
@UserID    INT= 0,
@StartDate DATETIME = NULL,
@EndDate   DATETIME = NULL,
@Flag      INT= 0,
@LoginID INT = 0
,@CompanyID TINYINT=0
,@RangamCaresRepID INT=0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

			 DECLARE @LoggedInRole INT=0
             DECLARE @firstRecord INT, @ActionTaken INT= 0;             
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
				IF @flag = 4
                 BEGIN
                     SET @ActionTaken = 15;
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


		  CREATE TABLE #tblUserID(UserID INT,RoleID INT)
		SELECT TOP 1 @LoggedInRole=RoleID FROM UserRoles WITH(NOLOCK) WHERE RoleID in(1,5,6,17,2) -- Sweta - 22 Feb added account manager role -- Karl was not able to see all the data
			AND UserID=@LoginID			
			
		IF(@UserID=0 OR @UserID IS NULL)
				BEGIN
					WITH UserReporting AS (
						SELECT ReportAuthorityID, UserID, ParentUserID
						FROM UserReportAuthority WITH (NOLOCK) 
							WHERE ParentUserID = @UserID -- this condition defines the ultimate ancestors in your chain, change it as appropriate
						UNION ALL
							SELECT m.ReportAuthorityID, m.UserID, m.ParentUserID
							FROM UserReportAuthority m WITH (NOLOCK) 
							JOIN UserReporting ON m.ParentUserID = UserReporting.UserID
						)
						INSERT INTO #tblUserID
						Select UserID,RoleID FROM
						(SELECT UR.UserID,um.RoleID
							FROM UserReporting UR WITH (NOLOCK) 
							inner join UserMaster UM ON um.UserID=UR.UserID
						UNION 
							select @LoginID,@LoggedInRole)m
				END
			ELSE IF @LoggedInRole NOT IN(1,5,6,17)
				BEGIN
					INSERT INTO #tblUserID
					SELECT um.UserID,um.RoleID
						FROM UserMaster UM WITH (NOLOCK) WHERE um.UserID=@UserID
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
							Where SQA.CompanyID=@CompanyID AND  SQA.ActionID = 3 							
							AND ((@LoggedInRole NOT IN(1,5,6,17) AND CRW.UserID IN( SELECT UserID FROM #tblUserID))
							  or(@LoggedInRole  IN(1,5,6,17,2) AND 1=1)) -- Sweta - 22 Feb added account manager role -- Karl was not able to see all the data
									AND CRW.UserID = CASE 
											WHEN @UserID > 0
												THEN @UserID
											ELSE CRW.UserID
											END 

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
							AND ((@LoggedInRole NOT IN(1,5,6,17) AND CRW.UserID IN( SELECT UserID FROM #tblUserID))
							  or(@LoggedInRole  IN(1,5,6,17,2) AND 1=1)) -- Sweta - 22 Feb added account manager role -- Karl was not able to see all the data
									AND CRW.UserID = CASE 
											WHEN @UserID > 0
												THEN @UserID
											ELSE CRW.UserID
											END 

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
							AND ((@LoggedInRole NOT IN(1,5,6,17) AND CRW.UserID IN( SELECT UserID FROM #tblUserID))
							  or(@LoggedInRole  IN(1,5,6,17,2) AND 1=1)) -- Sweta - 22 Feb added account manager role -- Karl was not able to see all the data
									AND CRW.UserID = CASE 
											WHEN @UserID > 0
												THEN @UserID
											ELSE CRW.UserID
											END  

							AND SQA.SurveyQuestionID <> 13
							AND CAST( CRW.RepliedDate AS DATE) 
									BETWEEN  CAST(ISNULL(@StartDate, CRW.RepliedDate) AS DATE)
											AND CAST(ISNULL(@EndDate, CRW.RepliedDate) AS DATE)
							AND CRW.UserID IS NOT NULL Group By UserID,CRW.CandidateID), -- S.RequirementID)
			'RangamCaresCount'=(Select distinct Count(1) OVER() 
							From CandidateRepliedWith CRW inner join SurveyQuestionAction SQA 
								     ON SQA.SurveyQuestionID = CRW.SurveyQuestionID
							 INNER JOIN Selection AS S WITH (NOLOCK) ON S.CandidateID = CRW.CandidateID
							LEFT JOIN RCCaseMaster RCM ON  RCM.CaseMasterID=CRW.CaseMasterID
					     LEFT JOIN UserMaster UM ON UM.UserID=RCM.RCTeamMemberID 
						 LEFT JOIN RequirementMaster AS RM WITH(NOLOCK) ON S.RequirementID=RM.RequirementID
						   Left JOIN ClientHolding CH WITH (NOLOCK) ON CH.ClientID = RM.ClientID
							Left JOIN UserMaster RangamCaresUser WITH (NOLOCK) ON CH.RangamCareID= RangamCaresUser.UserID
							
							Where SQA.ActionID = 15
							AND ((@LoggedInRole NOT IN(1,5,6,17) AND CRW.UserID IN( SELECT UserID FROM #tblUserID))
							  or(@LoggedInRole  IN(1,5,6,17,2) AND 1=1)) -- Sweta - 22 Feb added account manager role -- Karl was not able to see all the data
									AND (CRW.UserID = CASE 
											WHEN @RangamCaresRepID > 0
												THEN @RangamCaresRepID
											ELSE ISNULL(UM.UserID,RangamCaresUser.UserID)
											END )

											AND CRW.UserID=ISNULL(UM.UserID,RangamCaresUser.UserID)

							AND CAST( CRW.RepliedDate AS DATE) 
									BETWEEN  CAST(ISNULL(@StartDate, CRW.RepliedDate) AS DATE)
											AND CAST(ISNULL(@EndDate, CRW.RepliedDate) AS DATE)
							AND (UM.UserID IS NOT NULL OR RangamCaresUser.UserID IS NOT NULL ) 
							Group By UM.UserID,RangamCaresUser.UserID,CRW.CandidateID)-- S.RequirementID),

----------------------------------End---------------------------------

		   
             ---- DECLARE @USERID INT = 0, @StartDate Datetime = '2017-03-01', @EndDate Datetime = '2017-03-29'
             DECLARE @S VARCHAR(MAX)= '', @listStr VARCHAR(MAX)= '', @listStrCol VARCHAR(MAX)= '';
             IF OBJECT_ID('tempdb..#T') IS NOT NULL
                 BEGIN
                     DROP TABLE #T;
                 END;

		CREATE TABLE #T(UserID INT,
		DisplayUserName Varchar(200),
		QuestionText varchar(500),
		SurveyAnswer varchar(MAX),
		Questions Varchar(MAX),
		SurveyAction varchar(200),	
		ANSCOUNT INT,
		TotalUserWiseAnswer INT)

	IF(@ActionTaken<=10)
	BEGIN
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
					 ((@LoggedInRole NOT IN(1,5,6,17) AND CRW.UserID IN(SELECT UserID FROM #tblUserID))
							  or(@LoggedInRole  IN(1,5,6,17,2) AND 1=1)) -- Sweta - 22 Feb added account manager role -- Karl was not able to see all the data
									AND CRW.UserID = CASE 
											WHEN @UserID > 0
												THEN @UserID
											ELSE CRW.UserID
											END 
                        AND CAST(CRW.RepliedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
						AND ((@ActionTaken = 0 AND 1 = 1)
                                OR (@ActionTaken > 0 AND AM.ActionID = @ActionTaken))
						  )
						  INSERT INTO #T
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
	END
	IF(@ActionTaken=15)
	BEGIN
		;WITH T as (SELECT DISTINCT
                             UserID=ISNULL(UM.UserID,RangamCaresUser.UserID),
                             DisplayUserName=ISNULL(UM.DisplayUserName,RangamCaresUser.DisplayUserName),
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
                             SQA.ActionID,
                            'Rangam Cares' AS SurveyAction,
                             CRW.RepliedDate AS SurveyDate

                     FROM CandidateRepliedWith CRW

				INNER JOIN dbo.SurveyQuestion AS SQ WITH(NOLOCK)ON CRW.SurveyQuestionID = SQ.SurveyQuestionID 
				INNER JOIN dbo.SurveyOfferedAnswer AS SOA WITH(NOLOCK) ON CRW.SurveyOfferedAnswerID = SOA.SurveyOfferedAnswerID 
					AND SQ.SurveyQuestionID = SOA.SurveyQuestionID
				INNER JOIN [dbo].[SurveyQuestionAction] AS SQA WITH(NOLOCK) ON SQA.SurveyQuestionID = SQ.SurveyQuestionID
				LEFT JOIN Selection AS S WITH(NOLOCK) ON S.CandidateID=CRW.CandidateID
				INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
				INNER JOIN RequirementMaster AS RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
				INNER JOIN CandidateMaster AS CM WITH(NOLOCK) ON CM.CandidateID = CRW.CandidateID
				INNER JOIN OfferAcceptedTXN AS OATxn WITH(NOLOCK) ON MS.MultipleSelectionID = OATxn.MultipleSelectionID
				LEFT JOIN EmploymentOfferAcceptedTXN AS EOATxn WITH(NOLOCK) ON OATxn.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID
				LEFT JOIN Employment AS E WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = E.EmploymentOATXNID
				Left JOIN ClientHolding CH WITH (NOLOCK) ON CH.ClientID = RM.ClientID
							Left JOIN UserMaster RangamCaresUser WITH (NOLOCK) ON CH.RangamCareID= RangamCaresUser.UserID
						   LEFT JOIN RCCaseMaster RCC WITH(NOLOCK) ON CRW.CaseMasterID=RCC.CaseMasterID
						  LEFT JOIN dbo.UserMaster AS um WITH (NOLOCK) ON RCC.RCTeamMemberID = UM.UserID
                      WHERE
					 ((@LoggedInRole NOT IN(1,5,6,17) AND CRW.UserID IN(SELECT UserID FROM #tblUserID))
							  or(@LoggedInRole  IN(1,5,6,17,2) AND 1=1)) -- Sweta - 22 Feb added account manager role -- Karl was not able to see all the data
									AND( (UM.UserID = CASE 
											WHEN @RangamCaresRepID > 0
												THEN @RangamCaresRepID
											ELSE UM.UserID
											END )

											OR 
											(RangamCaresUser.UserID = CASE 
											WHEN @RangamCaresRepID > 0
												THEN @RangamCaresRepID
											ELSE RangamCaresUser.UserID
											END ))
							AND CRW.UserID=ISNULL(UM.UserID,RangamCaresUser.UserID)
						AND 
                         CAST(CRW.RepliedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
						AND ((@ActionTaken = 0 AND 1 = 1)
                                OR (@ActionTaken > 0 AND SQA.ActionID = @ActionTaken))
								)
						   INSERT INTO #T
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
	END


			IF(@PageSize = 0)
                 BEGIN
                     SELECT @PageSize = COUNT(0)
                     FROM #T;
                 END;             
             SET @firstRecord = (@pageNo - 1) * @pageSize;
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

