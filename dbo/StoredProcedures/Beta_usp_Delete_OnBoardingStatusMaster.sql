



CREATE PROCEDURE [Beta_usp_Delete_OnBoardingStatusMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.OnBoardingStatusMaster
	-- Parameters	: Exec [usp_Delete_OnBoardingStatusMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for OnBoardingStatusMaster Table 
	@CompanyID tinyint=1
	,@OnBoardingStatusID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM OnBoardingStatusMaster WITH(NOLOCK)
				WHERE OnBoardingStatusID = @OnBoardingStatusID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM OnBoardingStatusMaster
			WHERE OnBoardingStatusID = @OnBoardingStatusID AND CompanyID=@CompanyID

			SET @ID = @OnBoardingStatusID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

