CREATE PROCEDURE [usp_Get_UserToken]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 29-11-2017
	-- Description	: Get User Token
	--Parameters	: Exec [usp_Get_UserToken] 'shaileshdesai@rangam.com'
	-- =============================================
	@UserEmail nvarchar(255)=null     
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		Select 1 -- Keep other below lines commented on demo DB.

		--Declare @UserID int =0

		--SELECT @UserID=UM.UserID 
		--FROM UserMaster Um WITH (NOLOCK)
		--WHERE UM.IsActive=1
		--		AND um.UserEmail=@UserEmail
		--		--AND UM.RoleID IN(14)
		--		AND UM.RoleID IN(14,8)
				
		--IF(@userID<>0)
		--	BEGIN
		--		IF NOT EXISTS (Select 1 From UserTokenTxn Where UserId = @UserID)
		--			BEGIN
		--				Select 0
		--			END
		--		Else
		--			BEGIN
		--				Select 1
		--			END				
		--	END
		--Else 
		--	BEGIN
		--		Select 1
		--	END

		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

