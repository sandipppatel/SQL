CREATE PROCEDURE [usp_Delete_EmailSentTypeMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 19-01-2016
-- Description	: Delete dbo.EmailSentTypeMaster
-- Parameters	: Exec [usp_Delete_EmailSentTypeMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for EmailSentTypeMaster Table 
	@EmailSentTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM EmailSentTypeMaster WITH(NOLOCK)
				WHERE EmailSentTypeID = @EmailSentTypeID
				)
		BEGIN
			DELETE
			FROM EmailSentTypeMaster
			WHERE EmailSentTypeID = @EmailSentTypeID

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

