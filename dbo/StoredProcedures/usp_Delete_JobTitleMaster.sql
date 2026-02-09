CREATE PROCEDURE [usp_Delete_JobTitleMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20-01-2016
-- Description	: Delete dbo.JobTitleMaster
-- Parameters	: Exec [usp_Delete_JobTitleMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for JobTitleMaster table
	@JobTitleID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM JobTitleMaster WITH(NOLOCK)
				WHERE JobTitleID = @JobTitleID
				)
		BEGIN
			DELETE
			FROM JobTitleMaster
			WHERE JobTitleID = @JobTitleID

			SET @ID = @JobTitleID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

