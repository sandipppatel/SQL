


CREATE PROCEDURE [Beta_usp_Get_JobTypeMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.JobTypeMaster
	-- Parameters	: Exec [usp_Get_JobTypeMaster] 1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for JobTypeMaster table
	@CompanyID tinyint=1
	,@JobTypeID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				JobTypeID, 
  				JobTypeText
  		FROM dbo.JobTypeMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 JobTypeID= @JobTypeID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

