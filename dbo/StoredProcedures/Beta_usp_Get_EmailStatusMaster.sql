



CREATE PROCEDURE [Beta_usp_Get_EmailStatusMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.EmailStatusMaster
	-- Parameters	: Exec [usp_Get_EmailStatusMaster] @EmailStatusID=1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for EmailStatusMaster Table
	@CompanyID TINYINT=NULL
	,@EmailStatusID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				EmailStatusID, 
  				EmailStatusText
  		FROM dbo.EmailStatusMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 EmailStatusID= @EmailStatusID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

