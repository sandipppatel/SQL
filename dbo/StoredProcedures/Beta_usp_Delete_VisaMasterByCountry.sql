



CREATE PROCEDURE [Beta_usp_Delete_VisaMasterByCountry]
-- =============================================
	-- Author		: Kruti tur
	-- Create date	: 02-03-2023
	-- Description	: Delete dbo.VisaMaster
	-- Parameters	: Exec [usp_Delete_VisaMasterByCountry] 1,9,109
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for VisaMaster table
	@CompanyID tinyint=1
	,@CountryID INT
	,@VisaID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM VisaMaster WITH(NOLOCK)
				WHERE VisaID = @VisaID AND CompanyID=@CompanyID AND CountryID = @CountryID
				)
		BEGIN
			DELETE
			FROM VisaMaster
			WHERE VisaID = @VisaID AND CompanyID=@CompanyID AND CountryID = @CountryID

			SET @ID = @VisaID
		END
		else 
		begin
		set @ID = 0 
		end 
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

