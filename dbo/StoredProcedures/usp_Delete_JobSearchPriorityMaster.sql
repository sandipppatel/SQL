CREATE PROCEDURE [usp_Delete_JobSearchPriorityMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20-01-2016
-- Description	: Delete dbo.JobSearchPriorityMaster
-- Parameters	: Exec [usp_Delete_JobSearchPriorityMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for JobSearchPriorityMaster table
	@JobSearchPriorityID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM JobSearchPriorityMaster WITH(NOLOCK)
				WHERE JobSearchPriorityID = @JobSearchPriorityID
				)
		BEGIN
			DELETE
			FROM JobSearchPriorityMaster
			WHERE JobSearchPriorityID = @JobSearchPriorityID

			SET @ID = @JobSearchPriorityID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

