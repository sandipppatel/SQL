


CREATE PROCEDURE [Beta_usp_Get_JobTitleMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.JobTitleMaster
	-- Parameters	: Exec [usp_Get_JobTitleMaster] 0,N'Technology Manager, Client Operating System Configuration Management'
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for JobTitleMaster table
	@CompanyID tinyint=1
	,@JobTitleID int =0 
	,@JobTitleText VARCHAR(200) = NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				JobTitleID, 
  				JobTitleText
  		FROM dbo.JobTitleMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 (
			JobTitleID= @JobTitleID 
			or RTRIM(LTRIM(JobTitleText))=RTRIM(LTRIM(@JobTitleText)))
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

