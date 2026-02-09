
CREATE PROCEDURE [Beta_usp_IU_UserBreakTime]
	-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 09/13/2017
	-- Description	: Insert or update UserBreakTime for individual 
	/*Parameters	: Exec [Usp_IU_UserBreakTime] 
*/
	-- =============================================
	@UserStatusID INT = 0
	,@UserID INT = 0
	,@IsAutoLogout bit=0
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF @CompanyID IS NULL OR @CompanyID=0
			BEGIN
				SELECT @CompanyID=um.CompanyID From UserMaster Um WITH (NOLOCK) WHERE UserID=@UserID
			END
		DECLARE @ID INT=NULL
		
			IF (
					NOT EXISTS (
						SELECT 1
						FROM UserBreakTime WITH (NOLOCK)
						WHERE UserStatusID = @UserStatusID
						)
					)
			BEGIN
				IF (EXISTS (SELECT 1
						FROM UserMaster WITH (NOLOCK)
						WHERE UserID = @UserID
					))
				BEGIN

					IF(@IsAutoLogout=1)
						BEGIN
							declare @dot datetime
							declare @dit datetime
							declare @diffminute  int 
							DECLARE @aot datetime=DATEADD(minute,-5,getdate())

							select @dot=OutTime,@dit=InTime,@ID=UserStatusID
								 from UserBreakTime 
								 where 
									UserID=@UserID
									and @aot>=OutTime and @aot<=InTime

							IF @ID IS NULL
								BEGIN
									INSERT INTO [dbo].UserBreakTime (UserID,OutTime,CompanyID)
										VALUES (@UserID,@aot,@CompanyID)
									SET @ID = IDENT_CURRENT('UserBreakTime')
								END
							ELSE
								BEGIN
									select @dit=DATEADD(MINUTE,-5,@dot)
									update UserBreakTime set OutTime=@dit,InTime=null
									,CompanyID=@CompanyID
									 where UserStatusID=@ID									
								END
						END
					ELSE
						INSERT INTO [dbo].UserBreakTime (UserID,OutTime,CompanyID)
							VALUES (@UserID,GETDATE(),@CompanyID)

						SET @ID = IDENT_CURRENT('UserBreakTime')
				END
			END
			ELSE
				BEGIN
					UPDATE [dbo].UserBreakTime
						SET InTime = GETDATE()
							,CompanyID=@CompanyID
					WHERE UserStatusID = @UserStatusID
				SET @ID = @UserStatusID
			END		

		SELECT @ID 
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

