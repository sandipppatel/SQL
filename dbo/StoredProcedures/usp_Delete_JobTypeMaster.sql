CREATE PROCEDURE [usp_Delete_JobTypeMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20-01-2016
-- Description	: Delete dbo.JobTypeMaster
-- Parameters	: Exec [usp_Delete_JobTypeMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for JobTypeMaster table
	@JobTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM JobTypeMaster WITH(NOLOCK)
				WHERE JobTypeID = @JobTypeID
				)
		BEGIN
			DELETE
			FROM JobTypeMaster
			WHERE JobTypeID = @JobTypeID

			SET @ID = @JobTypeID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

