


CREATE PROCEDURE [Beta_usp_GetAll_ClientPortalMaster]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 11-Oct-2018
-- Description	: Get All Client Portal Master List
-- =============================================
 @CompanyID tinyint=1	

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		Select ClientPortalID,ClientPortalName 
		from ClientPortalMaster
		Where CompanyID = @CompanyID
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

