

CREATE PROCEDURE [Beta_usp_Get_RefTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: RefTypeMaster for individual RefTypeID
	--Parameters	: Exec [Usp_Get_RefTypeMaster] @RefTypeID=1
	-- =============================================
	@CompanyID tinyint=1
	,@RefTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT RefTypeID
			,RefTypeText
		FROM RefTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 RefTypeID = @RefTypeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

