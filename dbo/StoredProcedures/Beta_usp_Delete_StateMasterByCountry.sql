



CREATE PROCEDURE [Beta_usp_Delete_StateMasterByCountry]
-- =============================================
	-- Author		: Kruti Tur
	-- Create date	: 23/02/2023
	-- Description	: Delete dbo.StateMaster
	-- Parameters	: Exec [Beta_usp_Delete_StateMasterByCountry] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for StateMaster table
	@CompanyID tinyint=1
	,@StateID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM StateMaster WITH(NOLOCK)
				WHERE StateID = @StateID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM StateMaster
			WHERE StateID = @StateID AND CompanyID=@CompanyID

			SET @ID = @StateID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

