



CREATE PROCEDURE [usp_GetAll_EmploymentVerificationPurpose]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 31-07-2018
-- Description	: Get All Employment Verification Purpose
-- ============================================= 

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	SELECT 
		EmploymentPurposeID
		,EmploymentPurposeText 
	FROM EmploymentVerificationPurposeMaster With(NOLOCK)
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

