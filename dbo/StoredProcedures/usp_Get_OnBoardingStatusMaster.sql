



CREATE PROCEDURE [usp_Get_OnBoardingStatusMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 16-06-2016
-- Description	: Get Single Record of dbo.OnBoardingStatusMaster
-- Parameters	: Exec [usp_Get_OnBoardingStatusMaster] @OnBoardingStatusID=1
						
-- =============================================
 -- Parameters for OnBoardingStatusMaster Table
 @OnBoardingStatusID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				OnBoardingStatusID, 
  				OnBoardingStatusText
  		FROM dbo.OnBoardingStatusMaster WITH(NOLOCK)
  		WHERE OnBoardingStatusID= @OnBoardingStatusID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

