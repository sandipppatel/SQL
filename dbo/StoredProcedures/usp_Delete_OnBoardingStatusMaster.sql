



CREATE PROCEDURE [usp_Delete_OnBoardingStatusMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 16-06-2016
-- Description	: Delete dbo.OnBoardingStatusMaster
-- Parameters	: Exec [usp_Delete_OnBoardingStatusMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for OnBoardingStatusMaster Table 
	@OnBoardingStatusID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM OnBoardingStatusMaster WITH(NOLOCK)
				WHERE OnBoardingStatusID = @OnBoardingStatusID
				)
		BEGIN
			DELETE
			FROM OnBoardingStatusMaster
			WHERE OnBoardingStatusID = @OnBoardingStatusID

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

