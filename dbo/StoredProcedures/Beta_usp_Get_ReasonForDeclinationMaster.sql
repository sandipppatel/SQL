

CREATE PROCEDURE [Beta_usp_Get_ReasonForDeclinationMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 16-08-2019
	-- Description	: ReasonForDeclinationMaster for individual ReasonForDeclinationID
	--Parameters	: Exec [Beta_usp_Get_ReasonForDeclinationMaster] @ReasonForDeclinationID=1
	-- =============================================
	@CompanyID tinyint=1
	,@ReasonForDeclinationID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT ReasonForDeclinationID
			,ReasonForDeclinationText
		FROM ReasonForDeclinationMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 ReasonForDeclinationID = @ReasonForDeclinationID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

