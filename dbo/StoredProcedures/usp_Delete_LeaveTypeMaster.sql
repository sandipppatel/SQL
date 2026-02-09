CREATE PROCEDURE [usp_Delete_LeaveTypeMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20-01-2016
-- Description	: Delete dbo.LeaveTypeMaster
-- Parameters	: Exec [usp_Delete_LeaveTypeMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for LeaveTypeMaster table
	@LeaveTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM LeaveTypeMaster WITH(NOLOCK)
				WHERE LeaveTypeID = @LeaveTypeID
				)
		BEGIN
			DELETE
			FROM LeaveTypeMaster
			WHERE LeaveTypeID = @LeaveTypeID

			SET @ID = @LeaveTypeID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

