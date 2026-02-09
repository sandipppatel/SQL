-- =============================================
	-- Author : Shailesh Desai
	-- Create date	: 09/Sept/2020
	-- Description	: delete Requirement Question  
-- =============================================
CREATE PROCEDURE [Beta_usp_Delete_Requirement_Question]

@RequirementQuestionTxnID INT=0		

AS
BEGIN
	BEGIN TRY
		DELETE [dbo].RequirementQuestionTxn WHERE RequirementQuestionTxnID = @RequirementQuestionTxnID
		
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

