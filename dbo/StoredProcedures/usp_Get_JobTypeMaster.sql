CREATE PROCEDURE [usp_Get_JobTypeMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20-01-2016
-- Description	: Get Single Record of dbo.JobTypeMaster
-- Parameters	: Exec [usp_Get_JobTypeMaster] 1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for JobTypeMaster table
 @JobTypeID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				JobTypeID, 
  				JobTypeText
  		FROM dbo.JobTypeMaster WITH(NOLOCK)
  		WHERE JobTypeID= @JobTypeID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

