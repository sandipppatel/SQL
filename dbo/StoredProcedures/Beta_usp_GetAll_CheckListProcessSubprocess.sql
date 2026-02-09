CREATE PROCEDURE  [Beta_usp_GetAll_CheckListProcessSubprocess]
-- =============================================
	-- Author		: Sweta
	-- Create date	: 7-03-2019
	-- Description	: Get All Record for check list process and subprocess
	-- Parameters	: Exec [Beta_usp_GetAll_CheckListProcessSubprocess] 1
-- =============================================

	@CompanyID tinyint=1
	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

			SELECT CPM.ProcessID,CPM.ProcessName as ProccessName,CSPM.SubProcessID,CSPM.SubProcessName as SubProccessName,			
			Processcount=(SELECT count(ProcessID) from CheckListProcessMaster WITH(NOLOCK) ),--WHERE CompanyID=@CompanyID
			SubProcesscount=(SELECT count(0) from CheckListSubProcessMaster WITH(NOLOCK) ),--WHERE CompanyID=@CompanyID
			CSPM.HeadSubProcessID,
			CSPM.SubProcessViewName
			FROM CheckListProcessMaster CPM WITH(NOLOCK)
			INNER JOIN CheckListSubProcessMaster CSPM
			ON CPM.ProcessID=CSPM.ProcessID
			--WHERE CPM.CompanyID=@CompanyID
			GROUP BY CPM.ProcessID,CPM.ProcessName,CSPM.SubProcessID,CSPM.SubProcessName,CSPM.HeadSubProcessID,CSPM.SubProcessViewName
			ORDER BY CPM.ProcessID

	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

