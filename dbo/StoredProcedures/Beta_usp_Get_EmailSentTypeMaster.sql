



CREATE PROCEDURE [Beta_usp_Get_EmailSentTypeMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.EmailSentTypeMaster
	-- Parameters	: Exec [usp_Get_EmailSentTypeMaster] @EmailSentTypeID=1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for EmailSentTypeMaster Table
	@CompanyID TINYINT=NULL
	,@EmailSentTypeID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				EmailSentTypeID, 
  				EmailSentTypeText
  		FROM dbo.EmailSentTypeMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 EmailSentTypeID= @EmailSentTypeID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

