
CREATE PROCEDURE[usp_SC_JobSeeker_Get_SurveyTxn_Latest]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 20-07-2023
-- Description: Get Candidate survey details exist or not
-- EXEC usp_SC_JobSeeker_Get_SurveyTxn_Latest 1
-- =============================================
@CompnayID INT=0,
@CandidateID INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY		
		SELECT CandidateSurveyTxnID
			,CM.CandidateID
			,SurveyResponseId
			,EAI
			,ScoreDate 
			,UserEmail
			,survey.ModifiedBy
			,IsConnectionActive=Connection.IsActive
			,TalentChannelID=2
		FROM CandidateMaster CM WITH(NOLOCK)
			LEFT JOIN (SELECT TOP 1 CSR.CandidateSurveyTxnID
				,CSR.CandidateID
				,CSR.SurveyResponseId
				,CSR.EAI
				,CSR.ScoreDate 
				,UM.UserEmail
				,ModifiedBy=UM.DisplayUserName 
			FROM CandidateSurveyTxn CSR WITH(NOLOCK) 					
			INNER JOIN SurveyResponse SR WITH(NOLOCK)
				ON SR.SurveyResponseId=CSR.SurveyResponseId
			INNER JOIN IndicatorSendReport ISR WITH(NOLOCK)
				ON ISR.IndicatorSendReportID=SR.MemberId
			LEFT JOIN UserMaster UM WITH(NOLOCK)
				ON UM.UserEmail=ISR.Email
				ORDER BY 1 DESC
			)survey ON survey.CandidateID=CM.CandidateID
			LEFT JOIN (SELECT CandidateID,IsActive 
				FROM CandidateCompanyMaster WITH(NOLOCK)
				WHERE CompanyID=@CompnayID AND CandidateID=@CandidateID
				)Connection ON Connection.CandidateID=CM.CandidateID
		WHERE CM.CandidateID=@CandidateID 
		ORDER BY CandidateSurveyTxnID DESC
						
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

