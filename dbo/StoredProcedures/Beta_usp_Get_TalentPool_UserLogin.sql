CREATE PROCEDURE [Beta_usp_Get_TalentPool_UserLogin]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 04/12/2021
-- =============================================
@Email nvarchar(255)=null 
,@Password  nvarchar(100)=null
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
		
	
			SELECT FirstName as DisplayUserName
			,RoleID
			,TalentPoolContactID as UserID
			,1 as IsRemote 
			,Email as UserEmail
			,CompanyID
			From TalentPoolContactMaster Um with (nolock)
			WHERE UM.IsActive=1 
				AND um.Email=@Email
				AND um.[Password]=@Password
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

