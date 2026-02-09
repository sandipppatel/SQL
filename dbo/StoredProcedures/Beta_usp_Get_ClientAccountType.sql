

CREATE PROCEDURE [Beta_usp_Get_ClientAccountType]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 18-01-2016
	-- Description	: ClientAccountType for individual ClientAccountTypeID
	--Parameters	: Exec [Usp_Get_ClientAccountType] @ClientAccountTypeID=1
	-- =============================================
	@ClientAccountTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientAccountTypeID
			,Perfix
			,ClientAccountName
		FROM ClientAccountType WITH (NOLOCK)
		WHERE ClientAccountTypeID = @ClientAccountTypeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

