CREATE PROCEDURE [usp_RTN_IU_CandidateRegistrationEmailVerification_SP]  
-- =============================================  
-- Author  : Sandip Patel.  
-- Create date : 21-11-2018   
-- Description : Insert/update Candidatemaster after email verification by passing email uniuqe code.  
--updated database Check candidate email,mobile and home  
  
/* Parameters :  
Declare ID int   
EXEC  [dbo].[usp_RTN_IU_CandidateRegistrationEmailVerification]  
  @CandidateID = 0,  
  @Prefix = NULL,  
  @FirstName = N'RANJANA',  
  @MiddleName = NULL,  
  @LastName = N'PAUL',  
  @Email = N'ranjan3paul@yahoo.com',  
  @Pwd = N'VS3IP8UHpKJxz0Yw4fVfAw==',  
  @Mobile = N'9999999999',  
*/  
-- Change History  
--Sr.No      Updated date    Updated By   Description   
-- 1.        2022-08-18     Sunil Jadhav  Added @CountryID      
-- 2.        01/03/2023     Kunal             Added imput parameter @PasswordHashEncoded and @Salt and related code --toseef  
  
  
-- Add the parameters for the stored procedure here    
----Select * from CandidateMaster Where  Email = 'sandip4@gmail.com'  
----Select * from CandidateSocialSite   Where CandidateID = 1241133  
----Select * from CandidatePortal Where CandidateID = 1241129  
----Select * from CandidateAppVerification Where CandidateID = 1241129  
---- EXEC [dbo].[usp_RTN_IU_CandidateRegistrationEmailVerification] @FirstName = 'sandip', @LastName = 'patel',   
----        @Email = 'sp@gmail.com',  
----     
--DECLARE   
@CandidateID      INT           = 0,  
@Prefix           VARCHAR(10)   = NULL,  
@FirstName        VARCHAR(50)   = NULL, --'Sandip',  
@MiddleName       VARCHAR(30)   = NULL, --'P',  
@LastName         VARCHAR(50)   = NULL, --'Patel',  
@Email            VARCHAR(255)  = NULL, --N'sandip@rangam.com',   
@Pwd              NVARCHAR(100) = NULL,  
@Mobile           VARCHAR(15)   = NULL, --- N'9638521471',   
@ProfileUrl       NVARCHAR(500) = NULL, --'test url',  
@SocialSiteID     INT           = 0,  
@EmailCode        INT           = 0,  
@VerificationType TINYINT       = 2, ---------  1 -> Reset Password Verification and 2 -> Registration Verification   
@UserType INT = 0,  
@ReferralCode VARCHAR(255)      = NULL,  
@Address    VARCHAR(200)        = NULL, --'Test address'  
@ZIPCode    NVARCHAR(10)        = NULL, --'10005'  
@MediaName     VARCHAR(300)     = NULL, --@MediaName  
@FileExtension VARCHAR(10)      = NULL,  
@MediaType     VARCHAR(255)     = NULL, --@MediaType  
@MediaContent  VARBINARY(MAX)   = NULL, --@MediaContent  
@PasswordHashEncoded NVARCHAR(2048)=NULL,  
@Salt NVARCHAR(2048)=NULL  
AS  
    BEGIN  
        BEGIN TRY  
            SET NOCOUNT ON;  
  
  
            --Check if candidate with same email    
            DECLARE @ID INT= 0, @IsReqBySocialSite BIT= 0, @CreatedBy INT= 0, @VerificationEmail VARCHAR(255)= NULL, @CompanyID INT = 1;  
   DECLARE @PortalNameid INT,@portalName VARCHAR(255)  
  
   SELECT @PortalNameid = PortalNameid,@portalName=PortalNameText FROM PortalNameMaster WITH(NOLOCK)  
    WHERE PortalNameText='TalentArbor ATS'  
               
  
   DECLARE @CountryID INT   
    
           SET @CountryID = (SELECT TOP 1 sm.CountryID  
                        FROM                        
                              dbo.ZIPCodeMaster AS ZM WITH(NOLOCK) LEFT OUTER JOIN  
                              dbo.CityMaster AS CITYM WITH(NOLOCK) ON CITYM.CityID = ZM.CityID LEFT OUTER JOIN  
                              dbo.StateMaster AS SM WITH(NOLOCK) ON SM.StateID = CITYM.StateID  
      WHERE ZM.ZIPCode= @ZIPCode)  
  
    IF @CountryID IS NULL OR @CountryID='' OR @CountryID=0  
     BEGIN  
     SET @CountryID=1  
     END  
  
  
            SET @CreatedBy = (SELECT TOP 1 UserID FROM USerMaster WITH(NOLOCK) WHERE DisplayUserName = 'RTN');  
           -- SET @VerificationEmail = @Email;  
  
            DECLARE  
                    @CandidateSourceMasterID    INT = 15, ------ 15 = TalentArbor App  
                    @CandidateSourceTxnID     INT = 0,  
                    @ReferrerName             VARCHAR(100) = NULL  
  
     --IF (@CompanyID > 1 AND @CompanyID <> 1)  
            --BEGIN  
            --    SET @CandidateSourceMasterID = 6  
            --    SELECT @ReferrerName = (CM.CompanyName + ' (Support Provider)'),  
            --            @CandidateSourceTxnID = (CASE   
            --                WHEN CM.CompanyTypeID = 1 -- Company  
            --                    THEN 3  
            --                WHEN CM.CompanyTypeID = 2 -- University  
            --                    THEN 4  
            --                ELSE 7 -- Other  
            --            END)  
            --        FROM CompanyMaster CM WHERE CM.CompanyID = @CompanyID                  
            --END  
  
   --EXEC TalentArbor.dbo.usp_RTN_IU_CandidateRegistrationEmailVerification  @CandidateID=@CandidateID,  
   --                  @Prefix=@Prefix,  
   --                  @FirstName=@FirstName,  
   --                  @MiddleName=@MiddleName,  
   --                  @LastName=@LastName,  
   --                  @Email=@Email,  
   --                  @Pwd=@Pwd,  
   --                  @Mobile=@Mobile,  
   --                  @ProfileUrl=@ProfileUrl,  
   --                  @SocialSiteID=@SocialSiteID,  
   --                  @ZIPCode=@ZIPCode,  
   --                  @CountryID=@CountryID1,  
   --                  @EmailCode=@EmailCode,  
   --                  @VerificationType=@VerificationType,  
   --                  @PasswordHashEncoded=@PasswordHashEncoded,  
   --                  @Salt=@Salt  
                  
             
               -- BEGIN TRANSACTION;  
     IF NOT EXISTS(SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE Email=@Email OR Mobile=@Mobile)  
     BEGIN  
                        INSERT INTO [dbo].[CandidateMaster]  
                        (Prefix,  
                        FirstName,  
                        MiddleName,  
                        LastName,  
                        Email,  
                        ProfileUpdatedOn,  
                        Password,  
                        Mobile,  
                        CreatedDate,  
                        IsRAR,  
                        CreatedBy,  
                        CompanyID,  
                        CandidateSourceMasterID,  
                       -- CandidateSourceTxnID,  
      CountryID,  
      PasswordHashEncoded,  
      Salt  
                        --ReferralFullName  
      )  
                        VALUES  
                        (@Prefix,  
                        RTRIM(LTRIM(@FirstName)),  
                        RTRIM(LTRIM(@MiddleName)),  
                        RTRIM(LTRIM(@LastName)),  
                        RTRIM(LTRIM(LOWER(@Email))),  
                        GETDATE(),  
                        --DBO.udf_EncryDecry(@Pwd, 1),  
      DBO.AESEncrypt(@Pwd),  
                        @Mobile,  
                        GETDATE(),  
                        0,  
                        @CreatedBy,  
                        @CompanyID,  
                        @CandidateSourceMasterID,  
                      --  @CandidateSourceTxnID,  
      @CountryID,  
      @PasswordHashEncoded,  
      CONVERT(varbinary(32), CONVERT(nvarchar(max),@Salt))  
                        --@ReferrerName  
      );  
  
        
      SET @ID = IDENT_CURRENT('CandidateMaster');  
     END  
  
                    SET @CandidateID = @ID  
     IF(@CandidateID > 0)  
     BEGIN  
       IF NOT EXISTS  
                                     ( SELECT 1  
                                         FROM dbo.CandidatePortal WITH (NOLOCK)  
                                         WHERE CandidateID = @CandidateID  
          )  
                                         BEGIN  
              INSERT INTO [DBO].[CandidatePortal]  
                                             (PortalName,  
                                              PortalNameID,  
                                              CANDIDATEID,  
                                              CreatedDate,  
                                              CreatedBy  
                --  ProfileUrl  
                                             )  
                                             VALUES  
                                             (@PortalName,  
                                              @PortalNameid,  
                                              @CandidateID,  
                                              GETDATE(),  
                                              @CreatedBy  
                                             -- @ProfileUrl  
                                             );  
                                         END  
      END;  
  
                    IF(@CandidateID > 0)  
                    BEGIN  
                        IF @ZIPCode IS NOT NULL AND @ZIPCode <> ''  
                        BEGIN  
                            DECLARE @ZIPCodeID INT= 0, @AddressID INT= 0;  
  
                            SELECT TOP 1 @ZIPCodeID = zipcodeid FROM ZIPCodeMaster WITH (NOLOCK) WHERE zipcode = RTRIM(LTRIM(@ZIPCode));  
  
                            IF(@ZIPCodeID > 0)  
                            BEGIN   
                                --IF( @AddressID = 0 ) -- Comment by Sandip patel on 01022016  
                                IF (EXISTS (SELECT 1 FROM CandidateContactTxn WITH (NOLOCK) WHERE CandidateID = @CandidateID))  
                                BEGIN  
                                    SELECT @AddressID = AddressID FROM CandidateContactTxn WITH (NOLOCK) WHERE CandidateID = @CandidateID;  
                                END  
  
                                IF(NOT EXISTS(SELECT 1 FROM [AddressMaster] WITH (NOLOCK) WHERE AddressID = @AddressID))   
                                BEGIN  
                                    INSERT INTO [dbo].[AddressMaster] ([address1], [zipcodeid]) VALUES (RTRIM(LTRIM(@Address)), @ZIPCodeID);  
                                    SET @AddressID = IDENT_CURRENT('AddressMaster');  
                                END  
                                ELSE  
                                BEGIN  
                                    UPDATE [dbo].[AddressMaster] SET [address1] = RTRIM(LTRIM(@Address)), [zipcodeid] = @ZIPCodeID WHERE addressid = @AddressID;  
                                END  
  
                                IF(@AddressID <> 0 AND @AddressID IS NOT NULL AND NOT EXISTS(SELECT 1 FROM CandidateContactTxn WITH (NOLOCK) WHERE CandidateID = @CandidateID))  
                                BEGIN  
                                    INSERT INTO [dbo].[CandidateContactTxn] ([AddressID], [CandidateID]) VALUES(@AddressID, @CandidateID);  
                                END  
                                ELSE IF @AddressID <> 0 AND @AddressID IS NOT NULL  
                                BEGIN  
                                    UPDATE [dbo].[CandidateContactTxn] SET [AddressID] = @AddressID WHERE CandidateID = @CandidateID;  
                                END  
                            END  
                        END  
                    END   
                      
                    IF @ID > 0  
                    BEGIN  
                        --ADD/UPDATE/DEL CANDIDATEPORTAL  
                        --IF NOT EXISTS(SELECT 1 FROM CandidatePortal WITH (NOLOCK) WHERE CandidateID = @ID)  
                        --BEGIN  ----- Select * from [CandidatePortal]  
                        --    INSERT INTO [DBO].[CandidatePortal]  
                        --        (PortalName,  
                        --        PortalNameID,  
                        --        CANDIDATEID,  
                        --        CreatedDate,  
                        --        CreatedBy,  
                        --        ProfileUrl  
                        --        )  
                        --        VALUES  
                        --        ('RTN',  
                        --        21,  
                        --        @ID,  
                        --        GETDATE(),  
                        --        @CreatedBy,  
                        --        @ProfileUrl  
                        --        );  
  
                        --  --  INSERT INTO CandidateTypeTxn(CandidateId,CandidateTypeId) Values(@ID,1)  
                        --END;  
                              
                        INSERT INTO CandidateNotificationOnOff([IsOn],[OnDatetime],[CandidateID],[CompanyID]) VALUES(1,GETDATE(),@ID,@CompanyID)  
  
                        --INSERT INTO CandidateJobCoachTxn  
                        --    (CandidateID,UserID,RequestTypeID,RequestedDate,IsMyJobCoach)  
                        --    VALUES  
                        --    (@CandidateID,  
                        --    isnull((Select top 1 Userid from UserMaster where RoleID in (4,5) and UserEmail Like '%rangam%'), @CreatedBy),  
                        --    '3',  
                        --    GETDATE(),  
                        --    1  
                        --    );  
  
                        --Insert into  ErrorHandling (Er_Number,Er_Message,Er_Severity,Er_State,Er_Procedure,Er_Line,UName,Time_Stamp)  
                        --values (1,@MediaName,1,1,'CandiRegis',1,null,getdate())  
  
                        IF @MediaName IS NOT NULL  
                        BEGIN        
                            EXEC [dbo].[Usp_RTN_IU_CandidateSubmissionResume]  
                            @ResumeID = 0,  
                            @CandidateID = @CandidateID,  
                            @MediaName = @MediaName,  
                            @FileExtension = @FileExtension,  
                            @MediaType = @MediaType,  
                            @MediaContent = @MediaContent;  
                        END;  
                    END  
     --COMMIT TRANSACTION;  
                      
                           
                  
        END TRY  
        BEGIN CATCH  
        --IF @@TRANCOUNT > 0  
        --    ROLLBACK TRANSACTION;  
            EXEC dbo.uspErrorHandling;              
        END CATCH;  
    END;

GO

