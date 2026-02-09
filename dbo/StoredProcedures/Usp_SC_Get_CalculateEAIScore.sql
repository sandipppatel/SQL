
-- =========================================================
-- Author:		Vishakha Thorave
-- Create date: 12/08/2021
-- Description:	To Calculate the EAI Score for User
-- EXEC Command: EXEC [[Usp_SC_Get_CalculateEAIScore] 148
-- ==========================================================
CREATE PROCEDURE [Usp_SC_Get_CalculateEAIScore]
@SurveyResponseId INT = 0
AS
BEGIN	
	BEGIN TRY
		SET NOCOUNT ON
		SELECT EAI = CEILING(cast((SUM (CASE 
			WHEN Am.AnswerText= 'Yes' THEN 1
			WHEN Am.AnswerText = 'No' THEN 0
			WHEN Am.AnswerText='N/A' THEN 0
			ELSE 0
			END)
				/cast(Count(1) as decimal(7,2))) as decimal(7,2))*100)
		FROM [SurveyResponseTxn] RX
		INNER JOIN [SurveyQuestionMaster] QM ON QM.SurveyQuestionMasterId= RX.SurveyQuestionMasterId
		INNER JOIN [SurveyAnswerMaster] AM ON  RX.SurveyAnswerMasterId = AM.SurveyAnswerMasterId 
		WHERE rx.SurveyResponseId =@SurveyResponseId


	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling;
	END CATCH;
    SET NOCOUNT OFF;
END

GO

