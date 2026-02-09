



CREATE PROCEDURE [Beta_usp_GetAll_EmploymentTrainingPurpose]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 23-JAN-2019
-- Description	: Get All Employment Training Purpose
-- ============================================= 

@CompanyID TINYINT=0

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		SELECT 
			EmploymentTrainingPurposeID,
			PurposeText 
		FROM EmploymentTrainingPurposeMaster With(NOLOCK)
		WHERE CompanyID = @CompanyID
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

