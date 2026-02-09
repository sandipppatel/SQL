CREATE PROCEDURE [usp_Get_FlagMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Get Single Record of dbo.FlagMaster
-- Parameters	: Exec [usp_Get_FlagMaster] @FlagID=1
						
-- =============================================
 -- Parameters for FlagMaster Table
 @FlagID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				FlagID, 
  				FlagName
  		FROM dbo.FlagMaster WITH(NOLOCK)
  		WHERE FlagID= @FlagID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

