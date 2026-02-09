


CREATE PROCEDURE [Beta_usp_Delete_CountryMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.CountryMaster
	-- Parameters	: Exec [usp_Delete_CountryMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for CountryMaster Table 
	@CompanyID tinyint=1
	,@CountryID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM CountryMaster WITH(NOLOCK)
				WHERE CountryID = @CountryID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM CountryMaster
			WHERE CountryID = @CountryID AND CompanyID=@CompanyID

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

