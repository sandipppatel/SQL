CREATE PROCEDURE [usp_Delete_CountryMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Delete dbo.CountryMaster
-- Parameters	: Exec [usp_Delete_CountryMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for CountryMaster Table 
	@CountryID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM CountryMaster WITH(NOLOCK)
				WHERE CountryID = @CountryID
				)
		BEGIN
			DELETE
			FROM CountryMaster
			WHERE CountryID = @CountryID

			SET @ID = @CountryID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

