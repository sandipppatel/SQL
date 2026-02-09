


CREATE PROCEDURE [Beta_usp_Delete_FlagMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.FlagMaster
	-- Parameters	: Exec [usp_Delete_FlagMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for FlagMaster Table 
	@CompanyID tinyint=1
	,@FlagID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM FlagMaster WITH(NOLOCK)
				WHERE FlagID = @FlagID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM FlagMaster
			WHERE FlagID = @FlagID AND CompanyID=@CompanyID

			SET @ID = @FlagID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

