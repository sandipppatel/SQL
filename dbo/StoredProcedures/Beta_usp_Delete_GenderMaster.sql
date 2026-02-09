


CREATE PROCEDURE [Beta_usp_Delete_GenderMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.GenderMaster
	-- Parameters	: Exec [usp_Delete_GenderMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for GenderMaster Table 
	@CompanyID tinyint=1
	,@GenderID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM GenderMaster WITH(NOLOCK)
				WHERE GenderID = @GenderID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM GenderMaster
			WHERE GenderID = @GenderID AND CompanyID=@CompanyID

			SET @ID = @GenderID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

