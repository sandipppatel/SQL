CREATE PROCEDURE [Beta_usp_Report_SurveyQuestionAnswersByUser]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 28-03-2017
	-- Description	: Get user wise survey summary of candidate completed survey. 
	-- Parameters	: Exec [Beta_usp_Report_SurveyQuestionAnswersByUser] 301,4,'2022-07-01','2022-07-30',1
	-- =============================================
@UserID  INT  = 0
,@Flag	 INT  = 0
,@StartDate DATETIME = NULL
,@EndDate   DATETIME = NULL
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		Declare  @ActionTaken INT= 0, @AccountManager varchar(50) = '';
		
		
		IF @flag = 1
			BEGIN
                SELECT  DISTINCT SQ.SurveyQuestionID,UM.UserID, 
					UM.DisplayUserName, 
					SQ.QuestionText AS SurveyQuestion, 
					CASE WHEN SOA.OfferedAnswerText LIKE '%No%'  THEN 'No' ELSE 'Yes' END AS SurveyAnswer,
					SOA.CreatedBy,
					AM.ActionName AS SurveyAction,
					CRW.RepliedDate AS SurveyDate,
					CM.CandidateID,
					RM.RequirementID,
					RM.RequirementCode,
					ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),Email)AS CandidateName
					
				FROM  dbo.CandidateRepliedWith AS  CRW WITH(NOLOCK) 
				INNER JOIN dbo.UserMaster AS um WITH(NOLOCK) 
					ON CRW.UserID = UM.UserID 
				INNER JOIN dbo.SurveyQuestion AS SQ WITH(NOLOCK)
					ON CRW.SurveyQuestionID = SQ.SurveyQuestionID 
				INNER JOIN dbo.SurveyOfferedAnswer AS SOA WITH(NOLOCK) 
					ON CRW.SurveyOfferedAnswerID = SOA.SurveyOfferedAnswerID 
						AND SQ.SurveyQuestionID = SOA.SurveyQuestionID
				INNER JOIN [dbo].[SurveyQuestionAction] AS SQA WITH(NOLOCK) 
					ON SQA.SurveyQuestionID = SQ.SurveyQuestionID
				INNER JOIN DBO.ActionMaster AS AM WITH(NOLOCK) 
					ON AM.ActionID = SQA.ActionID 
				INNER JOIN Selection AS S WITH(NOLOCK) 
					ON S.CandidateID = CRW.CandidateID
				INNER JOIN MultipleSelection MS WITH(NOLOCK) 
					ON MS.SelectionID = S.SelectionID
				INNER JOIN RequirementMaster AS RM WITH(NOLOCK) 
					ON RM.RequirementID = S.RequirementID
				INNER JOIN CandidateMaster AS CM WITH(NOLOCK) 
					ON CM.CandidateID = CRW.CandidateID
				WHERE CRW.CompanyID=@CompanyID 
					AND CRW.UserID = @UserID
					AND SQA.ActionID = 3 
					AND MS.ActionTaken = 3 
					AND CAST(CRW.RepliedDate as DATE) = CAST(MS.ActionTakenDate as DATE)
					AND CAST( CRW.RepliedDate AS DATE) 
					BETWEEN  CAST(ISNULL(@StartDate, CRW.RepliedDate) AS DATE)
						AND CAST(ISNULL(@EndDate, CRW.RepliedDate) AS DATE)
			END;
        ELSE IF @flag = 2
             BEGIN
				SELECT  DISTINCT SQ.SurveyQuestionID,UM.UserID, 
					UM.DisplayUserName, 
					SQ.QuestionText AS SurveyQuestion, 
					CASE WHEN SOA.OfferedAnswerText LIKE '%No%'  THEN 'No' ELSE 'Yes' END AS SurveyAnswer,
					SOA.CreatedBy,
					AM.ActionName AS SurveyAction,
					CRW.RepliedDate AS SurveyDate,
					CM.CandidateID,
					RM.RequirementID,
					RM.RequirementCode,
					ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),Email)AS CandidateName,
					UAM.DisplayUserName as AccountManager
				FROM dbo.CandidateRepliedWith AS  CRW WITH(NOLOCK) 
				INNER JOIN dbo.UserMaster AS um WITH(NOLOCK) ON CRW.UserID = UM.UserID 
				INNER JOIN dbo.SurveyQuestion AS SQ WITH(NOLOCK)ON CRW.SurveyQuestionID = SQ.SurveyQuestionID 
				INNER JOIN dbo.SurveyOfferedAnswer AS SOA WITH(NOLOCK) ON CRW.SurveyOfferedAnswerID = SOA.SurveyOfferedAnswerID 
					AND SQ.SurveyQuestionID = SOA.SurveyQuestionID
				INNER JOIN [dbo].[SurveyQuestionAction] AS SQA WITH(NOLOCK) ON SQA.SurveyQuestionID = SQ.SurveyQuestionID
				INNER JOIN DBO.ActionMaster AS AM WITH(NOLOCK) ON AM.ActionID = SQA.ActionID 
				INNER JOIN Selection AS S WITH(NOLOCK) ON S.CandidateID = CRW.CandidateID
				INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
				INNER JOIN RequirementMaster AS RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
				INNER JOIN RequirementUserTxn AS RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID
				INNER JOIN UserMaster AS UAM WITH(NOLOCK) ON UAM.UserID = RUT.AccountManager
				INNER JOIN CandidateMaster AS CM WITH(NOLOCK) ON CM.CandidateID = CRW.CandidateID
				WHERE CRW.CompanyID=@CompanyID
					AND CRW.UserID = @UserID
					   AND SQA.ActionID = 5 
					   AND MS.ActionTaken = 5 
					   AND CAST( CRW.RepliedDate AS DATE) 
									BETWEEN  CAST(ISNULL(@StartDate, CRW.RepliedDate) AS DATE)
											AND CAST(ISNULL(@EndDate, CRW.RepliedDate) AS DATE)
             END;
        ELSE IF @flag = 3
             BEGIN
                SELECT  DISTINCT SQ.SurveyQuestionID,UM.UserID, 
					UM.DisplayUserName, 
					SQ.QuestionText AS SurveyQuestion, 
					CASE WHEN SOA.OfferedAnswerText LIKE '%No%'     THEN 'No' ELSE 'Yes' END AS SurveyAnswer,
					SOA.CreatedBy,
					AM.ActionName AS SurveyAction,
					CRW.RepliedDate AS SurveyDate,
					CM.CandidateID,
					RM.RequirementID,
					RM.RequirementCode,
					ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),Email)AS CandidateName
							
				FROM  dbo.CandidateRepliedWith AS  CRW WITH(NOLOCK) 
				INNER JOIN dbo.UserMaster AS um WITH(NOLOCK) ON CRW.UserID = UM.UserID 
				INNER JOIN dbo.SurveyQuestion AS SQ WITH(NOLOCK)ON CRW.SurveyQuestionID = SQ.SurveyQuestionID 
				INNER JOIN dbo.SurveyOfferedAnswer AS SOA WITH(NOLOCK) ON CRW.SurveyOfferedAnswerID = SOA.SurveyOfferedAnswerID 
					AND SQ.SurveyQuestionID = SOA.SurveyQuestionID
				INNER JOIN [dbo].[SurveyQuestionAction] AS SQA WITH(NOLOCK) ON SQA.SurveyQuestionID = SQ.SurveyQuestionID
				INNER JOIN DBO.ActionMaster AS AM WITH(NOLOCK) ON AM.ActionID = SQA.ActionID 
				INNER JOIN Selection AS S WITH(NOLOCK) ON S.CandidateID = CRW.CandidateID
				INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
				INNER JOIN RequirementMaster AS RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
				INNER JOIN CandidateMaster AS CM WITH(NOLOCK) ON CM.CandidateID = CRW.CandidateID
				WHERE CRW.CompanyID=@CompanyID
					AND CRW.UserID = @UserID
					   AND SQA.ActionID = 7 
					   AND MS.ActionTaken = 7 
					   AND CAST( CRW.RepliedDate AS DATE) 
									BETWEEN  CAST(ISNULL(@StartDate, CRW.RepliedDate) AS DATE)
											AND CAST(ISNULL(@EndDate, CRW.RepliedDate) AS DATE)
                 END;
		  ELSE IF @flag = 4
             BEGIN
                SELECT  DISTINCT SQ.SurveyQuestionID,
				 UserID=ISNULL(UM.UserID,RangamCaresUser.UserID),
                             DisplayUserName=ISNULL(UM.DisplayUserName,RangamCaresUser.DisplayUserName), 
					SQ.QuestionText AS SurveyQuestion, 
					CASE WHEN (SOA.OfferedAnswerText LIKE '%No%' OR SOA.OfferedAnswerText LIKE 'NO') THEN 'No' ELSE 'Yes' END AS SurveyAnswer,
					SOA.CreatedBy,
					'RangamCares Survey' AS SurveyAction,
					CRW.RepliedDate AS SurveyDate,
					CM.CandidateID,
					RM.RequirementID,
					RM.RequirementCode,
					ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),Email)AS CandidateName,
					CRW.CandidateRepliedWithID
							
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
				INNER JOIN EmploymentOfferAcceptedTXN AS EOATxn WITH(NOLOCK) ON OATxn.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID
				INNER JOIN Employment AS E WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = E.EmploymentOATXNID
				Left JOIN ClientHolding CH WITH (NOLOCK) ON CH.ClientID = RM.ClientID
							Left JOIN UserMaster RangamCaresUser WITH (NOLOCK) ON CH.RangamCareID= RangamCaresUser.UserID
						   LEFT JOIN RCCaseMaster RCC WITH(NOLOCK) ON CRW.CaseMasterID=RCC.CaseMasterID
						  LEFT JOIN dbo.UserMaster AS um WITH (NOLOCK) ON RCC.RCTeamMemberID = UM.UserID
				
				WHERE CRW.CompanyID=@CompanyID
					AND (UM.UserID = @UserID OR RangamCaresUser.UserID=@UserID)
					   AND SQA.ActionID = 15
					   --AND MS.ActionTaken = 7
					   AND CAST( CRW.RepliedDate AS DATE) 
									BETWEEN  CAST(ISNULL(@StartDate, CRW.RepliedDate) AS DATE)
											AND CAST(ISNULL(@EndDate, CRW.RepliedDate) AS DATE)
					--order by SurveyQuestionID ASC
                 END;
					
	  
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END;

GO

