
 
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
 
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- =============================================
-- Author:		Aravindhan. R
-- Create date:- 19-10-2021
-- Description:	Updating Survey Answers
-- =============================================
CREATE PROCEDURE [Usp_SC_U_TrainingSurveyAnswerTxn]
@dtTable TT_SC_SurveyAnswerUpdateType  READONLY
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
			UPDATE [dbo].[SurveyAnswerMaster]
			 SET [SurveyAnswerMaster].[AnswerText] = B.AnswerText,
			 [SurveyAnswerMaster].[Legend] = B.Legend,
			[SurveyAnswerMaster].[IsAdditionalInput] = B.IsAdditionalInput ,
			[SurveyAnswerMaster].[ModifyBy] = B.ModifyBy,
			[SurveyAnswerMaster].[ModifyDate] = B.ModifyDate				 				
			 FROM [SurveyAnswerMaster] AS A
			 INNER JOIN @dtTable AS B ON A.SurveyAnswerMasterId = B.SurveyAnswerMasterId
		COMMIT TRANSACTION;
	SELECT 1;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	SELECT 0;
	END CATCH;
SET NOCOUNT OFF;
END

GO

