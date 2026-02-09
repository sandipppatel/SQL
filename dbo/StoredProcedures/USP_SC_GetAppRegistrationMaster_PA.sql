/*
-- =============================================
	--Author		: Prem
	--Created On	: 6/09/2025
	-- Description	: To get Azure registration information
	--Parameters	: EXEC [dbo].[USP_SC_GetAppRegistrationMaster_PA]	
	-- =============================================
*/
CREATE PROCEDURE [dbo].[USP_SC_GetAppRegistrationMaster_PA]
	
AS
BEGIN
	SET NOCOUNT ON;

	SELECT TOP 1 AppRegistrationID, ClientID,ClientSecret,Scope, TokenUrl from AppRegistrationMaster
END

GO

