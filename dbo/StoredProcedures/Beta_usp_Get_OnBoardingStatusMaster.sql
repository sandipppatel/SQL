



CREATE PROCEDURE [Beta_usp_Get_OnBoardingStatusMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.OnBoardingStatusMaster
	-- Parameters	: Exec [usp_Get_OnBoardingStatusMaster] @OnBoardingStatusID=1
						
-- =============================================
 -- Parameters for OnBoardingStatusMaster Table
	@CompanyID tinyint=1
	,@OnBoardingStatusID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				OnBoardingStatusID, 
  				OnBoardingStatusText
  		FROM dbo.OnBoardingStatusMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 OnBoardingStatusID= @OnBoardingStatusID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

