CREATE PROCEDURE [Beta_usp_Delete_ClubMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 02/03/2021
	-- Description	: Delete dbo.ClubMaster	
-- =============================================
 -- Parameters for PayRateTypeMaster table
	@CompanyID tinyint=1
	,@ClubID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM ClubMaster WITH(NOLOCK)
				WHERE ClubID = @ClubID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM ClubMaster
			WHERE ClubID = @ClubID AND CompanyID=@CompanyID

			SET @ID = @ClubID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

