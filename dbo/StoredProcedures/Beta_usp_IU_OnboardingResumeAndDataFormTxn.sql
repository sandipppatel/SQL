

CREATE PROCEDURE [dbo].[Beta_usp_IU_OnboardingResumeAndDataFormTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 04-07-2019
-- Description	: Insert 
-- Parameters	: Exec [Beta_usp_IU_OnboardingResumeAndDataFormTxn]  2, 28319
-- =============================================
@SelectionID INT = 0,
@EmailToCandidateID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		INSERT INTO OnboardingResumeAndDataFormTxn 
			(SelectionID
			,EmailToCandidateID)
		VALUES
			(@SelectionID
			,@EmailToCandidateID)
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

