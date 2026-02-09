
 


-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- =============================================
-- Author:		Aravindhan. R
-- Create date:- 14-10-2021
-- Description:	Inserting Survey Answers
-- =============================================
CREATE PROCEDURE [Usp_SC_I_TrainingSurveyAnswerTxn]
@dtTable TT_SC_SurveyAnswerInsertType  READONLY
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
			INSERT INTO [dbo].[SurveyAnswerMaster]
   				([SurveyQuestionMasterId]  
				,[CompanyId]  
				,[AnswerText] 
				,[Legend] 
				,[IsAdditionalInput] 
				,[IsActive] 
				,[CreatedBy]  
				,[CreatedDate])
		   SELECT [SurveyQuestionMasterId]  
				,[CompanyId]  
				,[AnswerText] 
				,[Legend] 
				,[IsAdditionalInput] 
				,[IsActive] 
				,[CreatedBy]  
				,GETDATE() FROM @dtTable           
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

