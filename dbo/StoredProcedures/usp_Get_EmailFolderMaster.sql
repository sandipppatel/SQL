CREATE PROCEDURE [usp_Get_EmailFolderMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Get Single Record of dbo.EmailFolderMaster
-- Parameters	: Exec [usp_Get_EmailFolderMaster] 
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for EmailFolderMaster Table
 @EmailFolderID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				EmailFolderID, 
  				EmailFolderName,
  				FolderImagePath,
  				DisplayOrderOnScreen,
  				CompanyID
  		FROM dbo.EmailFolderMaster WITH(NOLOCK)
  		WHERE EmailFolderID= @EmailFolderID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

