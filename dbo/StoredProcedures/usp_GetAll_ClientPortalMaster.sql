
CREATE PROCEDURE [usp_GetAll_ClientPortalMaster]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 27-02-2018
-- Description	: Get All Client Portal Master List
-- =============================================
 

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		Select ClientPortalID,ClientPortalName from ClientPortalMaster
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

