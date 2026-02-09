

CREATE PROCEDURE [Beta_usp_Get_QBTPayRollTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: QBTPayRollTypeMaster for individual QBTPayRollType
	--Parameters	: Exec [Usp_Get_QBTPayRollTypeMaster] @QBTPayRollTypeID=1
	-- =============================================
	@CompanyID tinyint=1
	,@QBTPayRollTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT QBTPayRollTypeID
			,QBTPayRollTypeText			
		FROM QBTPayRollTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 QBTPayRollTypeID = @QBTPayRollTypeID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

