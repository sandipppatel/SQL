

CREATE PROCEDURE [Beta_usp_Get_CompanyServerMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 19-01-2016
	-- Description	: CompanyServerMaster for individual CompanyServerID
	--Parameters	: Exec [Usp_Get_CompanyServerMaster] @CompanyServerID=1
	-- =============================================
	@CompanyServerID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT CompanyServerID
			,ServerName
			,Port
			,MailProtocolID
			,IsSSLRequired
			,IsActive
			,CompanyID
		FROM CompanyServerMaster WITH (NOLOCK)
		WHERE CompanyServerID = @CompanyServerID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

