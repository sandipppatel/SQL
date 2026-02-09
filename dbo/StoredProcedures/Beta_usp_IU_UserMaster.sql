

CREATE PROCEDURE [Beta_usp_IU_UserMaster]
	-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 09/13/2017
	-- Description	: Insert or update UserMaster for individual 
	-- Parameters	: Exec [Usp_IU_UserMaster] 
	-- Updated by	: SANDIP PATEL (29-08-2016 - Replace the Location ID Instead of OfficeLocation. Default value is 2 = Vadodara)
					--Shailesh Desai(16-09-2016 - Insert Remote Access User Login)
					--Shailesh Desai(14-10-2016 - Insert User Cell Phone)
					-- Sweta Rana(23-10-2019 -- Insert LinkedIn Profile Url)
					-- Update by: shailesh desai on 14 March 2023 - Change password to password hash for security : feedback by Pfizer
					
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
	,@IsCallScriptEnabled BIT = 0
	,@IsEligibleForIncentive BIT = 0
	,@ReportTo INT=NULL
	,@StartDate date = '2016-01-01'
	,@EndDate date = '2100-12-31'
	,@CellPhone VARCHAR(25) = NULL
	,@CreatedOrModifiedBy INT=0
	,@CompanyID TINYINT = 0
	,@LinkedInProfileUrl varchar(500)=NULL
	,@IsTwoStepEnable AS BIT = 0
	,@PasswordHashEncoded NVARCHAR(2048) = NULL
	,@Salt	VARBINARY(32)	= NULL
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
		  IF DATEPART(year, @EndDate)  = 9999 
			 BEGIN
				SET @StartDate = '2016-01-01'
				SET @EndDate = '2100-12-31'
			 END		

		IF (
				@UserEmail <> ''
				AND @UserEmail IS NOT NULL				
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
						,LinkedInProfileUrl
						,IsTwoStepEnable
						,PasswordHashEncoded
						,Salt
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
						,@LinkedInProfileUrl
						,@IsTwoStepEnable
						,@PasswordHashEncoded
						,@Salt
						)

					SET @ID = IDENT_CURRENT('UserMaster')
				
					INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)
					SELECT 'UserMaster','INSERT-'+CAST(@IsActive as varchar),@ID,@CreatedOrModifiedBy,GETDATE(),@CompanyID

					--usr default Goal
					if(@RoleID in(8,36,35,13))
						BEGIN
							INSERT INTO UserPerformanceGoals(UserID,GoalStartDate,GoalEndDate,GoalDuration,SubmissionGoal,InterviewGoal,StartGoal,GPGoal,CreatedBy,CreatedDate,ModifiedBy,ModifiedDate,CompanyID)
							SELECT 
							@ID
							,GoalStartDate=GETDATE()--DATEADD(yy, DATEDIFF(yy, 0, GETDATE()), 0)
							,GoalEndDate=DATEADD(yy, DATEDIFF(yy, 0, GETDATE()) + 1, -1)
							,GoalDuration=2 -- duration by week
							,SubmissionGoal=CASE WHEN @RoleID=14 THEN 10.0
								WHEN  @RoleID=13 THEN 10.0
								WHEN  @RoleID=35 THEN 10.0
								WHEN  @RoleID=36 THEN 6.0
								WHEN  @RoleID=8 THEN 6.0
								END
							,InterviewGoal=CASE WHEN @RoleID=14 THEN 2.0
								WHEN  @RoleID=13 THEN 2.0
								WHEN  @RoleID=35 THEN 2.0
								WHEN  @RoleID=36 THEN 1.0
								WHEN  @RoleID=8 THEN 1.0
								END
							,StartGoal=CASE WHEN @RoleID=14 THEN 1.0
								WHEN  @RoleID=13 THEN 1.0
								WHEN  @RoleID=35 THEN 1.0
								WHEN  @RoleID=36 THEN 1.0
								WHEN  @RoleID=8 THEN 1.0
								END
							,GPGoal=CASE WHEN @RoleID=14 THEN 3.0
								WHEN  @RoleID=13 THEN 3.0
								WHEN  @RoleID=35 THEN 2.0
								WHEN  @RoleID=36 THEN 1.0
								WHEN  @RoleID=8 THEN 2.0
								END
							,CreatedBy=55
							,CreatedDate=GETDATE()
							,ModifiedBy=55
							,ModifiedDate=GETDATE()
							,CompanyID=@CompanyID
						END
					--usr default Goal END

				END
			ELSE
				BEGIN
				DECLARE @CurRoleID INT = 0;

				SET @CurRoleID = (SELECT RoleID From UserMaster WITH(NOLOCK) WHERE UserID = @UserID)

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
						,LinkedInProfileUrl=@LinkedInProfileUrl
						,IsTwoStepEnable=@IsTwoStepEnable
						,PasswordHashEncoded = @PasswordHashEncoded
						,Salt = @Salt
					WHERE UserID = @UserID

					SET @ID = @UserID

					IF(@CurRoleID != @RoleID)
						BEGIN
							INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID,ExistingID)
							SELECT 'UserMaster','UPDATE Role',@ID,@CreatedOrModifiedBy,GETDATE(),@CompanyID,@CurRoleID
						END

					IF(@IsActive=0)
						BEGIN
							UPDATE UserCompanyTxn SET IsActive=@IsActive
								WHERE UserID=@UserID
							
							INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)
							SELECT 'UserCompanyTxn','UPDATE',@ID,@CreatedOrModifiedBy,GETDATE(),@CompanyID

							UPDATE FromEmailMaster SET IsActive=@IsActive
								WHERE UserID=@UserID
							
							INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)
							SELECT 'FromEmailMaster','UPDATE',@ID,@CreatedOrModifiedBy,GETDATE(),@CompanyID

						END
					INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)
					SELECT 'UserMaster','UPDATE-'+CAST(@IsActive as varchar),@ID,@CreatedOrModifiedBy,GETDATE(),@CompanyID

					--INSERT INTO UserMasterLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)
					--SELECT 'UserMaster',@IsActive,@ID,@CreatedOrModifiedBy,GETDATE(),@CompanyID
				END
		END

		--tXN TABLES FOR USER
		IF(@ID<>0)
				BEGIN
				--make entry for clientuser txn for if new user created then default entry for inhouse client -Rangam Consultnats Inc.

				EXEC Usp_SC_IU_ClientUserTxn      
                                  @RoleID = @RoleID,      
                                  @ClientID = 110,--inhouse client ID      
                                  @UserID = @ID;      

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
											,CompanyID
											)
									VALUES(
										GETDATE()
										,@ID
										,@CompanyID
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
											,CompanyID
											)
										VALUES(	
											GETDATE()
											,@ID
											,@CompanyID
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
								,CompanyID=@CompanyID
						WHERE UserID = @ID
					end
					else IF(@IsEligibleForIncentive=1)
					BEGIN
						INSERT INTO [dbo].UserIncentive(
											 UserID
											,IsEligible
											,EffectiveDate
											,CompanyID
											)
									VALUES(								
									       @ID
									      ,@IsEligibleForIncentive
									      ,GETDATE()
										  ,@CompanyID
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
								,CompanyID
								)
							VALUES (
								@ID
								,@ReportTo
								,@CompanyID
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
										,CompanyID
										)
									VALUES (
										@ID
										,@StartDate
										,@EndDate
										,@CompanyID
										)

										INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)
						SELECT 'RemoteUserLogin','INSERT-'+CAST(@IsRemote AS varchar),@ID,@CreatedOrModifiedBy,GETDATE(),@CompanyID
								END

							ELSE
									BEGIN
										UPDATE [dbo].RemoteUserLogin
											SET StartDate = @StartDate,EndDate=@EndDate
										WHERE UserID = @ID

										INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)
									SELECT 'RemoteUserLogin','UPDATE-'+CAST(@IsRemote as varchar),@ID,@CreatedOrModifiedBy,GETDATE(),@CompanyID
									END
									
						END
					ELSE
						BEGIN
							DELETE FROM [dbo].RemoteUserLogin WHERE UserID = @ID

							INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)
									SELECT 'RemoteUserLogin','UPDATE-'+CAST(@IsRemote as varchar),@ID,@CreatedOrModifiedBy,GETDATE(),@CompanyID
						END
						
					

					--	INSERT INTO UserMasterLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)
					--SELECT 'RemoteUserLogin',@IsRemote,@ID,@CreatedOrModifiedBy,GETDATE(),@CompanyID

				END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

