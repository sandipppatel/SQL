



CREATE PROCEDURE [usp_GetAll_SponsorshipTypeMaster]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 03-09-2018
-- Description	: Get All Sponsorship Type Master
-- ============================================= 

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		SELECT 
			SponsorshipTypeID,
			SponsoreshipType
		FROM SponsorshipTypeMaster WITH(NOLOCK)
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

