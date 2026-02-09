



CREATE PROCEDURE [Beta_usp_GetAll_EmploymentVerificationPurpose]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 16-071-2019
-- Description	: Get All Employment Verification Purpose
-- ============================================= 
@CompanyID           TINYINT = 0

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	SELECT 
		EmploymentPurposeID
		,EmploymentPurposeText 
	FROM EmploymentVerificationPurposeMaster With(NOLOCK)
  	WHERE CompanyID = @CompanyID

	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

