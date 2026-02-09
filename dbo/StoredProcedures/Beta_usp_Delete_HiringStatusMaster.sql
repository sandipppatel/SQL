



CREATE PROCEDURE [Beta_usp_Delete_HiringStatusMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.HiringStatusMaster
	-- Parameters	: Exec [usp_Delete_HiringStatusMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for HiringStatusMaster Table 
	@CompanyID tinyint=1
	,@HiringStatusID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM HiringStatusMaster WITH(NOLOCK)
				WHERE HiringStatusID = @HiringStatusID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM HiringStatusMaster
			WHERE HiringStatusID = @HiringStatusID AND CompanyID=@CompanyID

			SET @ID = @HiringStatusID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

