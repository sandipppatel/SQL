CREATE PROCEDURE [usp_Update_CaseWorker]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 23-01-2016
-- Description	: Update case worker password if chnaged in sourcevets 
-- Parameters	: Exec [usp_Update_CaseWorker]
						
-- =============================================
@UserEmail varchar(255)=NULL
,@Password varchar(100)=NULL
,@IsActive bit=1
,@DisplayUserName varchar(100)=NULL
,@WorkPhone varchar(100)=NULL
,@Extension varchar(100)=NULL
,@CellPhone varchar(100)=NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		DECLARE @ID INT =0
		IF(@UserEmail IS NOT NULL)
			BEGIN
				IF EXISTS (
						SELECT 1
						FROM UserMaster WITH (NOLOCK)
						WHERE UserEmail=@UserEmail
						)
					
					BEGIN
						Update UserMaster set [Password]=@Password,
							DisplayUserName=@DisplayUserName
							,WorkPhone=@WorkPhone
							,CellPhone=@CellPhone
							,Extension=@Extension
							,IsActive=@IsActive

							WHERE UserEmail=@UserEmail
					END
				ELSE
					BEGIN
						INSERT INTO UserMaster(UserEmail
							,Password
							,RoleID
							,IsActive
							,IsRemote
							,DisplayUserName
							,WorkPhone
							,Extension
							,CompanyID
							,IsCallScriptEnabled
							,LocationID
							,CellPhone
						)VALUEs(@UserEmail,
							@Password,
							19,
							@IsActive,
							1,
							@DisplayUserName
							,@WorkPhone
							,@Extension
							,1
							,0
							,4
							,@CellPhone)

						SET @ID = IDENT_CURRENT('UserMaster')
						
						IF(@ID IS NOT NULL	AND @ID<>0)
							BEGIN
								INSERT INTO UserCompanyTxn(
									UserID
									,ClientAccountTypeID
									,FromEmailID
									,IsActive
									,IsDefaultLogin
									)
								VALUES(@ID
									,1 --BY DEFAULT CLIENT ACCOUNT TYPE IS RCI ACCOUNT
									,207 -- BY DEFAULT FromEmailID 95 local when goes live set new 
									,1 -- by default case worker account is active if new 
									,1 -- by default IsDefaultLogin true 
									)
							END

					END
					
			END
  		   
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

