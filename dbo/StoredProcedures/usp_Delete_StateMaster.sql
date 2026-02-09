CREATE PROCEDURE [usp_Delete_StateMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 21-01-2016
-- Description	: Delete dbo.StateMaster
-- Parameters	: Exec [usp_Delete_StateMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for StateMaster table
	@StateID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM StateMaster WITH(NOLOCK)
				WHERE StateID = @StateID
				)
		BEGIN
			DELETE
			FROM StateMaster
			WHERE StateID = @StateID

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

