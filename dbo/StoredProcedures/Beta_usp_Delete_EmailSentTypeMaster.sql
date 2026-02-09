



CREATE PROCEDURE [Beta_usp_Delete_EmailSentTypeMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.EmailSentTypeMaster
	-- Parameters	: Exec [usp_Delete_EmailSentTypeMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for EmailSentTypeMaster Table 
	@CompanyID tinyint=1
	,@EmailSentTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM EmailSentTypeMaster WITH(NOLOCK)
				WHERE EmailSentTypeID = @EmailSentTypeID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM EmailSentTypeMaster
			WHERE EmailSentTypeID = @EmailSentTypeID AND CompanyID=@CompanyID

			SET @ID = @EmailSentTypeID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

