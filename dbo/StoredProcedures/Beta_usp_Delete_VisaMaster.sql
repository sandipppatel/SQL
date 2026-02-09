


CREATE PROCEDURE [Beta_usp_Delete_VisaMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.VisaMaster
	-- Parameters	: Exec [usp_Delete_VisaMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for VisaMaster table
	@CompanyID tinyint=1
	,@VisaID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM VisaMaster WITH(NOLOCK)
				WHERE VisaID = @VisaID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM VisaMaster
			WHERE VisaID = @VisaID AND CompanyID=@CompanyID

			SET @ID = @VisaID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

