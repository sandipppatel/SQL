

CREATE PROCEDURE [Beta_usp_Get_CheckListSubProcessMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 26-2-2019
	-- Description	: Check List Sub Process for individual SubProcessID
	--Parameters	: Exec [Beta_usp_Get_CheckListSubProcessMaster] 1,33,1
	-- =============================================
	@CompanyID tinyint=1
	,@SubProcessID INT = 0
	,@ProcessID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT SubProcessID
			,SubProcessName as SubProccessName
			,csp.ProcessID
			,IsNotes
			,IsAttachment
			,IsEmail
			,IsReceivedYN
			,cp.ProcessName as ProccessName	
			,HeadSubProcessID	as HeadSubProccessID	
			,COUNT(0) over() AS TotalCount
			,InputTypeID 
			,SubProcessViewFile as ViewPath
			,SubProcessViewName as ViewName
		FROM CheckListSubProcessMaster csp WITH(NOLOCK)
		INNER JOIN CheckListProcessMaster cp WITH(NOLOCK)
		ON csp.ProcessID=cp.ProcessID 
		WHERE csp.CompanyID=@CompanyID 
		AND csp.SubProcessID=@SubProcessID
			AND	 csp.ProcessID = @ProcessID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

