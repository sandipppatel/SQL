


CREATE PROCEDURE [Beta_usp_Get_JobSearchPriorityMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.JobSearchPriorityMaster
	-- Parameters	: Exec [usp_Get_JobSearchPriorityMaster] @JobSearchPriorityID=1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for JobSearchPriorityMaster table
	@CompanyID tinyint=1
	,@JobSearchPriorityID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				JobSearchPriorityID, 
  				JobSearchPriorityText
  		FROM dbo.JobSearchPriorityMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 JobSearchPriorityID= @JobSearchPriorityID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

