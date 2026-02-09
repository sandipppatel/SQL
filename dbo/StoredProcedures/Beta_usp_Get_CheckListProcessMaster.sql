


CREATE PROCEDURE [Beta_usp_Get_CheckListProcessMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 26-2-2019
	-- Description	: Check List Process for individual ProcessID
	--Parameters	: Exec [Beta_usp_Get_CheckListProcessMaster] @ProcessID=1
	-- =============================================
	@CompanyID tinyint=1
	,@ProcessID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ProcessID
			,ProcessName as ProccessName
			,CompanyID
			,DisplayOrder
			,ProcessViewFile as ViewPath
		FROM CheckListProcessMaster WITH(NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 ProcessID = @ProcessID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

