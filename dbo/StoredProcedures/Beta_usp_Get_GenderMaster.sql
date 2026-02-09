


CREATE PROCEDURE [Beta_usp_Get_GenderMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.GenderMaster
	-- Parameters	: Exec [usp_Get_GenderMaster]@GenderID=1 
						
-- =============================================
 -- Parameters for GenderMaster Table
	@CompanyID TINYINT=NULL
	,@GenderID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				GenderID, 
  				GenderText
  		FROM dbo.GenderMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 GenderID= @GenderID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

