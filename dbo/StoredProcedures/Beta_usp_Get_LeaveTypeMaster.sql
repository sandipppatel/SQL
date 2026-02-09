



CREATE PROCEDURE [Beta_usp_Get_LeaveTypeMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.LeaveTypeMaster
	-- Parameters	: Exec [usp_Get_LeaveTypeMaster] 1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for LeaveTypeMaster table
	@CompanyID tinyint=1
	,@LeaveTypeID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				LeaveTypeID, 
  				LeaveTypeText
  		FROM dbo.LeaveTypeMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 LeaveTypeID= @LeaveTypeID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

