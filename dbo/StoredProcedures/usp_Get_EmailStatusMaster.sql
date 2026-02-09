CREATE PROCEDURE [usp_Get_EmailStatusMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 19-01-2016
-- Description	: Get Single Record of dbo.EmailStatusMaster
-- Parameters	: Exec [usp_Get_EmailStatusMaster] @EmailStatusID=1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for EmailStatusMaster Table
 @EmailStatusID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				EmailStatusID, 
  				EmailStatusText
  		FROM dbo.EmailStatusMaster WITH(NOLOCK)
  		WHERE EmailStatusID= @EmailStatusID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

