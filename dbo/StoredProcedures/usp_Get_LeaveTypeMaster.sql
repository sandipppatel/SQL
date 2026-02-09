CREATE PROCEDURE [usp_Get_LeaveTypeMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20-01-2016
-- Description	: Get Single Record of dbo.LeaveTypeMaster
-- Parameters	: Exec [usp_Get_LeaveTypeMaster] 1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for LeaveTypeMaster table
 @LeaveTypeID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				LeaveTypeID, 
  				LeaveTypeText
  		FROM dbo.LeaveTypeMaster WITH(NOLOCK)
  		WHERE LeaveTypeID= @LeaveTypeID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

