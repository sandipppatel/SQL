

CREATE PROCEDURE [Beta_usp_GetAll_RangamCaresCaseMaster]
	-- =============================================
	-- Author		: SHAILESH DESAI
	-- Create date	: 06-Feb-2019
	-- Description	: Get All Record of dbo.RangamCaresCaseMaster
	-- Parameters	: Exec [Beta_usp_GetAll_RangamCaresCaseMaster] 
	/*Parameters will pass soon*/
	-- =============================================
	-- Parameters for RangamCaresCaseMaster Table
	@CompanyID tinyint=1	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;		

		SELECT CaseStatusID
			,CaseStatusName
			,COUNT(0) OVER () AS TotalCount
		FROM dbo.RCCaseStatusMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

