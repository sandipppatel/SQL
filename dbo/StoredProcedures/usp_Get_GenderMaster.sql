CREATE PROCEDURE [usp_Get_GenderMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Get Single Record of dbo.GenderMaster
-- Parameters	: Exec [usp_Get_GenderMaster]@GenderID=1 
						
-- =============================================
 -- Parameters for GenderMaster Table
 @GenderID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				GenderID, 
  				GenderText
  		FROM dbo.GenderMaster WITH(NOLOCK)
  		WHERE GenderID= @GenderID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

