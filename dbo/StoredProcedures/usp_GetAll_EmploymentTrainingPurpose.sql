



CREATE PROCEDURE [usp_GetAll_EmploymentTrainingPurpose]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 20-08-2018
-- Description	: Get All Employment Training Purpose
-- ============================================= 

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		SELECT 
			EmploymentTrainingPurposeID,
			PurposeText 
		FROM EmploymentTrainingPurposeMaster With(NOLOCK)
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

