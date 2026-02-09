
CREATE PROCEDURE [usp_RTN_IU_CandidateRegistrationEmailVerification]
-- =============================================
-- Author		: Sandip Patel.
-- Create date	: 21-11-2018 
-- Description	: Insert/update Candidatemaster after email verification by passing email uniuqe code.
--updated database Check candidate email,mobile and home

/* Parameters	:
Declare ID int 
EXEC	 [dbo].[usp_RTN_IU_CandidateRegistrationEmailVerification]
		@CandidateID = 0,
		@Prefix = NULL,
		@FirstName = N'RANJANA',
		@MiddleName = NULL,
		@LastName = N'PAUL',
		@Email = N'ranjan3paul@yahoo.com',
		@Pwd = N'VS3IP8UHpKJxz0Yw4fVfAw==',
		@Mobile = N'9999999999',
*/
-- Revised - Toseef - 14/03/2023 - Added imput parameter @PasswordHashEncoded and @Salt and related code --toseef
-- 1    27/03/2023   Kunal/Toseef      CAB - 9226
-- 2  07/04/2023 - Toseef  -       Added output parameter Country CAB-9157	
-- =============================================
			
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
@ZIPCode    NVARCHAR(10)   = NULL,--'10005'
@CountryID  INT            = 1,
@EmailCode        INT           = 0,
@VerificationType TINYINT       = 2, ---------  1 -> Reset Password Verification and 2 -> Registration Verification 
@PasswordHashEncoded NVARCHAR(2048)=NULL,
@Salt NVARCHAR(2048)=NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF @Email IS NULL
                OR @Email = ''
                 BEGIN
                     SELECT *
                     FROM dbo.UDF_GetSPStatusAndMessage(0, 107);  --SELECT 107 AS MessageID;
                     RETURN;
                 END;
            
             --Check if candidate with same email  
             DECLARE @ID INT= 0, @IsReqBySocialSite BIT= 0, @CreatedBy INT= 0, @VerificationEmail VARCHAR(255)= NULL, @Address VARCHAR(255)= NULL;
             SET @CreatedBy =
             (
                 SELECT TOP 1 UserID
                 FROM USerMaster
                 WHERE DisplayUserName = 'RTN'
             );

             IF (@CountryID = 0 OR @CountryID = '') AND @ZIPCode IS NOT NULL AND @ZIPCode <> ''
            BEGIN
                SET @CountryID = ( SELECT TOP 1 SM.CountryID 
                    FROM ZIPCodeMaster ZM  WITH (NOLOCK)
                    LEFT OUTER JOIN dbo.CityMaster AS CITYM ON CITYM.CityID = ZM.CityID
                    LEFT OUTER JOIN dbo.StateMaster AS SM ON SM.StateID = CITYM.StateID
                    WHERE ZM.ZIPCode= @ZIPCode
                )
            END;

            IF (@Address = '' OR @Address IS NULL) AND @ZIPCode IS NOT NULL AND @ZIPCode <> ''
            BEGIN
                SET @Address = ( SELECT TOP 1 CITYM.CityName 
                    FROM ZIPCodeMaster ZM  WITH (NOLOCK)
                    LEFT OUTER JOIN dbo.CityMaster AS CITYM ON CITYM.CityID = ZM.CityID
                    WHERE ZM.ZIPCode= @ZIPCode
                )
            END;

             SET @VerificationEmail = @Email;
             IF EXISTS
             (
                 SELECT 1
                 FROM CandidateAppVerification CM WITH (NOLOCK)
                 WHERE cm.VerificationEmail = @VerificationEmail
                       AND EmailCode = @EmailCode
                       AND EntryDate >= GETDATE()
                       AND VerificationType = @VerificationType
             )
                 BEGIN
                     BEGIN TRANSACTION;
                     UPDATE CandidateAppVerification
                       SET
                          IsVerify = 1,
                           VerificationDate = GETDATE()
                     WHERE VerificationEmail = @VerificationEmail
                           AND EmailCode = @EmailCode
                           AND VerificationType = @VerificationType;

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
                               CountryID,
                               PasswordHashEncoded,
                               Salt
							  )
                     VALUES
							  (@Prefix,
							   RTRIM(LTRIM(@FirstName)),
							   RTRIM(LTRIM(@MiddleName)),
							   RTRIM(LTRIM(@LastName)),
							   RTRIM(LTRIM(LOWER(@Email))),
							   GETDATE(),
							  -- DBO.udf_EncryDecry(@Pwd, 1),
							   @Pwd,
							   @Mobile,
							   GETDATE(),
							   0,
							   @CreatedBy,
                               @CountryID,
                               @PasswordHashEncoded,
                               CONVERT(varbinary(32), CONVERT(nvarchar(max),@Salt))
							  );
                     SET @ID = IDENT_CURRENT('CandidateMaster');


                    IF(@ID > 0)
                        BEGIN
                        IF @ZIPCode IS NOT NULL AND @ZIPCode <> ''
                        BEGIN
                            DECLARE @ZIPCodeID INT= 0, @AddressID INT= 0;

                            SELECT TOP 1 @ZIPCodeID = zipcodeid FROM ZIPCodeMaster WITH (NOLOCK) WHERE zipcode = RTRIM(LTRIM(@ZIPCode));

                            IF(@ZIPCodeID <> 0)
                            BEGIN 
                                IF (EXISTS (SELECT 1 FROM CandidateContactTxn WITH (NOLOCK) WHERE CandidateID = @ID))
                                BEGIN
                                    SELECT @AddressID = AddressID FROM CandidateContactTxn WITH (NOLOCK) WHERE CandidateID = @ID;
                                END

                                IF(NOT EXISTS(SELECT 1 FROM [AddressMaster] WITH (NOLOCK) WHERE AddressID = @AddressID)) 
                                BEGIN
                                    INSERT INTO [dbo].[AddressMaster] ([address1], [zipcodeid])
                                        VALUES (RTRIM(LTRIM(@Address)), @ZIPCodeID);
                                    SET @AddressID = IDENT_CURRENT('AddressMaster');
                                END
                                ELSE
                                BEGIN
                                    UPDATE [dbo].[AddressMaster] SET
                                        [address1] = RTRIM(LTRIM(@Address)),
                                        [zipcodeid] = @ZIPCodeID
                                    WHERE AddressID = @AddressID;
                                END

                                IF(@AddressID <> 0 AND @AddressID IS NOT NULL AND NOT EXISTS(SELECT 1 FROM CandidateContactTxn WITH (NOLOCK) WHERE CandidateID = @ID))
                                BEGIN
                                    INSERT INTO [dbo].[CandidateContactTxn]
                                        ([AddressID], [CandidateID])
                                        VALUES(@AddressID, @ID);
                                END
                                ELSE IF @ID <> 0 AND @ID IS NOT NULL
                                BEGIN
                                    UPDATE [dbo].[CandidateContactTxn] SET
                                        [AddressID] = @AddressID
                                    WHERE CandidateID = @ID;
                                END
                            END
                        END
                    END
                     IF @ID > 0
                         BEGIN
   --ADD/UPDATE/DEL CANDIDATEPORTAL
                             IF NOT EXISTS
                             (
                                 SELECT 1
                                 FROM CandidatePortal WITH (NOLOCK)
                                 WHERE CandidateID = @ID
                             )
                                 BEGIN  ----- Select * from [CandidatePortal]
                                     INSERT INTO [DBO].[CandidatePortal]
										   (PortalName,
										    PortalNameID,
										    CANDIDATEID,
										    CreatedDate,
										    CreatedBy,
										    ProfileUrl
										   )
                                     VALUES
										   ('RTN',
										    21,
										    @ID,
										    GETDATE(),
										    @CreatedBy,
										    @ProfileUrl
										   );
                                 END;
						
						  INSERT INTO CandidateNotificationOnOff
									   (
										  [IsOn],
										  [OnDatetime],
										  [CandidateID],
										  [CompanyID] 
									   )
								VALUES
									   (
										  1,
										  GETDATE(),
										  @ID,
										  1
									   )
                         END;
                     COMMIT TRANSACTION;
                     IF @@TRANCOUNT = 0
                         BEGIN
                             --Select 'Login after registered', @Email Email ,@Pwd PWD 						  
                             EXEC [dbo].[usp_RTN_Candidate_Login_WithoutPassword]
                                  @Email,
                                  @SocialSiteID;
                         END;
                     SELECT *
                     FROM dbo.UDF_GetSPStatusAndMessage(1, 48);
                     RETURN;
                 END;
             ELSE
             IF EXISTS
             (
                 SELECT 1
                 FROM CandidateAppVerification CM WITH (NOLOCK)
                 WHERE cm.VerificationEmail = @VerificationEmail
                       AND EmailCode = @EmailCode
                       AND EntryDate < GETDATE()
                       AND VerificationType = @VerificationType
             )
                 BEGIN
                     SELECT *
                     FROM dbo.UDF_GetSPStatusAndMessage(0, 75);
					-- SELECT 0 AS Status, 'The Security code you entered does not match the code we sent, or it has expired.' as Message;
                 END;
             ELSE
                 BEGIN
                     SELECT *
                     FROM dbo.UDF_GetSPStatusAndMessage(0, 49);
                     RETURN;
                 END;;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 ROLLBACK TRANSACTION;
             EXEC dbo.uspErrorHandling;
             SELECT *
             FROM dbo.UDF_GetSPStatusAndMessage(0, 200);  --SELECT 200 AS MessageID;
         END CATCH;
     END;

GO

