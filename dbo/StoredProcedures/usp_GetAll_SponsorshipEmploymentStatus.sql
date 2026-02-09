



CREATE PROCEDURE [usp_GetAll_SponsorshipEmploymentStatus]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 03-09-2018
-- Description	: Get All Sponsorship Employment Status
-- ============================================= 

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		SELECT 
			SponsorshipEmploymentStatusID,
			SponsoreshipStatus
		FROM SponsorshipEmploymentStatus WITH(NOLOCK)		
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

