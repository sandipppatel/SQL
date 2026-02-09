


CREATE PROCEDURE [Beta_usp_Get_IncentiveMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.IncentiveMaster
	-- Parameters	: Exec [usp_Get_IncentiveMaster] @IncentiveID=1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for IncentiveMaster Table
	@CompanyID tinyint=1
	,@IncentiveID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				IncentiveID, 
  				IncentiveTitle,
  				IncentiveDescription
  		FROM dbo.IncentiveMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 IncentiveID= @IncentiveID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

