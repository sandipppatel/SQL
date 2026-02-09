CREATE PROCEDURE [usp_Get_JobTitleMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20-01-2016
-- Description	: Get Single Record of dbo.JobTitleMaster
-- Parameters	: Exec [usp_Get_JobTitleMaster] 0,N'Technology Manager, Client Operating System Configuration Management'
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for JobTitleMaster table
 @JobTitleID int =0 
,@JobTitleText VARCHAR(200) = NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				JobTitleID, 
  				JobTitleText
  		FROM dbo.JobTitleMaster WITH(NOLOCK)
  		WHERE 
			JobTitleID= @JobTitleID 
			or RTRIM(LTRIM(JobTitleText))=RTRIM(LTRIM(@JobTitleText))
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

