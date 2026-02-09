

CREATE PROCEDURE [Usp_Get_UserSMS_Acess]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 13-02-2018
	-- Description	: Get User Record for check SMS access and if user is  deactivate 
	--Parameters	: Exec [Usp_Get_UserSMS_Acess]
	-- =============================================
	@UserID INT = 0
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
			Select ISNULL(1,0) 
			From UserSMSAccess
			WHERE userID=@UserID AND IsAccess = 1
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

