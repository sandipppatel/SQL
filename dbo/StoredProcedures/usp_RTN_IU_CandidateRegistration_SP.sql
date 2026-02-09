
CREATE PROCEDURE [usp_RTN_IU_CandidateRegistration_SP]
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
@MediaName     VARCHAR(300)   = NULL, --@MediaName
@FileExtension VARCHAR(10)    = NULL,
@MediaType     VARCHAR(255)   = NULL, --@MediaType
@MediaContent  VARBINARY(MAX) = NULL, --@MediaContent
@PasswordHashEncoded NVARCHAR(2048)=NULL,
@Salt NVARCHAR(2048)=NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

    --         IF @Email IS NULL
    --            OR @Email = ''
    --             BEGIN
    --                 SELECT *
    --                 FROM dbo.UDF_GetSPStatusAndMessage(0, 107);  --SELECT 107 AS MessageID;
    --                 RETURN;
    --             END;
            
    --         --Check if candidate with same email  
             DECLARE @ID INT= 0, @IsReqBySocialSite BIT= 0, @CreatedBy int = 0 , @Address  NVARCHAR(50)  = NULL 
			 DECLARE @PortalNameid INT,@portalName VARCHAR(255)
			  DECLARE @Cityid INT ,@CityName VARCHAR(100),@StateName VARCHAR(100),@Stateid INT,@stateshortname VARCHAR(3),@statecode tinyint

			 DECLARE @SAResumeCandidateid INT
			 		IF @CountryID IS NULL OR @CountryID='' OR @CountryID=0
					BEGIN
					SET @CountryID=1
					END
			 SELECT @SAResumeCandidateid=Candidateid FROM SourceABled.DBO.SubmissionResume  WITH(NOLOCK)
			 WHERE Candidateid IN (SELECT Candidateid FROM SourceABled.DBO.CandidateMaster CM WITH(NOLOCK) WHERE Email=@Email)

			SELECT @PortalNameid = PortalNameid,@portalName=PortalNameText FROM PortalNameMaster WITH(NOLOCK)
			WHERE PortalNameText='SourceAbled ATS'

		   SET @CreatedBy =  (SELECT TOP 1 UserID
								FROM dbo.USerMaster WITH(NOLOCK)
								WHERE DisplayUserName = 'RTN')

						
                     --BEGIN TRANSACTION;
					 IF NOT EXISTS(SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE Email=@Email)
					 --OR Mobile=@Mobile)AND (@CandidateID=0 OR @CandidateID IS NOT NULL) 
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
					  CountryID,
					  CompanyID,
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
					 1,
					 @CountryID,
                     @PasswordHashEncoded,
                     CONVERT(varbinary(32), CONVERT(nvarchar(max),@Salt))
                     );
                     SET @ID = IDENT_CURRENT('CandidateMaster');
                   END

				   
				  

                     IF @ID > 0
                         BEGIN
                             --ADD/UPDATE/DEL CANDIDATEPORTAL
                             IF NOT EXISTS
                             (
                                 SELECT 1
                                 FROM dbo.CandidatePortal WITH (NOLOCK)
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
                                     (@portalName,
                                      @PortalNameid,
                                      @ID,
                                      GETDATE(),
							   @CreatedBy,
							   @ProfileUrl
                                     );
                                 END;
                        -- END;
						
                    IF(@ID > 0)
                        BEGIN
                        IF @ZIPCode IS NOT NULL AND @ZIPCode <> ''
                        BEGIN
                            DECLARE @ZIPCodeID INT= 0, @AddressID INT= 0;

							IF NOT EXISTS(SELECT 1 FROM ZipcodeMaster WITH(NOLOCK) WHERE zipcode=@zipcode)
							BEGIN
							  SELECT TOP 1 @CityName=CM.CityName,@StateName =SM.StateName,@stateshortname=StateShortName FROM SourceAbled.dbo.ZipCodeMaster ZM WITH (nolock) 
								 INNER JOIN SourceAbled.dbo.CityMaster CM WITH (NOLOCK) ON ZM.CityID=CM.CityID
								 INNER JOIN SourceAbled.dbo.StateMaster SM WITH (NOLOCK) ON SM.StateID=CM.StateID
								 INNER JOIN SourceABled.dbo.COuntryMaster CMM WITH(NOLOCK) ON CMM.Countryid=SM.Countryid
								 WHERE ZM.ZIPCode=@ZIPCode
								-- AND CMM.CountryName='India'

								 SELECT @Stateid=(SELECT stateid FROM StateMaster WITH(NOLOCK) WHERE StateName=@StateName)

								 IF NOT EXISTS(SELECT 1 FROM CityMaster WITH(NOLOCK) WHERE CityName=@CityName)
								 BEGIN
								       INSERT INTO CityMaster(CityName,StateID)
									   VALUES(@CityName,@Stateid)
									   SET @Cityid=IDENT_CURRENT('CityMaster')
								 END
								 ELSE
								 BEGIN
								 SET @Cityid=(SELECT top 1 Cityid from CityMaster WITH(NOLOCK) WHERE CityName=@CityName)
								 END

							   INSERT INTO ZipcodeMaster (ZIPCode,CityID)
							   VALUES(@zipcode,@Cityid)
							END

                            SELECT TOP 1 @ZIPCodeID = zipcodeid FROM dbo.ZIPCodeMaster WITH (NOLOCK) WHERE zipcode = RTRIM(LTRIM(@ZIPCode));
							
                            IF(@ZIPCodeID <> 0)
                            BEGIN 
                                IF (EXISTS (SELECT 1 FROM dbo.CandidateContactTxn WITH (NOLOCK) WHERE CandidateID = @ID))
                                BEGIN
                                   
								SELECT @AddressID = AddressID FROM dbo.CandidateContactTxn WITH (NOLOCK) WHERE CandidateID = @ID;
                                END

                                IF(NOT EXISTS(SELECT 1 FROM dbo.[AddressMaster] WITH (NOLOCK) WHERE AddressID = @AddressID)) 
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

                                IF(@AddressID <> 0 AND @AddressID IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.CandidateContactTxn WITH (NOLOCK) WHERE CandidateID = @ID))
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
						
					IF @MediaContent IS NOT NULL
					BEGIN
					IF NOT EXISTS(SELECT 1 FROM SubmissionResume WITH(NOLOCK) WHERE CandidateID=@ID)
					BEGIN
					INSERT INTO [dbo].SubmissionResume
                     (CandidateID,
                      [FileName],
                      FileExtension,
                      FileType,
                      FileContent,
                      CreatedBy,
                      CreatedDate,
                      ModifiedBy,
                      ModifiedDate
                     )
                     VALUES
                     (@ID,
                      REPLACE(@MediaName, ',', ''),
                      @FileExtension,
                      @MediaType,
                      @MediaContent,
                      @CreatedBy,
                      GETDATE(),
                      @CreatedBy,
                      GETDATE()
                     );
                   --  SELECT @ID = IDENT_CURRENT('SubmissionResume');
				-- SELECT @Path = CONVERT( VARCHAR(200), @SiteURL) + RTRIM(LTRIM(STR(@ID))) ;
                 END;
             ELSE
                 BEGIN
                     UPDATE [dbo].SubmissionResume
                       SET
                           ModifiedBy = @CreatedBy,
                           ModifiedDate = GETDATE()
					 -- IsActive = @IsActive
                     WHERE CandidateID = @ID;

    --                -- SET @ID = @ResumeID;
				-- --IF @IsActive = 1
				-- --   BEGIN
				--	--   SELECT @Path = CONVERT( VARCHAR(200), @SiteURL) + RTRIM(LTRIM(STR(@CandidateID))) ;
				-- --   END

                END
				END;
               -- END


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


                  

        
                 END
				 END
				            
             
         END TRY
         BEGIN CATCH
             --IF @@TRANCOUNT > 0
             --    ROLLBACK TRANSACTION;
             EXEC dbo.uspErrorHandling;
             --SELECT *
             --FROM dbo.UDF_GetSPStatusAndMessage(0, 200);  --SELECT 200 AS MessageID;
         END CATCH;
     END;

GO

