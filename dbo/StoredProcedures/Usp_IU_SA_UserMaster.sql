

CREATE PROCEDURE [Usp_IU_SA_UserMaster]
-- =============================================
-- Author: Nikita Shah
-- Create date	: 27-01-2016
-- Description	: Insert or update UserMaster for individual 
-- Parameters	: Exec [Usp_IU_UserMaster] 
-- Updated by	: SANDIP PATEL (29-08-2016 - Replace the Location ID Instead of OfficeLocation. Default value is 2 = Vadodara)
--Shailesh Desai(16-09-2016 - Insert Remote Access User Login)
--Shailesh Desai(14-10-2016 - Insert User Cell Phone)
-- Revised : Brijesh, 19-04-2022, Add New Field in UserMAster @CountryID For CAB 7845
-- Revised : Brijesh, 20-04-2022, Made Some Changes Related To @LocationID
-- Revised : Ravisha, 14/12/2022, Save source information about User in UserMaster, from where it is saved.(Portal,ATS,CommunityPortal)
-- Revised: by vaibhavi raval on 28 Feb 2023 - Change password to password hash for security : feedback by Pfizer
-- Revised: by ravisha joshi on 31 Mar 2023 - removed condition of password not null for creating new user
-- =============================================
@UserID							INT          = 0,
@UserEmail						VARCHAR(255) = NULL,
@Password						VARCHAR(100) = NULL,
@LocationID						INT      = 0, -------- ( Default Value was 2 in Table chenged by briesh)
@RoleID							INT          = 0,
@IsActive						BIT          = 0,
@IsRemote						BIT          = 0,
@DisplayUserName				VARCHAR(25)  = NULL,
@WorkPhone						VARCHAR(25)  = NULL,
@Extension						VARCHAR(5)   = NULL,
@CompanyID						INT          = 0,
@IsCallScriptEnabled			BIT          = 0,
@IsEligibleForIncentive			BIT          = 0,
@ReportTo						INT          = NULL,
@StartDate						DATE         = '2016-01-01',
@EndDate						DATE         = '2100-12-31',
@CellPhone						VARCHAR(25)  = NULL,
@WhichSocialMedia				VARCHAR(50)  = 'LinkedIn',
@ProfileUrl						VARCHAR(250) = NULL,
@UID							INT OUTPUT,
@JobTitleID						INT = NULL, -- Added | Anthony Mallgren, 22 March 2021, CAB 3712
@JobEmailNotificationTypeID		INT      = 0,
@UserEmailLocationNotifications AS USEREMAILLOCATIONNOTIFICATIONTYPE READONLY, -- Added by Anthony Mallgren, Mar 2021, CAB 3707 
@CountryID						INT      = 1,
@RegistrationSource				VARCHAR(50)	= NULL,
@PasswordHashEncoded 			NVARCHAR(2048) = NULL,
@Salt							VARBINARY(32) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ID INT;
			    IF @LocationID IS NULL
                OR @LocationID = 0
                 BEGIN
                   select TOP 1 @LocationID = LocationID from LocationMaster 
				   Where CountryID=@Countryid
                 END;
             IF(@StartDate IS NULL
                OR @StartDate = '')
                 BEGIN
                     SET @StartDate = '2016-01-01';
                 END;
             IF(@EndDate IS NULL
                OR @EndDate = '')
                 BEGIN
                     SET @EndDate = '2100-12-31';
                 END;
             DECLARE @SocialSiteId INT=
             (
                 SELECT TOP 1 ISNULL(SocialSiteId, 0)
                 FROM SocialSiteMaster
                 WHERE SocialSiteName = @WhichSocialMedia
             );
             IF(@UserEmail <> ''
                AND @UserEmail IS NOT NULL
                --AND @Password <> ''
                --AND @Password IS NOT NULL
                AND EXISTS
               (
                   SELECT 1
                   FROM RoleMaster WITH (NOLOCK)
                   WHERE RoleID = @RoleID
               )
                AND EXISTS
               (
                   SELECT 1
                   FROM CompanyMaster WITH (NOLOCK)
                   WHERE CompanyID = @CompanyID
               ))
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM UserMaster WITH (NOLOCK)
                           WHERE UserEmail = @UserEmail
                       ))
                         BEGIN
                             -- IF (Select COUNT(1) from UserMaster UM WITH(NOLOCK) 
                             --INNER JOIN CompanyMaster CM WITH(NOLOCK) ON CM.CompanyID = UM.CompanyID 
                             --WHERE LTRIM(RTRIM(UPPER(CM.CompanyName)))= LTRIM(RTRIM(UPPER(@CompanyName))))>5
                  --BEGIN
                             --RETURN 
                             --END
                             INSERT INTO [dbo].UserMaster
                             (UserEmail,
                              Password,
                              LocationID,
                              RoleID,
                              IsActive,
                              IsRemote,
                              DisplayUserName,
                              WorkPhone,
                              Extension,
                              CompanyID,
                              IsCallScriptEnabled,
                              CellPhone,
                              CreatedDate,
                              ModifiedDate,
							  JobTitleID, -- Added | Anthony Mallgren, 22 March 2021, CAB 3712
							  CountryID,
							  RegistrationSource ,
							  PasswordHashEncoded,
							  Salt
                             )
                             VALUES
                             (@UserEmail,
                              @Password,
                              @LocationID,
                              @RoleID,
                              @IsActive,
                              1,
                              @DisplayUserName,
                              @WorkPhone,
                              @Extension,
                              @CompanyID,
                              @IsCallScriptEnabled,
                              @CellPhone,
                              GETDATE(),
                              NULL,
							  @JobTitleID, -- Added | Anthony Mallgren, 22 March 2021, CAB 3712
							  @CountryID,
							  @RegistrationSource,
							  @PasswordHashEncoded,
							  @Salt
                             );
                             SET @ID = IDENT_CURRENT('UserMaster');
                             IF @ProfileUrl IS NOT NULL
                                AND @ProfileUrl <> ''
                                 BEGIN
                                     INSERT INTO dbo.UserSocialSite(SocialSiteId,ProfileUrl,UserId)
                                     VALUES
                                     (@SocialSiteId,
                                      @ProfileUrl,
                                      @ID
                                     );
                                 END;
                         END;
                     ELSE
                         BEGIN
                             UPDATE [dbo].UserMaster
                               SET
                                   [Password] = @Password,
                                   LocationID = @LocationID,
                                   RoleID = @RoleID,
                                   IsActive = @IsActive,
                                   IsRemote = 1,
                                   DisplayUserName = @DisplayUserName,
                                   WorkPhone = @WorkPhone,
                                   Extension = @Extension,
                                   CompanyID = @CompanyID,
                                   IsCallScriptEnabled = @IsCallScriptEnabled,
                                   CellPhone = @CellPhone,
                                   ModifiedDate = GETDATE(),
								   JobTitleID = @JobTitleID ,-- Added | Anthony Mallgren, 22 March 2021, CAB 3712
								   CountryID = @CountryID ,
								   PasswordHashEncoded = @PasswordHashEncoded,
								   Salt = @Salt
                             WHERE UserEmail = @UserEmail;
                             SET @ID =
                             (
                                 SELECT TOP 1 UserID
                                 FROM UserMaster
       WHERE UserEmail = @UserEmail
                             );
                             IF @ProfileUrl IS NOT NULL
                                AND @ProfileUrl <> ''
                                 BEGIN
                                     UPDATE dbo.UserSocialSite
                                       SET
                                           ProfileUrl = @ProfileUrl
                                     WHERE UserId = @ID;
                     END;
                         END;
                 END;

             --tXN TABLES FOR USER
             IF(@ID <> 0)
                 BEGIN
                     DECLARE @ComID INT= NULL;
                     SET @ComID = CONVERT(INT, @CompanyID);
                     --USERACTIVE LOGIC-IF USER IS DEACTIVATED THAN NEED TO MAKE ENTRY IN UserActiveTo
                     --SCENERIO 1:USER GENRATED FIRST TIME-ELSE PART INSERTS DATA IN UserActiveFrom
                     --SCENERIO 2:UPDATING SAME DATA TO AVOID DUPLICATED INSERT CHECK CONDITION FOR EXISTING DATA
                     --SCENERIO 3:DEACTIVATING USER ISACTIVE SHOULD BE 0 AND DATA FOR SAME USER SHOULDNOT EXIST IN UserActiveTo
                     --SCENERIO 4:AGAIN MAKING USER ACTIVE NEED TO DELETE RECORD IN  UserActiveTo 
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM UserActiveTo WITH (NOLOCK)
                           WHERE UserID = @ID
                       )
                        AND @IsActive = 0)
                         BEGIN
                             INSERT INTO [dbo].UserActiveTo
                             (UserActiveToDate,
                              UserID,
                              CompanyID
                             )
                             VALUES
                             (GETDATE(),
                              @ID,
                              @ComID
                             );
                         END;
                     ELSE
                         BEGIN
                             DELETE FROM [dbo].UserActiveTo
                             WHERE UserID = @ID;
                             IF(NOT EXISTS
                               (
                                   SELECT 1
                                   FROM UserActiveFrom WITH (NOLOCK)
                                   WHERE UserID = @ID
                               ))
                                 BEGIN
                                     INSERT INTO [dbo].UserActiveFrom
                                     (UserActiveFromDate,
                                      UserID,
                                      CompanyID
                                     )
                                     VALUES
                                     (GETDATE(),
                                      @ID,
                                      @ComID
                                     );
                                 END;
                         END;



                     --UserIncentive LOGIC-INSERT DATA IS USER IS ELIGIBLE 

                     IF(EXISTS
                       (
                           SELECT 1
                           FROM UserIncentive WITH (NOLOCK)
                           WHERE UserID = @ID
                       ))
                         BEGIN
                             UPDATE [dbo].UserIncentive
                               SET
                                   IsEligible = @IsEligibleForIncentive,
                                   EffectiveDate = GETDATE(),
                                   CompanyID = @ComID
                             WHERE UserID = @ID;
                         END;
                     ELSE
                     IF(@IsEligibleForIncentive = 1)
                         BEGIN
                             INSERT INTO [dbo].UserIncentive
    (UserID,
                              IsEligible,
                              EffectiveDate,
                              CompanyID
                             )
                             VALUES
                             (@ID,
							  @IsEligibleForIncentive,
                              GETDATE(),
                              @ComID
                             );
                         END;


                 --User Report Authority
                     IF(@ID IS NOT NULL)
                         BEGIN
                             IF(NOT EXISTS
                               (
                                   SELECT 1
                                   FROM UserReportAuthority WITH (NOLOCK)
                                   WHERE UserID = @ID
                               ))
                                 BEGIN
                                     INSERT INTO [dbo].UserReportAuthority
                                     (UserID,
                                      ParentUserID,
                                      CompanyID
                                     )
                                     VALUES
                                     (@ID,
                                      @ReportTo,
                                      @ComID
                                     );
                                 END;
                             ELSE
                                 BEGIN
                                     UPDATE [dbo].UserReportAuthority
                                       SET
                                           ParentUserID = @ReportTo,
                                           CompanyID = @ComID
                                     WHERE UserID = @ID;
                                 END;
                         END;

                     --User Remote Access
                     IF(@ID IS NOT NULL
                        AND @IsRemote = 1)
                         BEGIN
                             IF(NOT EXISTS
                               (
                                   SELECT 1
                                   FROM RemoteUserLogin WITH (NOLOCK)
                                   WHERE UserID = @ID
                               ))
                                 BEGIN
                                     INSERT INTO [dbo].RemoteUserLogin
                                     (UserID,
                                      StartDate,
                                      EndDate,
                                      CompanyID
                                     )
                                     VALUES
                                     (@ID,
                                      @StartDate,
                                      @EndDate,
                                      @ComID
                                     );
                                 END;
                             ELSE
                                 BEGIN
                                     UPDATE [dbo].RemoteUserLogin
                                       SET
                                           StartDate = @StartDate,
                                           EndDate = @EndDate,
                                           CompanyID = @ComID
                                     WHERE UserID = @ID;
                                 END;
                         END;
                     ELSE
                         BEGIN
                             DELETE FROM [dbo].RemoteUserLogin
                             WHERE UserID = @ID;
                         END;
                             --IF(NOT EXISTS
                             --  (
                             --      SELECT 1
                             --      FROM FromEmailMaster WITH (NOLOCK)
                             --      WHERE Email = @UserEmail
                             --  ))
        --    BEGIN
                             --        INSERT INTO [dbo].FromEmailMaster
                             --        (Email,
                             --         UserName,
                             --         Password,
                             --         CompanyServerID,
                             --         IsActive,
                             --         UserID,
--         CompanyID
                             --        )
                             --        VALUES
                             --        (RTRIM(LTRIM(@UserEmail)),
                             --         RTRIM(LTRIM(@UserEmail)),
                             --         RTRIM(LTRIM(@Password)),
                             --         1,
                             --         @IsActive,
                             --         @ID,
                             --         @CompanyID
                             --        );
                             --        DECLARE @FromEmailID INT= 0;
                             --        SET @FromEmailID = IDENT_CURRENT('FromEmailMaster');
                             --        IF @FromEmailID > 0
                             --           AND @FromEmailID IS NOT NULL
                             --            BEGIN
                             --                INSERT INTO [dbo].[UserCompanyTxn]
                             --                ([UserID],
                             --                 [FromEmailID],
                             --                 [IsActive],
                             --                 [IsDefaultLogin],
                             --                 [CompanyID]
                             --                )
                             --                VALUES
                             --                (@ID,
                             --                 @FromEmailID,
                             --                 1,
                             --                 1,
                             --                 @CompanyID
                             --                );
                             --            END;
                             --    END;

						-- Added executing stored procedure | Anthony Mallgren, Mar 2021, CAB 3707
                     IF(@ID IS NOT NULL)
                         BEGIN
                             EXEC Usp_IU_UserEmailLocationNotification
                                  @ID,
                                  @JobEmailNotificationTypeID,
                                  @UserEmailLocationNotifications,
                                  0;
                         END;
                 END;
             RETURN @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

