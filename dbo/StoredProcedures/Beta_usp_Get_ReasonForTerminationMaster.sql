


CREATE PROCEDURE [Beta_usp_Get_ReasonForTerminationMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 16-8-2019
	-- Description	: ReasonForTerminationMaster for individual ReasonForTerminationID
	--Parameters	: Exec [Beta_usp_Get_ReasonForTerminationMaster] @ReasonForTerminationID=1
	-- =============================================
	@CompanyID tinyint=1
	,@ReasonForTerminationID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT ReasonForTerminationID,
		ReasonForTerminationText
		FROM ReasonForTerminationMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 ReasonForTerminationID = @ReasonForTerminationID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

