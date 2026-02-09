CREATE PROCEDURE [Usp_Get_RefTypeMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: RefTypeMaster for individual RefTypeID
	--Parameters	: Exec [Usp_Get_RefTypeMaster] @RefTypeID=1
	-- =============================================
	@RefTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT RefTypeID
			,RefTypeText
		FROM RefTypeMaster WITH (NOLOCK)
		WHERE RefTypeID = @RefTypeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

