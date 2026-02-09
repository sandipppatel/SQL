

CREATE PROCEDURE [Beta_usp_GetAll_SponsorshipEmploymentStatus]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 22-JAN-2019
-- Description	: Get All Sponsorship Employment Status
-- ============================================= 

@CompanyID TINYINT=0

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		SELECT 
			SponsorshipEmploymentStatusID,
			SponsoreshipStatus
		FROM SponsorshipEmploymentStatus WITH(NOLOCK)
		WHERE CompanyID = @CompanyID
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

