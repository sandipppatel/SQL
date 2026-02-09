CREATE PROCEDURE [Usp_IU_UserBreakTime]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 27-01-2016
	-- Description	: Insert or update UserBreakTime for individual 
	/*Parameters	: Exec [Usp_IU_UserBreakTime] 
*/
	-- =============================================
	@UserStatusID INT = 0
	,@UserID INT = 0
	,@IsAutoLogout bit=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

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
									INSERT INTO [dbo].UserBreakTime (UserID,OutTime)
										VALUES (@UserID,@aot)
									SET @ID = IDENT_CURRENT('UserBreakTime')
								END
							ELSE
								BEGIN
									select @dit=DATEADD(MINUTE,-5,@dot)
									update UserBreakTime set OutTime=@dit,InTime=null where UserStatusID=@ID									
								END
						END
					ELSE
						INSERT INTO [dbo].UserBreakTime (UserID,OutTime)
							VALUES (@UserID,GETDATE())

						SET @ID = IDENT_CURRENT('UserBreakTime')
				END
			END
			ELSE
				BEGIN
					UPDATE [dbo].UserBreakTime
						SET InTime = GETDATE()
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

