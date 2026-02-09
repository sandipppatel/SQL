

CREATE PROCEDURE [Beta_usp_Get_ReasonForNotHiredMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 19-8-2019
	-- Description	: ReasonForNotHiredMaster for individual ReasonForNotHiredID
	--Parameters	: Exec [Beta_usp_Get_ReasonForNotHiredMaster] @ReasonForNotHiredID=1
	-- =============================================
	@CompanyID tinyint=1
	,@ReasonForNotHiredID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT ReasonForNotHiredID,
		ReasonForNotHiredText
		FROM ReasonForNotHiredMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 ReasonForNotHiredID = @ReasonForNotHiredID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

