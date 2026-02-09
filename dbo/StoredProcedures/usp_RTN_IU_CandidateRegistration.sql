CREATE PROCEDURE [usp_RTN_IU_CandidateRegistration]
-- =============================================
-- Author		: Sandip Patel.
-- Create date	: 30-11-2017 
-- Description	: Insert/update Candidatemaster
--updated database Check candidate email,mobile and home

/* Parameters	:
Declare ID int 
EXEC	 [dbo].[usp_RTN_IU_CandidateRegistration]
		@CandidateID = 0,
		@Prefix = NULL,
		@FirstName = N'RANJANA',
		@MiddleName = NULL,
		@LastName = N'PAUL',
		@Email = N'ranjan3paul@yahoo.com',
		@Pwd = N'VS3IP8UHpKJxz0Yw4fVfAw==',
		@Mobile = N'9999999999',
*/
-- Revised - Toseef - 14/03/2023 - Added input parameter @PasswordhashEncoded,@Salt and related code --toseef                
-- =============================================
-- Add the parameters for the stored procedure here					
--DECLARE 
@CandidateID  INT           = 0,
@Prefix       VARCHAR(10)   = NULL,
@FirstName    VARCHAR(50)   = NULL, --'Sandip',
@MiddleName   VARCHAR(30)   = NULL, --'P',
@LastName     VARCHAR(50)   = NULL, --'Patel',
@Email        VARCHAR(255)  = NULL, --N'sandip@rangam.com', 
@Pwd          NVARCHAR(100) = NULL,
@Mobile       VARCHAR(15)   = NULL, --- N'9638521471', 
@ProfileUrl   NVARCHAR(500) = NULL, --'test url',
@SocialSiteID INT       = 0,
@ZIPCode    NVARCHAR(10)   = NULL,--'10005'
@CountryID  INT            = 1,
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
             DECLARE @ID INT= 0, @IsReqBySocialSite BIT= 0, @CreatedBy int = 0 , @Address  NVARCHAR(50)  = NULL ;

		   SET @CreatedBy =  (SELECT TOP 1 UserID
								FROM USerMaster
								WHERE DisplayUserName = 'RTN')

             SELECT @CandidateID = CandidateID,
                   -- @Pwd = (CASE WHEN CandidateID > 0 AND [Password] IS NOT NULL THEN DBO.udf_EncryDecry([Password], 0)
				    @Pwd = (CASE WHEN CandidateID > 0 AND [Password] IS NOT NULL THEN [Password]
						  ELSE NULL END)
             FROM CandidateMaster cand WITH (NOLOCK)
             WHERE(Email = @Email)
                  AND CandidateID <> @CandidateID;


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

		  IF EXISTS(SELECT 1 FROM CandidateFlag CFF WITH(NOLOCK) WHERE CFF.CandidateID = @CandidateID AND CFF.FlagID IN (8,11,14,2))
			 BEGIN
				Return;
			 END

          IF(@CandidateID = 0 OR @CandidateID IS NULL) 
               --AND @IsReqBySocialSite = 0
                 BEGIN ----------  Insert record
			  IF @SocialSiteID > 0
				BEGIN
                     BEGIN TRANSACTION;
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
                         END;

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


				 ----EXEC [dbo].[Usp_RTN_IU_CandidateNotificationOnOff] @CandidateId = @ID, @IsOn = 1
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
                     COMMIT TRANSACTION;
                     IF @@TRANCOUNT = 0
                         BEGIN
                             --Select 'Login after registered', @Email Email ,@Pwd PWD 						  
                             EXEC [dbo].[usp_RTN_Candidate_Login_WithoutPassword]
                                  @Email,
						    @SocialSiteID;


					   --Email send to Candidate, when he is registering from RTN.
					    EXEC [dbo].[Usp_RTN_SendMail] @EmailTo = @Email, @EmailTemplateID = 60, @RequirementID = 0, @CandidateID= @ID

					     --Email send to Rangam, when Candidate is registering from RTN.
					    EXEC [dbo].[Usp_RTN_SendMail] @EmailTo = 'preyanshshah@rangam.com;sandippatel@rangam.com', @EmailTemplateID = 63, @RequirementID = 0, @CandidateID= @ID
                         END;
					END 
				ELSE
					BEGIN
						  DECLARE @CName VARCHAR(250) = Concat(@FirstName, ' ', @LastName )
						  EXEC  [dbo].[Usp_RTN_SendMailForRegistrationVerification] @EmailTo = @Email, @Name =  @CName
					END
                 END;
             ELSE
             IF(@CandidateID > 0)
               AND (@SocialSiteID >= 1)
                 BEGIN
                             EXEC [dbo].[usp_RTN_Candidate_Login_WithoutPassword]
                                  @Email,
						    @SocialSiteID;
			  END
		     ELSE 
			IF(@CandidateID > 0)
               AND (@SocialSiteID = 0 )
                 BEGIN
			   SELECT *, 2 AS Val
				    FROM dbo.UDF_GetSPStatusAndMessage(0, 197);  --SELECT 200 AS MessageID;
                 END
			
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

