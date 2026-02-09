


CREATE PROCEDURE [Beta_usp_Get_MarriageStatusTypeMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.MarriageStatusTypeMaster
	-- Parameters	: Exec [usp_Get_MarriageStatusTypeMaster] 1
-- =============================================
 -- Parameters for MarriageStatusTypeMaster table
	@CompanyID tinyint=1
	,@MarriageStatusTypeID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				MarriageStatusTypeID, 
  				MarriageStatusTypeText
  		FROM dbo.MarriageStatusTypeMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 MarriageStatusTypeID= @MarriageStatusTypeID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

