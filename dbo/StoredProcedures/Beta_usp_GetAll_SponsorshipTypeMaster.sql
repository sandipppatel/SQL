

CREATE PROCEDURE [Beta_usp_GetAll_SponsorshipTypeMaster]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 22-JAN-2019
-- Description	: Get All Sponsorship Type Master
-- ============================================= 

@CompanyID TINYINT=0

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		SELECT 
			SponsorshipTypeID,
			SponsoreshipType
		FROM SponsorshipTypeMaster WITH(NOLOCK)
		WHERE CompanyID = @CompanyID
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

