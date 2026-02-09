


CREATE PROCEDURE [Beta_usp_Get_ConditionMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 09-09-2019
	-- Description	: ConditionMaster for individual ConditionID
	--Parameters	: Exec [Usp_Get_ConditionMaster] @ConditionID=1
	-- =============================================
	@CompanyID tinyint=1
	,@ConditionID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT ConditionID
			,ConditionText
			,CompanyID
		FROM ConditionMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 ConditionID = @ConditionID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

