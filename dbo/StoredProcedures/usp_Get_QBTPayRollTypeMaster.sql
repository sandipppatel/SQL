

CREATE PROCEDURE [usp_Get_QBTPayRollTypeMaster]
	-- =============================================
	-- Author		: Nehal T
	-- Create date	: 10-07-2016
	-- Description	: QBTPayRollTypeMaster for individual QBTPayRollType
	--Parameters	: Exec [Usp_Get_QBTPayRollTypeMaster] @QBTPayRollTypeID=1
	-- =============================================
	@QBTPayRollTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT QBTPayRollTypeID
			,QBTPayRollTypeText			
		FROM QBTPayRollTypeMaster WITH (NOLOCK)
		WHERE QBTPayRollTypeID = @QBTPayRollTypeID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

