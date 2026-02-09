

CREATE PROCEDURE [Beta_usp_Get_MailProtocolMaster]
	-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 09/13/2017
	-- =============================================
	@MailProtocolID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT MailProtocolID
				,ProtocolName
		FROM MailProtocolMaster WITH (NOLOCK)
		WHERE MailProtocolID= @MailProtocolID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

