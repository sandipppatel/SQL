CREATE PROCEDURE [usp_Get_JobSearchPriorityMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20-01-2016
-- Description	: Get Single Record of dbo.JobSearchPriorityMaster
-- Parameters	: Exec [usp_Get_JobSearchPriorityMaster] @JobSearchPriorityID=1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for JobSearchPriorityMaster table
 @JobSearchPriorityID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				JobSearchPriorityID, 
  				JobSearchPriorityText
  		FROM dbo.JobSearchPriorityMaster WITH(NOLOCK)
  		WHERE JobSearchPriorityID= @JobSearchPriorityID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

