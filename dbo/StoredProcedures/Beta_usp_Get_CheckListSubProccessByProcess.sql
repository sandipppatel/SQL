

CREATE PROCEDURE [Beta_usp_Get_CheckListSubProccessByProcess]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 19-3-2019
	-- Description	: Check List Sub Process for individual ProcessID
	--Parameters	:	EXEC Beta_usp_Get_CheckListSubProccessByProcess 1,1
	-- =============================================
	@CompanyID tinyint=1
	,@ProcessID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ProcessID,
			SubProcessID
			,SubProcessName	as SubProccessName
			,SubProcessViewFile
			,SubProcessViewName
			,COUNT(0) over() AS TotalCount	
		FROM CheckListSubProcessMaster WITH(NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 ProcessID = @ProcessID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

