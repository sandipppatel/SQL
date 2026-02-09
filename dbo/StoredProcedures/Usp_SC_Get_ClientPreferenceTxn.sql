



CREATE PROCEDURE [Usp_SC_Get_ClientPreferenceTxn]
	-- =============================================
	-- Author: Haresh Kyada
	-- Create date	: 09 SEP 2024
	-- Description	: ClientPreferenceTxn for individual Key Text
	-- =============================================
	@ClientID INT = 0
	,@KeyText VARCHAR(250) = NUll
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientPreferenceTxnID,ClientID,KeyText,ValueText
		FROM ClientPreferenceTxn WITH (NOLOCK)
		WHERE KeyText = @KeyText and ClientID = @ClientID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

