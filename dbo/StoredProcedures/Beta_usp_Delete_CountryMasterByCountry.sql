



CREATE PROCEDURE [Beta_usp_Delete_CountryMasterByCountry]
-- =============================================
	-- Author		: Kruti Tur
	-- Create date	: 23/02/2023
	-- Description	: Delete dbo.CountryMaster Used in Superadmin Config
	-- Parameters	: Exec [usp_Delete_CountryMasterByCountry] 0,1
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
		if( EXISTS (
				SELECT 1
				FROM RequirementMaster WITH(NOLOCK)
				WHERE CountryID = @CountryID 
				))
		begin 
		set @ID = 0
		end 
		else begin 
		DELETE
			FROM CountryMaster
			WHERE CountryID = @CountryID AND CompanyID=@CompanyID

			SET @ID = @CountryID
		end 
			
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

