CREATE PROCEDURE [usp_GetUserLogin_ML]
-- =============================================
	-- Author:Haresh Kyada
	-- Create date: 07-06-2018
	-- Description: check user is exist or not for smart sourcepros
	-- Parameters :	Exec [usp_GetUserLogin_ML] 'haresh@rangam.com','rangam@123'
	
-- =============================================
	-- Add the parameters for the stored procedure here	
	@UserEmail nvarchar(255)=null 
    ,@Password  nvarchar(100)=null	
AS
BEGIN
	BEGIN TRY
		DECLARE @pass VARCHAR(500)
		DECLARE @UserID INT=0
		--SELECT @pass=dbo.udf_EncryDecry(@Password,1)
		SELECT @pass=@Password
		SELECT @UserID=userID from UserMaster WITH(NOLOCK) 
			WHERE UserEmail=@UserEmail AND Password=@pass AND IsActive=1
		IF @UserID>0
			BEGIN
				EXEC Usp_Get_UserMaster @UserID=@UserID,@Email=@UserEmail
			END
		
	END TRY     
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

