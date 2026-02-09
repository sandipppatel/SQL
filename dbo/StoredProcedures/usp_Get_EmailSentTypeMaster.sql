CREATE PROCEDURE [usp_Get_EmailSentTypeMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 19-01-2016
-- Description	: Get Single Record of dbo.EmailSentTypeMaster
-- Parameters	: Exec [usp_Get_EmailSentTypeMaster] @EmailSentTypeID=1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for EmailSentTypeMaster Table
 @EmailSentTypeID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				EmailSentTypeID, 
  				EmailSentTypeText
  		FROM dbo.EmailSentTypeMaster WITH(NOLOCK)
  		WHERE EmailSentTypeID= @EmailSentTypeID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

