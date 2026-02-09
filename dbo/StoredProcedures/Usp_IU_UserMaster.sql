
CREATE PROCEDURE [Usp_IU_UserMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 27-01-2016
	-- Description	: Insert or update UserMaster for individual 
	-- Parameters	: Exec [Usp_IU_UserMaster] 
	-- Updated by	: SANDIP PATEL (29-08-2016 - Replace the Location ID Instead of OfficeLocation. Default value is 2 = Vadodara)
					--Shailesh Desai(16-09-2016 - Insert Remote Access User Login)
					--Shailesh Desai(14-10-2016 - Insert User Cell Phone)
	-- =============================================
	@UserID INT = 0
	,@UserEmail VARCHAR(255) = NULL
	,@Password VARCHAR(100) = NULL
	,@LocationID TINYINT = 2  -------- ( Default Value is 2 in Table )
	,@RoleID INT = 0
	,@IsActive BIT = 0
	,@IsRemote BIT = 0
	,@DisplayUserName VARCHAR(25) = NULL
	,@WorkPhone VARCHAR(25) = NULL
	,@Extension VARCHAR(5) = NULL
	,@CompanyID INT = 0
	,@IsCallScriptEnabled BIT = 0
	,@IsEligibleForIncentive BIT = 0
	,@ReportTo INT=NULL
	,@StartDate date = '2016-01-01'
	,@EndDate date = '2100-12-31'
	,@CellPhone VARCHAR(25) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (@StartDate is null OR @StartDate = '')
			BEGIN
				SET @StartDate = '2016-01-01'
			END
		IF (@EndDate is null OR @EndDate = '')
			BEGIN
				SET @EndDate = '2100-12-31'
			END


		IF (
				@UserEmail <> ''
				AND @UserEmail IS NOT NULL
				AND @Password <> ''
				AND @Password IS NOT NULL
				AND EXISTS (
						SELECT 1
						FROM RoleMaster WITH (NOLOCK)
						WHERE RoleID = @RoleID
						)
				AND EXISTS (
						SELECT 1
						FROM CompanyMaster WITH (NOLOCK)
						WHERE CompanyID = @CompanyID
						)
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM UserMaster WITH (NOLOCK)
						WHERE UserID = @UserID
						)
					)
			BEGIN
				INSERT INTO [dbo].UserMaster (
					UserEmail
					,Password
					,LocationID
					,RoleID
					,IsActive
					,IsRemote
					,DisplayUserName
					,WorkPhone
					,Extension
					,CompanyID
					,IsCallScriptEnabled
					,CellPhone
					)
				VALUES (
					@UserEmail
					,@Password
					,@LocationID
					,@RoleID
					,@IsActive
					,@IsRemote
					,@DisplayUserName
					,@WorkPhone
					,@Extension
					,@CompanyID
					,@IsCallScriptEnabled
					,@CellPhone
					)

				SET @ID = IDENT_CURRENT('UserMaster')

			END
			ELSE
			BEGIN
				UPDATE [dbo].UserMaster
				SET [Password] = @Password
					,LocationID = @LocationID
					,RoleID = @RoleID
					,IsActive = @IsActive
					,IsRemote = @IsRemote
					,DisplayUserName = @DisplayUserName
					,WorkPhone = @WorkPhone
					,Extension = @Extension
					,CompanyID = @CompanyID
					,IsCallScriptEnabled = @IsCallScriptEnabled
					,CellPhone = @CellPhone
				WHERE UserID = @UserID

				SET @ID = @UserID

			END
		END

		--tXN TABLES FOR USER
		IF(@ID<>0)
				BEGIN
				--USERACTIVE LOGIC-IF USER IS DEACTIVATED THAN NEED TO MAKE ENTRY IN UserActiveTo
				--SCENERIO 1:USER GENRATED FIRST TIME-ELSE PART INSERTS DATA IN UserActiveFrom
				--SCENERIO 2:UPDATING SAME DATA TO AVOID DUPLICATED INSERT CHECK CONDITION FOR EXISTING DATA
				--SCENERIO 3:DEACTIVATING USER ISACTIVE SHOULD BE 0 AND DATA FOR SAME USER SHOULDNOT EXIST IN UserActiveTo
				--SCENERIO 4:AGAIN MAKING USER ACTIVE NEED TO DELETE RECORD IN  UserActiveTo 
					IF(NOT EXISTS (SELECT 1
									FROM UserActiveTo WITH (NOLOCK)
										WHERE UserID = @ID )								
					AND @IsActive=0
					)
					BEGIN
						INSERT INTO [dbo].UserActiveTo(
											UserActiveToDate
											,UserID
											)
									VALUES(
										GETDATE()
										,@ID
										)
					END
					ELSE
					BEGIN
						DELETE FROM [dbo].UserActiveTo WHERE UserID = @ID 
						IF(NOT EXISTS (SELECT 1
									FROM UserActiveFrom WITH (NOLOCK)
										WHERE UserID = @ID)	)
						BEGIN
							INSERT INTO [dbo].UserActiveFrom(
											UserActiveFromDate
											,UserID
											)
										VALUES(	
											GETDATE()
											,@ID
										)
						END                    
					END



				--UserIncentive LOGIC-INSERT DATA IS USER IS ELIGIBLE 

					IF(EXISTS (
						SELECT 1
						FROM UserIncentive WITH (NOLOCK)
						WHERE UserID = @ID
						)
					)
					begin
						UPDATE [dbo].UserIncentive 
							SET IsEligible=@IsEligibleForIncentive
								,EffectiveDate=GETDATE()
						WHERE UserID = @ID
					end
					else IF(@IsEligibleForIncentive=1)
					BEGIN
						INSERT INTO [dbo].UserIncentive(
											 UserID
											,IsEligible
											,EffectiveDate
											)
									VALUES(								
									       @ID
									      ,@IsEligibleForIncentive
									      ,GETDATE()
										)
					END


				--User Report Authority
				if(@ID IS NOT NULL)
					BEGIN
						IF (
							NOT EXISTS (SELECT 1
										FROM UserReportAuthority WITH (NOLOCK)
										WHERE UserID = @ID
										)
							)
						BEGIN
							INSERT INTO [dbo].UserReportAuthority (
								UserID
								,ParentUserID
								)
							VALUES (
								@ID
								,@ReportTo
								)
						END
						ELSE
						BEGIN
							UPDATE [dbo].UserReportAuthority
								SET ParentUserID = @ReportTo
							WHERE UserID = @ID
						END
	
					END

					--User Remote Access
					if(@ID IS NOT NULL AND @IsRemote=1)
						BEGIN
							IF (
							NOT EXISTS (SELECT 1
										FROM RemoteUserLogin WITH (NOLOCK)
										WHERE UserID = @ID
										)
								)
								BEGIN
									INSERT INTO [dbo].RemoteUserLogin (
										UserID
										,StartDate
										,EndDate
										)
									VALUES (
										@ID
										,@StartDate
										,@EndDate
										)
								END
							ELSE
									BEGIN
										UPDATE [dbo].RemoteUserLogin
											SET StartDate = @StartDate,EndDate=@EndDate
										WHERE UserID = @ID
									END
						END
					ELSE
						BEGIN
							DELETE FROM [dbo].RemoteUserLogin WHERE UserID = @ID
						END

				END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

