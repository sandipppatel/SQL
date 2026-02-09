



CREATE PROCEDURE [Beta_usp_Delete_EmailStatusMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.EmailStatusMaster
	-- Parameters	: Exec [usp_Delete_EmailStatusMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for EmailStatusMaster Table 
	@CompanyID tinyint=1
	,@EmailStatusID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM EmailStatusMaster WITH(NOLOCK)
				WHERE EmailStatusID = @EmailStatusID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM EmailStatusMaster
			WHERE EmailStatusID = @EmailStatusID AND CompanyID=@CompanyID

			SET @ID = @EmailStatusID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

